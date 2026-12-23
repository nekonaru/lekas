import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/components/motion.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../quick_add/quick_add_sheet.dart';
import '../settings/backup_screen.dart';
import '../settings/diagnostic_screen.dart';
import '../tasks/morning_night_summary.dart';
import '../tasks/overdue_reminder_screen.dart';
import '../tasks/quick_add_suara_screen.dart';
import '../tasks/saved_filter_screen.dart';
import '../tasks/batch_edit_screen.dart';
import '../tasks/daily_review_screen.dart';
import '../tasks/search_filter_screen.dart';
import '../tasks/statistik_rekap_screen.dart';
import '../tasks/tautan_cepat_screen.dart';
import '../tasks/task_template_screen.dart';
import '../tasks/trash_screen.dart';
import '../tasks/tunda_smart_screen.dart';
import '../calendar/calendar_screen.dart';
import '../ics/ics_screen.dart';
import '../calendar/week_planner_screen.dart';
import '../csv/csv_screen.dart';
import '../search/global_search_screen.dart';
import '../kebiasaan/kebiasaan_screen.dart';
import '../study/transcript_screen.dart';
import '../study/exam_simulation_screen.dart';
import '../study/flashcards_screen.dart';
import '../study/jurnal_screen.dart';
import '../study/session_log_screen.dart';
import '../study/statistik_belajar_screen.dart';
import '../semester/semester_screen.dart';
import '../settings/settings_screen.dart';
import '../spaces/spaces_screen.dart';
import '../today/today_screen.dart';
import '../../core/shell_intents.dart';
import '../../core/theme.dart';
import '../../core/design_tokens.dart';
import '../../domain/layout.dart';
import '../../core/constants.dart';
import '../../core/components/lekas_logo.dart';
import '../../core/version_checker.dart';
import '../settings/update_dialog.dart';
import '../../l10n/app_localizations.dart';
import 'command_palette.dart';

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> with RestorationMixin {
  /// The selected tab survives Android killing the process in the
  /// background: the engine restores the bucket on the next launch.
  final RestorableInt _tab = RestorableInt(0);

  int get _i => _tab.value;
  set _i(int value) => _tab.value = value;

  @override
  String? get restorationId => 'home_shell';

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    registerForRestoration(_tab, 'tab');
  }

  late final List<Widget> _pages;

  @override
  void dispose() {
    shellIntent.removeListener(_consumeShellIntent);
    _tab.dispose();
    super.dispose();
  }

  /// The drawer lives inside this state's own Scaffold, and a lookup with
  /// [Scaffold.maybeOf] from this context walks above it, where there is no
  /// Scaffold to find: the old check always came back null and the drawer
  /// stayed open underneath every screen pushed from it. The key reaches the
  /// Scaffold state directly instead.
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    // A shortcut or deep link that arrived while the shell was alive asks
    // for one action here instead of pushing a second shell.
    shellIntent.addListener(_consumeShellIntent);
    _pages = const [
      TodayScreen(),
      SpacesScreen(view: SpaceView.free, embedded: true),
      SemesterScreen(embedded: true),
      CalendarScreen(),
      SettingsScreen(),
    ];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Once a day, quietly: ask GitHub whether a newer release exists and,
      // only then, offer the download. Off via the settings switch.
      _maybeCheckForUpdate();
    });
    // An intent set before the shell existed (cold start from a shortcut)
    // is applied too, not only later changes.
    _consumeShellIntent();
  }

  /// The background half of the update check: silent unless an update is
  /// actually there, rate limited to once a day, and skipped entirely when
  /// the user turned it off or the check fails.
  Future<void> _maybeCheckForUpdate() async {
    try {
      final settings = ref.read(settingsRepositoryProvider);
      // Captured before the awaits: the shell can be disposed meanwhile.
      final checker = ref.read(versionCheckerProvider);
      if ((await settings.get('auto_update_check')) == '0') return;
      final last = int.tryParse(await settings.get('last_version_check_at') ?? '0') ?? 0;
      final now = DateTime.now().millisecondsSinceEpoch;
      if (now - last < 24 * 60 * 60 * 1000) return;
      final result = await checker.check();
      // A failed check (no network) is not stamped: the next launch tries
      // again instead of waiting a whole day.
      if (result is UpdateCheckFailed) return;
      await settings.set('last_version_check_at', '$now');
      if (!mounted) return;
      if (result is! UpdateAvailable) return;
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.updateAvailableShort(result.version)),
          action: SnackBarAction(
            label: l10n.updateDownload,
            onPressed: () => openUpdateUrl(result.url),
          ),
        ),
      );
    } catch (_) {
      // No network, no GitHub, no permission: the check stays silent.
    }
  }

  /// Applies a pending shortcut intent once, after the next frame so the
  /// shell is laid out before a sheet or a push needs its context.
  void _consumeShellIntent() {
    final intent = shellIntent.value;
    if (intent == null) return;
    shellIntent.value = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      switch (intent) {
        case ShellIntent.today:
          setState(() => _i = 0);
        case ShellIntent.spaces:
          setState(() => _i = 1);
        case ShellIntent.semester:
          setState(() => _i = 2);
        case ShellIntent.calendar:
          setState(() => _i = 3);
        case ShellIntent.settings:
          setState(() => _i = 4);
        case ShellIntent.cards:
          _push(const FlashcardsScreen());
        case ShellIntent.quickAdd:
          _openQuickAdd();
      }
    });
    // addPostFrameCallback does not schedule a frame by itself: an intent
    // arriving while the app is idle would otherwise wait forever.
    WidgetsBinding.instance.scheduleFrame();
  }

  /// Closes the navigation drawer when it is open, so a push does not leave
  /// the drawer sitting behind the new screen.
  void _closeDrawer() {
    final state = _scaffoldKey.currentState;
    if (state == null) return;
    if (state.isDrawerOpen || state.isEndDrawerOpen) {
      Navigator.pop(context);
    }
  }

  void _push(Widget screen) {
    _closeDrawer();
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => screen));
  }

  void _openQuickAdd() {
    _closeDrawer();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const QuickAddSheet(),
    );
  }

  /// Smart snooze needs one task: show the tasks that are due soon or late
  /// and open the snooze options for the chosen one (design section 5.5).
  Future<void> _openSmartSnooze() async {
    final l10n = AppLocalizations.of(context)!;
    _closeDrawer();
    final tasks = await ref
        .read(taskRepositoryProvider)
        .getTasks(includeInbox: true)
        .then(
          (list) =>
              list
                  .where(
                    (task) =>
                        task.status != 'done' &&
                        task.deadline != null &&
                        task.deletedAt == null,
                  )
                  .toList()
                ..sort((a, b) => (a.deadline ?? 0).compareTo(b.deadline ?? 0)),
        );
    if (!mounted) return;
    if (tasks.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.emptyToday)));
      return;
    }
    final picked = await showModalBottomSheet<Task>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          children: [
            for (final task in tasks.take(20))
              ListTile(
                leading: const Icon(Icons.snooze),
                title: Text(task.title),
                onTap: () => Navigator.pop(sheetContext, task),
              ),
          ],
        ),
      ),
    );
    if (picked == null || !mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => TundaSmartScreen(taskId: picked.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final labels = [
      l10n.todayTitle,
      l10n.kategoriTitle,
      l10n.semesterTitle,
      l10n.calendarTitle,
      l10n.settingsTitle,
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        // Phones keep the bottom bar; tablets, foldables and wide windows
        // get a side rail so the content keeps the vertical space.
        final wide = usesNavigationRail(constraints.maxWidth);
        return PopScope(
      // Android back first returns to the Today tab, then leaves the app,
      // the order every native tabbed app uses.
      canPop: _i == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _i != 0) setState(() => _i = 0);
      },
      child: Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        actions: const [CommandPaletteButton()],
        toolbarHeight: 68,
        title: AnimatedSwitcher(
          duration: motionDuration(context, AppMotion.fast),
          switchInCurve: AppMotion.ease,
          switchOutCurve: AppMotion.ease,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.3),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
          child: Row(
            key: ValueKey(labels[_i]),
            mainAxisSize: MainAxisSize.min,
            children: [
              // The tab name gets a small gradient marker: the one bit of
              // brand colour in an otherwise quiet header.
              Container(
                width: 6,
                height: 26,
                decoration: BoxDecoration(
                  gradient: AppTheme.brandGradient,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  labels[_i],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
      // A flat, low elevation drawer: the brand band up top, the sections
      // grouped with icons below, so the menu reads as one calm surface.
      drawer: NavigationDrawer(
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
        children: [
          _drawerHeader(context),
          // Tasks first: the tools that end at a task being done.
          _drawerSection(l10n.drawerSectionTasks, Icons.checklist),
          _drawerTile(Icons.add_circle_outline, l10n.quickAddMenuLabel, _openQuickAdd),
          _drawerTile(
            Icons.mic_none,
            l10n.voiceQuickAddTitle,
            () => _push(const QuickAddSuaraScreen()),
          ),
          _drawerTile(
            Icons.snooze,
            l10n.smartSnoozeLabel,
            _openSmartSnooze,
          ),
          _drawerTile(
            Icons.search,
            l10n.searchFilterTitle,
            () => _push(const SearchFilterScreen()),
          ),
          _drawerTile(
            Icons.travel_explore_outlined,
            l10n.globalSearchTitle,
            () => _push(const GlobalSearchScreen()),
          ),
          _drawerTile(
            Icons.edit_note_outlined,
            l10n.batchEditMenu,
            () => _push(const BatchEditScreen(taskIds: [])),
          ),
          _drawerTile(
            Icons.bookmark_border,
            l10n.savedViewsTitle,
            () => _push(const SavedFilterScreen()),
          ),
          _drawerTile(
            Icons.description_outlined,
            l10n.taskTemplatesTitle,
            () => _push(const TaskTemplateScreen()),
          ),
          _drawerTile(
            Icons.access_time,
            l10n.morningNightSummaryShort,
            () => _push(const MorningNightSummaryScreen()),
          ),
          _drawerTile(
            Icons.view_week_outlined,
            l10n.weekPlannerTitle,
            () => _push(const WeekPlannerScreen()),
          ),
          _drawerTile(
            Icons.assignment_turned_in_outlined,
            l10n.dailyReviewTitle,
            () => _push(const DailyReviewScreen()),
          ),
          _drawerTile(
            Icons.warning_amber_outlined,
            l10n.overdueTasksMenuLabel,
            () => _push(const OverdueReminderScreen()),
          ),
          _drawerTile(
            Icons.bar_chart,
            l10n.semesterStatsTitle,
            () => _push(const StatistikRekapScreen()),
          ),
          _drawerTile(
            Icons.link,
            l10n.globalQuickLinksTitle,
            () => _push(const TautanCepatScreen()),
          ),
          // Study: the learning loop between tasks.
          _drawerSection(l10n.drawerSectionStudy, Icons.auto_stories_outlined),
          _FlashcardsTile(
            onTap: () => _push(const FlashcardsScreen()),
          ),
          _drawerTile(
            Icons.description_outlined,
            l10n.transcriptTitle,
            () => _push(const TranscriptScreen()),
          ),
          _drawerTile(
            Icons.grade_outlined,
            l10n.examSimulationTitle,
            () => _push(const ExamSimulationScreen(spaceId: null)),
          ),
          _drawerTile(
            Icons.local_fire_department_outlined,
            l10n.kebiasaanTitle,
            () => _push(const KebiasaanScreen()),
          ),
          _drawerTile(
            Icons.menu_book_outlined,
            l10n.journalTitle,
            () => _push(const JurnalScreen()),
          ),
          _drawerTile(
            Icons.history_toggle_off_outlined,
            l10n.sessionLogTitle,
            () => _push(const SessionLogScreen()),
          ),
          _drawerTile(
            Icons.insights_outlined,
            l10n.studyStatsTitle,
            () => _push(const StatistikBelajarScreen()),
          ),
          // Data tools: backups and the reminder checker answer the same
          // job at different times.
          _drawerSection(l10n.drawerSectionData, Icons.storage_outlined),
          _drawerTile(
            Icons.file_download_outlined,
            l10n.exportBackupShort,
            () => _push(const BackupScreen()),
          ),
          _drawerTile(
            Icons.file_upload_outlined,
            l10n.importBackupShort,
            () => _push(const BackupScreen()),
          ),
          _drawerTile(
            Icons.notifications_active_outlined,
            l10n.checkReminder,
            () => _push(const DiagnosticScreen()),
          ),
          _drawerTile(
            Icons.event_note_outlined,
            l10n.calendarIcsTitle,
            () => _push(const IcsScreen()),
          ),
          _drawerTile(
            Icons.table_chart_outlined,
            l10n.csvTitle,
            () => _push(const CsvScreen()),
          ),
          // Housekeeping last: the trash, where deletes can still come back.
          _drawerSection(l10n.drawerSectionSystem, Icons.tune),
          _TrashTile(onTap: () => _push(const TrashScreen())),
          const SizedBox(height: 8),
          _drawerFooter(context),
        ],
      ),
      // Material 3 fade-through between tabs: the old page fades out while
      // the new one fades in and settles from 94% scale.
      body: wide
          ? Row(
              children: [
                NavigationRail(
                  selectedIndex: _i,
                  onDestinationSelected: _selectTab,
                  labelType:
                      shellLayoutFor(constraints.maxWidth) ==
                              ShellLayout.expanded
                          ? NavigationRailLabelType.all
                          : NavigationRailLabelType.selected,
                  destinations: [
                    for (var index = 0; index < labels.length; index++)
                      NavigationRailDestination(
                        icon: Icon(_icons(index)),
                        selectedIcon: Icon(_selectedIcons(index)),
                        label: Text(labels[index]),
                      ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: _tabContent()),
              ],
            )
          : _tabContent(),
      bottomNavigationBar: wide
          ? null
          : _BottomNavSurface(
              child: NavigationBar(
                selectedIndex: _i,
                onDestinationSelected: _selectTab,
                destinations: labels.asMap().entries.map((e) {
                  return NavigationDestination(
                    icon: Icon(_icons(e.key)),
                    selectedIcon: Icon(_selectedIcons(e.key)),
                    label: e.value,
                  );
                }).toList(),
              ),
            ),
      ),
    );
      },
    );
  }

  /// Switches tabs from either the bottom bar or the rail, with the same
  /// tactile answer.
  void _selectTab(int index) {
    if (index == _i) return;
    HapticFeedback.selectionClick();
    setState(() => _i = index);
  }

  Widget _tabContent() {
    return AnimatedSwitcher(
      duration: motionDuration(context, AppMotion.normal),
      switchInCurve: AppMotion.ease,
      switchOutCurve: AppMotion.ease,
      transitionBuilder: (child, animation) {
        final curved =
            CurvedAnimation(parent: animation, curve: AppMotion.ease);
        // A fade with a short upward settle reads closer to a native tab
        // switch than a zoom, and never makes text look like it breathes.
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.015),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
      child: KeyedSubtree(key: ValueKey(_i), child: _pages[_i]),
    );
  }

  /// The brand band: the aurora gradient behind the logo, so the drawer
  /// opens with the same mark as the launcher, plus the tagline and the
  /// running version. Rounded at the bottom so it reads as a card laid on
  /// the drawer, not a strip cut off by it.
  Widget _drawerHeader(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        bottom: Radius.circular(AppRadius.hero),
      ),
      child: Container(
        decoration: const BoxDecoration(gradient: AppGradients.aurora),
        child: Stack(
          children: [
            Positioned(
              right: -30,
              top: -40,
              child: _glowCircle(120, 0.14),
            ),
            Positioned(
              left: -24,
              bottom: -52,
              child: _glowCircle(104, 0.10),
            ),
            SafeArea(
              top: true,
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const LekasLogo(size: 46),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Lekas',
                            style: text.headlineSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            AppLocalizations.of(context)!.splashTagline,
                            style: text.bodySmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius:
                            BorderRadius.circular(AppRadius.pill),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Text(
                        'v$appVersion',
                        style: text.labelSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// A translucent disc that gives the header its depth without an image.
  Widget _glowCircle(double size, double opacity) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: opacity),
      ),
    );
  }

  /// One row of the drawer: a soft tinted glyph, the label, and an optional
  /// badge (used for the trash count). The whole row closes the drawer
  /// before running its action.
  Widget _drawerTile(
    IconData icon,
    String label,
    VoidCallback onTap, {
    String? badge,
  }) {
    final colors = Theme.of(context).colorScheme;
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              colors.primary.withValues(alpha: 0.16),
              colors.secondary.withValues(alpha: 0.09),
            ],
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, size: 20, color: colors.primary),
      ),
      title: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
      trailing: badge == null
          ? null
          : Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                badge,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colors.onPrimaryContainer,
                    ),
              ),
            ),
      onTap: onTap,
    );
  }

  /// The small caps section header of the drawer, in the accent color with
  /// a leading glyph, so the menu groups visually the way it works.
  Widget _drawerSection(String label, IconData icon) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
      child: Row(
        children: [
          Icon(icon, size: 15, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.3,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  /// A quiet footer under the sections: the running version and the one
  /// line promise of the app.
  Widget _drawerFooter(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
      child: Row(
        children: [
          Icon(Icons.favorite, size: 13, color: Colors.pinkAccent.shade200),
          const SizedBox(width: 6),
          Text(
            'Lekas v$appVersion',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant.withValues(alpha: 0.8),
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }

  IconData _icons(int index) {
    switch (index) {
      case 0:
        return Icons.today_outlined;
      case 1:
        return Icons.category_outlined;
      case 2:
        return Icons.school_outlined;
      case 3:
        return Icons.calendar_month_outlined;
      case 4:
        return Icons.settings_outlined;
      default:
        return Icons.today_outlined;
    }
  }

  /// The filled twin shown on the tab that is open, so the active tab
  /// reads as one motion instead of a plain color change.
  IconData _selectedIcons(int index) {
    switch (index) {
      case 0:
        return Icons.today;
      case 1:
        return Icons.category;
      case 2:
        return Icons.school;
      case 3:
        return Icons.calendar_month;
      case 4:
        return Icons.settings;
      default:
        return Icons.today;
    }
  }
}

/// The Flashcards row with a live badge counting the cards due today.
class _FlashcardsTile extends ConsumerWidget {
  const _FlashcardsTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    return StreamBuilder<int>(
      stream: ref.watch(flashcardRepositoryProvider).watchDueCount(),
      builder: (context, snapshot) {
        final due = snapshot.data ?? 0;
        return ListTile(
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.style_outlined, size: 20, color: colors.primary),
          ),
          title: Text(AppLocalizations.of(context)!.flashcardsTitle),
          trailing: due == 0
              ? null
              : Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$due',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: colors.onPrimaryContainer,
                        ),
                  ),
                ),
          onTap: onTap,
        );
      },
    );
  }
}

/// The trash row with a live count badge instead of a guess.
class _TrashTile extends ConsumerWidget {
  const _TrashTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    return StreamBuilder<int>(
      stream: ref.watch(taskRepositoryProvider).watchTrashCount(),
      builder: (context, snapshot) {
        final count = snapshot.data ?? 0;
        return ListTile(
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.delete_outline, size: 20, color: colors.primary),
          ),
          title: Text(AppLocalizations.of(context)!.trashTitle),
          trailing: count == 0
              ? null
              : Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$count',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: colors.onPrimaryContainer,
                        ),
                  ),
                ),
          onTap: onTap,
        );
      },
    );
  }
}

/// The docked navigation surface of v6: rounded top corners and a hairline
/// edge around the theme's navigation bar, so the bar reads as a sheet
/// resting on the content instead of a plain strip. The bar itself stays a
/// real [NavigationBar], keeping its semantics and its safe area handling.
class _BottomNavSurface extends StatelessWidget {
  const _BottomNavSurface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    const rounded = BorderRadius.vertical(
      top: Radius.circular(AppRadius.large),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: rounded,
        border: Border(
          top: BorderSide(
            color: colors.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
      ),
      child: ClipRRect(borderRadius: rounded, child: child),
    );
  }
}
