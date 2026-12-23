import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import 'l10n/app_localizations.dart';
import 'core/constants.dart';
import 'core/crash_log.dart';
import 'core/theme.dart';
import 'data/providers.dart';
import 'features/home/home_shell.dart';
import 'features/home/home_widget_sync.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/onboarding/intro_splash.dart';
import 'features/quick_add/quick_add_sheet.dart';
import 'features/share_intake/share_intake_screen.dart';
import 'core/shell_intents.dart';
import 'domain/app_shortcuts.dart';
import 'domain/deep_link.dart';
import 'domain/whats_new.dart';
import 'features/settings/whats_new_screen.dart';
import 'features/study/flashcards_screen.dart';
import 'features/tasks/fokus_hari_ini_screen.dart';
import 'features/tasks/task_detail_screen.dart';
import 'features/tasks/attendance_screen.dart';
import 'lock/unlock_screen.dart';
import 'reminders/reminder_service.dart';
import 'core/design_tokens.dart';

/// Used by the share intake flow to push a screen before the first frame.
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

/// Text of the message shared into the app, waiting to be turned into tasks.
final class PendingShareNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String? value) => state = value;
}

final pendingShareProvider =
    NotifierProvider<PendingShareNotifier, String?>(PendingShareNotifier.new);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Keeps unexpected errors in a local file instead of losing them.
  installCrashHandlers();
  // A checkbox tap on a home screen widget runs this in its own isolate
  // (design section 7.8).
  unawaited(
    HomeWidget.registerInteractivityCallback(widgetBackgroundCallback)
        .catchError((Object error) {
      debugPrint('widget callback registration failed: $error');
      return false;
    }),
  );
  runApp(const ProviderScope(child: LekasApp()));
}

/// One time start up: notification plugin, channels and the reminder
/// schedule for the current 14 day window.
final appInitProvider = FutureProvider<void>((ref) async {
  // Run after the first frame so opening the plugin, loading the time zone
  // and reconciling the 14 day window never delay the app being usable.
  final completer = Completer<void>();
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    try {
      // Applies the versioned settings migrations before anything reads a
      // key, so a renamed or dropped default has one place to live.
      await ref.read(settingsRepositoryProvider).migrateStoredSettings();
      // One automatic backup copy a day, only when a folder was chosen.
      try {
        await ref.read(backupServiceProvider).autoBackupIfDue();
      } catch (error) {
        debugPrint('automatic backup failed: $error');
      }
      final service = ref.watch(reminderServiceProvider);
      await service.init();
      // No timer survives a process kill, so an ongoing focus notice left
      // from the last run is stale and non dismissible: clear it.
      await service.cancelOngoingFocus();
      await service.syncAll();
      completer.complete();
    } catch (error, stack) {
      debugPrint('reminder start up failed: $error\n$stack');
      completer.complete();
    }
  });
  return completer.future;
});

class LekasApp extends ConsumerStatefulWidget {
  const LekasApp({super.key});

  @override
  ConsumerState<LekasApp> createState() => _LekasAppState();
}

class _LekasAppState extends ConsumerState<LekasApp> with WidgetsBindingObserver {
  /// True while the pin gate covers the app. Starts locked so an enabled
  /// lock challenges on launch, then every foreground return locks again.
  bool _locked = true;

  /// False until the intro cover finishes its one second reveal, once per
  /// process launch.
  bool _introDone = false;

  StreamSubscription<List<SharedMediaFile>>? _shareSubscription;
  StreamSubscription<Uri?>? _widgetSubscription;

  /// Keeps the stored notification route from being pushed twice when the
  /// start up frame and the resumed event race each other.
  bool _consumingRoute = false;

  /// Mirrors the lock setting from the last build so the back handler can
  /// read it without touching ref from an observer callback.
  bool _lockEnabled = false;
  bool _lockKnown = false;

  /// While the lock or the intro covers the app, the system back must not
  /// pop a route underneath it. This observer runs before the navigator's,
  /// so returning true consumes the event. An unread lock state counts as
  /// covered, since it might be.
  @override
  Future<bool> didPopRoute() async {
    if (!_lockKnown || (_lockEnabled && _locked) || !_introDone) return true;
    return false;
  }

