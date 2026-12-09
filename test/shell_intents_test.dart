import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lekas/core/shell_intents.dart';
import 'package:lekas/data/database.dart';
import 'package:lekas/data/providers.dart';
import 'package:lekas/features/home/home_shell.dart';
import 'package:lekas/features/quick_add/quick_add_sheet.dart';
import 'package:lekas/features/study/flashcards_screen.dart';
import 'package:lekas/features/today/today_screen.dart';
import 'package:lekas/l10n/app_localizations.dart';

import 'test_surface.dart';

/// A shortcut tapped while the shell is already running must act on the
/// existing shell, never push a second one. These checks drive the shared
/// [shellIntent] notifier the way the Navigator route handler does.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  setUp(() {
    shellIntent.value = null;
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final name in [
      'dexterous.com/flutter/local_notifications',
      'dexterous.com/flutter_local_notifications',
      'dexterous.com/flutter_local_notifications_methods',
      'home_widget',
      'lekas/platform',
      'receive_sharing_intent',
    ]) {
      messenger.setMockMethodCallHandler(MethodChannel(name), (_) async => true);
    }
  });

  tearDown(() {
    shellIntent.value = null;
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final name in [
      'dexterous.com/flutter/local_notifications',
      'dexterous.com/flutter_local_notifications',
      'dexterous.com/flutter_local_notifications_methods',
      'home_widget',
      'lekas/platform',
      'receive_sharing_intent',
    ]) {
      messenger.setMockMethodCallHandler(MethodChannel(name), null);
    }
  });

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump(const Duration(milliseconds: 350));
  }

  Future<AppDatabase> pumpShell(WidgetTester tester) async {
    // The phone layout, with the bottom NavigationBar these tests tap.
    usePhoneSurface(tester);
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const HomeShell(),
        ),
      ),
    );
    await settle(tester);
    return db;
  }

  Future<void> disposeTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 10));
  }

  testWidgets('a today intent returns to the Today tab', (tester) async {
    await pumpShell(tester);
    // Leave Today first, so the intent has something to change.
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Semester'),
      ),
    );
    await settle(tester);
    expect(find.byType(TodayScreen), findsNothing);

    shellIntent.value = ShellIntent.today;
    await settle(tester);

    expect(find.byType(TodayScreen), findsOneWidget);
    expect(find.byType(HomeShell), findsOneWidget);
    await disposeTree(tester);
  });

  testWidgets('a quick add intent opens the sheet on the same shell',
      (tester) async {
    await pumpShell(tester);

    shellIntent.value = ShellIntent.quickAdd;
    await settle(tester);

    expect(find.byType(QuickAddSheet), findsOneWidget);
    expect(find.byType(HomeShell), findsOneWidget);
    await disposeTree(tester);
  });

  testWidgets('a cards intent opens the deck screen', (tester) async {
    await pumpShell(tester);

    shellIntent.value = ShellIntent.cards;
    await settle(tester);

    expect(find.byType(FlashcardsScreen), findsOneWidget);
    await disposeTree(tester);
  });

  testWidgets('system back returns to Today before leaving the app',
      (tester) async {
    await pumpShell(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Semester'),
      ),
    );
    await settle(tester);
    expect(find.byType(TodayScreen), findsNothing);

    await tester.binding.handlePopRoute();
    await settle(tester);

    expect(find.byType(TodayScreen), findsOneWidget);
    await disposeTree(tester);
  });

  testWidgets('one intent runs once', (tester) async {
    await pumpShell(tester);
    shellIntent.value = ShellIntent.quickAdd;
    await settle(tester);
    expect(find.byType(QuickAddSheet), findsOneWidget);
    // The notifier is cleared after consuming.
    expect(shellIntent.value, isNull);
    await disposeTree(tester);
  });
}