  @override
  void initState() {
    super.initState();
    // A launch that already knows where it is going (a deep link or a
    // shortcut) skips the brand intro instead of showing it over the target.
    if (WidgetsBinding.instance.platformDispatcher.defaultRouteName != '/') {
      _introDone = true;
    }
    WidgetsBinding.instance.addObserver(this);
    _initShareIntent();
    _initWidgetClicks();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // A tap on a notification action while the app was killed stores its
      // route before the app finishes starting (design section 5.24).
      _consumeStoredRoute();
      _maybeAskPermissions();
    });
  }

  @override
  void dispose() {
    _shareSubscription?.cancel();
    _widgetSubscription?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Handles the launch uri of a home screen widget: the add button opens
  /// quick add, everything else simply lands in the app (design 7.8).
  void _initWidgetClicks() {
    _widgetSubscription = HomeWidget.widgetClicked.listen(
      (uri) {
        if (uri != null) _onWidgetUri(uri);
      },
      onError: (Object _) {
        // A missing widget platform must never break start up.
      },
    );
    unawaited(
      HomeWidget.initiallyLaunchedFromHomeWidget().then((uri) {
        if (uri != null) _onWidgetUri(uri);
      }).catchError((Object error) {
        // No widget platform (tests, desktop): keep the reason on record.
        debugPrint('widget launch uri failed: $error');
      }),
    );
  }

  void _onWidgetUri(Uri uri) {
    if (uri.host != 'quickadd') return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final navigator = navigatorKey.currentState;
      if (navigator == null) return;
      showModalBottomSheet<void>(
        context: navigator.context,
        isScrollControlled: true,
        builder: (_) => const QuickAddSheet(),
      );
    });
  }

  /// Listens for text shared from other apps (design section 6.2).
  void _initShareIntent() {
    final intent = ReceiveSharingIntent.instance;
    _shareSubscription =
        intent.getMediaStream().listen(_onSharedMedia, onError: (Object _) {
      // A broken intent must never crash the app.
    });
    unawaited(intent.getInitialMedia().then((media) {
      _onSharedMedia(media);
      return intent.reset();
    }).catchError((Object error) {
      // A missing platform or a broken intent must never crash start up.
      debugPrint('share intent failed: $error');
    }));
  }

  void _onSharedMedia(List<SharedMediaFile> media) {
    final text = media
        .where((file) => file.type == SharedMediaType.text)
        .map((file) => file.path.trim())
        .where((value) => value.isNotEmpty)
        .join('\n');
    if (text.isEmpty) return;
    ref.read(pendingShareProvider.notifier).set(text);
    _pushShareIntake(text);
  }

  void _pushShareIntake(String text) {
    final navigator = navigatorKey.currentState;
    if (navigator == null) return;
    ref.read(pendingShareProvider.notifier).set(null);
    navigator.push(MaterialPageRoute<void>(
      builder: (_) => ShareIntakeScreen(message: text),
    ));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Covers the time zone change case: reconcile on every return to the
    // foreground (design section 4.6, point 7). The app lock also engages
    // on every return to the foreground.
    if (state == AppLifecycleState.resumed) {
      ref.read(reminderServiceProvider).syncAll();
      // A background action button may have stored a route while paused.
      _consumeStoredRoute();
      // The widgets may have been tapped while the app was away.
      unawaited(syncHomeWidgets(ref.read(appDatabaseProvider)).catchError(
        (Object error, StackTrace stack) {
          debugPrint('widget sync failed: $error\n$stack');
        },
      ));
      _lockIfEnabled();
    }
  }

  /// When the lock is on, the app asks for the PIN again on return.
  Future<void> _lockIfEnabled() async {
    final enabled = await ref.read(lockServiceProvider).isEnabled();
    if (enabled && mounted) {
      setState(() => _locked = true);
    }
  }

  /// Ask for the two permissions reminders depend on, exactly once after
  /// setup finishes: notifications (Android 13+) and exact alarms
  /// (Android 12+). The flag stops the system dialogs on every launch.
  Future<void> _maybeAskPermissions() async {
    try {
      final settings = ref.read(settingsRepositoryProvider);
      final onboardedFuture = ref.read(onboardedProvider.future);
      final service = ref.read(reminderServiceProvider);
      if (await settings.get('permissions_asked') == '1') return;
      if (!mounted) return;
      final onboarded = await onboardedFuture;
      if (!mounted || !onboarded) return;
      await settings.set('permissions_asked', '1');
      await service.requestNotificationPermission();
      await service.requestExactAlarmPermission();
    } catch (error, stack) {
      // A missing plugin or settings table must never block the shell.
      debugPrint('permission prompt failed: $error\n$stack');
    }
  }

  /// Opens the screen a notification action asked for, once the navigator
  /// exists (design sections 5.19 and 5.24).
  void _pushNotificationRoute(String route) {
    final navigator = navigatorKey.currentState;
    if (navigator == null) return;
    if (route == kRouteFocus) {
      navigator.push(MaterialPageRoute<void>(
        builder: (_) => const FokusHariIniScreen(),
      ));
      return;
    }
    if (route.startsWith(kRouteAttendancePrefix)) {
      final spaceId = route.substring(kRouteAttendancePrefix.length);
      if (spaceId.isEmpty) return;
      navigator.push(MaterialPageRoute<void>(
        builder: (_) => AttendanceScreen(spaceId: spaceId),
      ));
    }
  }

  /// Reads the route the background isolate stored in settings and clears
  /// it, so the picker opens exactly once.
  Future<void> _consumeStoredRoute() async {
    if (_consumingRoute) return;
    _consumingRoute = true;
    try {
      final settings = ref.read(settingsRepositoryProvider);
      final route = await settings.get(kPendingRouteKey);
      if (route == null || route.isEmpty) return;
      await settings.set(kPendingRouteKey, '');
      if (!mounted) return;
      // The route is about to open, so the intro cover must not hide it.
      if (!_introDone) setState(() => _introDone = true);
      _pushNotificationRoute(route);
    } catch (error, stack) {
      // A database that fails to open must never turn the start up route
      // into an unhandled async error.
      debugPrint('stored route failed: $error\n$stack');
    } finally {
      _consumingRoute = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Start the schedule without holding the first frame behind it: opening
    // the notification plugin, loading the time zone and reconciling a 14 day
    // window of reminders used to delay the home screen on every launch.
    // Every later sync checks that init has run, so the app is usable from
    // the first frame while the schedule fills in behind it.
    ref.watch(appInitProvider);
    ref.listen(appInitProvider, (previous, next) {
      final error = next.error;
      if (error != null) debugPrint('reminder start up failed: $error');
    });
    ref.watch(onboardedProvider);
    final locale = ref.watch(localeProvider);
    final themeMode = ref.watch(themeModeProvider);
    final accent = ref.watch(accentColorProvider);
    final amoled = ref.watch(amoledProvider);
    final highContrast = ref.watch(highContrastProvider).value ?? false;
    final fontScale = ref.watch(fontScaleProvider);
    final lockAsync = ref.watch(appLockEnabledProvider);
    // Until the settings row is read the lock state is unknown, and the app
    // must not show its content in that window (a deep link skips the intro
    // that would otherwise cover it).
    final lockKnown = lockAsync.hasValue || lockAsync.hasError;
    final lockEnabled = lockAsync.value ?? false;
    // Read by didPopRoute without touching ref from the observer callback.
    _lockEnabled = lockEnabled;
    _lockKnown = lockKnown;
    // Keeps the schedule in line with every task change.
    ref.watch(reminderSyncProvider);
    // One soft notice when a completion frees a waiting task (design 5.27).
    ref.watch(unblockNoticeProvider);
    // Keeps the home screen widgets in line with the data (design 7.8).
    ref.watch(homeWidgetSyncProvider);

    // A tap on the action button while the app was already alive lands
    // here instead of in settings (design section 5.24).
    ref.listen(pendingNotificationRouteProvider, (previous, next) {
      if (next == null) return;
      ref.read(pendingNotificationRouteProvider.notifier).set(null);
      _pushNotificationRoute(next);
    });

    return MaterialApp(
      title: 'Lekas',
      // Android can kill the process in the background; the engine then
      // restores the shell's tab (and anything else that registers a
      // restorable) instead of starting from scratch.
      restorationScopeId: 'lekas',
      navigatorKey: navigatorKey,
      onGenerateInitialRoutes: (initial) {
        final taskId = taskIdFromLink(initial);
        if (taskId != null) {
          return [
            MaterialPageRoute<void>(
              settings: RouteSettings(name: initial),
              builder: (_) => TaskDetailScreen(taskId: taskId),
            ),
          ];
        }
        // A shortcut cold start lands on the shell, with the requested
        // screen (cards) or action (quick add) on top.
        final shortcut = appShortcutRoute(initial);
        if (shortcut == AppShortcutTarget.cards) {
          return [
            MaterialPageRoute<void>(
              settings: const RouteSettings(name: '/'),
              builder: (_) => const _Home(),
            ),
            MaterialPageRoute<void>(
              builder: (_) => const FlashcardsScreen(),
            ),
          ];
        }
        if (shortcut == AppShortcutTarget.quickAdd) {
          shellIntent.value = ShellIntent.quickAdd;
        }
        return [
          MaterialPageRoute<void>(
            settings: const RouteSettings(name: '/'),
            builder: (_) => const _Home(),
          ),
        ];
      },
      onGenerateRoute: (settings) {
        final name = settings.name ?? '';
        final taskId = taskIdFromLink(name);
        if (taskId != null) {
          return MaterialPageRoute<void>(
            builder: (_) => TaskDetailScreen(taskId: taskId),
          );
        }
        // App shortcuts route through the same parser. While the shell is
        // already running, today and quick add only ask it for an action:
        // a transparent route is pushed and removed at once so the back
        // stack stays exactly as it was.
        switch (appShortcutRoute(name)) {
          case AppShortcutTarget.cards:
            return MaterialPageRoute<void>(
              builder: (_) => const FlashcardsScreen(),
            );
          case AppShortcutTarget.today:
            shellIntent.value = ShellIntent.today;
            return _ShellIntentRoute();
          case AppShortcutTarget.quickAdd:
            shellIntent.value = ShellIntent.quickAdd;
            return _ShellIntentRoute();
          case AppShortcutTarget.task:
          case AppShortcutTarget.none:
            // An unknown link must not push a second shell on top of the
            // running one; the self removing route does nothing.
            return _ShellIntentRoute();
        }
      },
      locale: locale.value ?? const Locale('id'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: AppTheme.lightTheme(
        seed: accent.value,
        contrast: highContrast,
      ),
      darkTheme: AppTheme.darkTheme(
        seed: accent.value,
        amoled: amoled.value ?? false,
        contrast: highContrast,
      ),
      themeMode: themeMode.value ?? ThemeMode.system,
      // The unlock gate sits above the running app, so unlocking never
      // rebuilds the navigation stack behind it.
      builder: (context, child) {
        final scale =
            MediaQuery.textScalerOf(context).scale(1.0) *
                (fontScale.value ?? 1.0);
        // Edge to edge: transparent system bars, with icon brightness that
        // matches the theme under them.
        final dark = Theme.of(context).brightness == Brightness.dark;
        final overlay =
            (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
                .copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarIconBrightness:
              dark ? Brightness.light : Brightness.dark,
        );
        // The intro and the lock sit on the dark brand gradient, so their
        // area keeps light icons whatever the app theme is.
        const onBrand = SystemUiOverlayStyle.light;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: overlay,
          child: MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: Stack(
              children: [
                child!,
                // The lock state is a database read; until it answers the
                // content stays covered instead of being visible and
                // tappable for a few frames.
                if (!lockKnown)
                  const AnnotatedRegion<SystemUiOverlayStyle>(
                    value: onBrand,
                    child: _LockCover(),
                  ),
                if (lockEnabled && _locked)
                  AnnotatedRegion<SystemUiOverlayStyle>(
                    value: onBrand,
                    child: UnlockScreen(
                      onUnlock: () => setState(() => _locked = false),
                    ),
                  ),
                if (!_introDone)
                  AnnotatedRegion<SystemUiOverlayStyle>(
                    value: onBrand,
                    child: IntroSplash(
                      onDone: () => setState(() => _introDone = true),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The brand cover shown for the few frames before the app lock state is
/// known, so no screen content peeks through.
class _LockCover extends StatelessWidget {
  const _LockCover();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(gradient: AppGradients.aurora),
      child: Center(
        child: CircularProgressIndicator(color: Colors.white),
      ),
    );
  }
}

class _Home extends ConsumerStatefulWidget {
  const _Home();

  @override
  ConsumerState<_Home> createState() => _HomeState();
}

class _HomeState extends ConsumerState<_Home> {
  /// True once a shared message opened this launch, so the update screen
  /// does not land on top of it.
  bool _shareOpened = false;

  @override
  void initState() {
    super.initState();
    // A share that arrived before the navigator existed is handled here,
    // and an update gets its one "what's new" screen.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _consumePendingShare();
      _maybeShowWhatsNew();
    });
  }

  /// Shows the highlights once per version, only for someone upgrading: a
  /// fresh install has no stored version and never sees it.
  Future<void> _maybeShowWhatsNew() async {
    try {
      final settings = ref.read(settingsRepositoryProvider);
      final onboardedFuture = ref.read(onboardedProvider.future);
      final seen = await settings.get(kWhatsNewSeenKey);
      if (!shouldShowWhatsNew(seen: seen, current: appVersion)) return;
      // A fresh install is still on the welcome screen: it must not get the
      // update screen on top of it. Setup seeds the key for the next launch.
      if (!await onboardedFuture) return;
      // A shared message is what the user asked for; the update screen
      // waits for the next launch instead of covering it.
      if (_shareOpened) return;
      if (!mounted) return;
      final navigator = navigatorKey.currentState;
      if (navigator == null) return;
      await navigator.push(
        MaterialPageRoute<void>(builder: (_) => const WhatsNewScreen()),
      );
      // Marked after it was shown: a failed push is retried next launch,
      // and at worst a repeat is one extra screen, never a loop.
      await settings.set(kWhatsNewSeenKey, appVersion);
    } catch (error, stack) {
      // A missing settings table must never block the shell.
      debugPrint('whats new failed: $error\n$stack');
    }
  }

  void _consumePendingShare() {
    if (!mounted) return;
    final pending = ref.read(pendingShareProvider);
    if (pending == null) return;
    ref.read(pendingShareProvider.notifier).set(null);
    final navigator = navigatorKey.currentState;
    if (navigator == null) return;
    _shareOpened = true;
    navigator.push(MaterialPageRoute<void>(
      builder: (_) => ShareIntakeScreen(message: pending),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final onboarded = ref.watch(onboardedProvider);
    // After setup the flag is re-read through an invalidate. The skip flags
    // keep the current screen during that reload, so the swap to the shell
    // never flashes a spinner in between.
    return onboarded.when(
      data: (value) => value ? const HomeShell() : const OnboardingScreen(),
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stack) => const OnboardingScreen(),
      skipLoadingOnReload: true,
    );
  }
}

/// A transparent route that removes itself on the next frame. Used when a
/// shortcut was fully handled by [shellIntent]: the navigator still needs a
/// route to push, but the back stack must come out unchanged.
class _ShellIntentRoute extends PageRouteBuilder<void> {
  _ShellIntentRoute()
      : super(
          opaque: false,
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
          pageBuilder: (context, animation, secondaryAnimation) =>
              const _ImmediatePop(),
        );
}

class _ImmediatePop extends StatefulWidget {
  const _ImmediatePop();

  @override
  State<_ImmediatePop> createState() => _ImmediatePopState();
}

class _ImmediatePopState extends State<_ImmediatePop> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final route = ModalRoute.of(context);
      if (route == null) return;
      // Remove exactly this route, never the top one: the shell may have
      // opened the quick add sheet in the same frame, and pop() would close
      // that instead.
      Navigator.of(context).removeRoute(route);
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
