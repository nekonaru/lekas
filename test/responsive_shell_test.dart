import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lekas/data/database.dart';
import 'package:lekas/data/providers.dart';
import 'package:lekas/domain/layout.dart';
import 'package:lekas/features/calendar/calendar_screen.dart';
import 'package:lekas/features/home/home_shell.dart';
import 'package:lekas/features/settings/settings_screen.dart';
import 'package:lekas/l10n/app_localizations.dart';

import 'test_surface.dart';

/// A phone keeps the bottom bar; a tablet or wide window gets the rail.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('window size classes follow the M3 breakpoints', () {
    expect(shellLayoutFor(360), ShellLayout.compact);
    expect(shellLayoutFor(599), ShellLayout.compact);
    expect(shellLayoutFor(600), ShellLayout.medium);
    expect(shellLayoutFor(839), ShellLayout.medium);
    expect(shellLayoutFor(840), ShellLayout.expanded);
    expect(usesNavigationRail(599), isFalse);
    expect(usesNavigationRail(600), isTrue);
    expect(gridColumnsFor(360), 1);
    expect(gridColumnsFor(900), 2);
  });

  setUp(() {
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final name in [
      'dexterous.com/flutter/local_notifications',
      'dexterous.com/flutter_local_notifications',
      'home_widget',
      'lekas/platform',
      'receive_sharing_intent',
    ]) {
      messenger.setMockMethodCallHandler(MethodChannel(name), (_) async => true);
    }
  });

  tearDown(() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final name in [
      'dexterous.com/flutter/local_notifications',
      'dexterous.com/flutter_local_notifications',
      'home_widget',
      'lekas/platform',
      'receive_sharing_intent',
    ]) {
      messenger.setMockMethodCallHandler(MethodChannel(name), null);
    }
  });

  Future<AppDatabase> pumpShell(WidgetTester tester) async {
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
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump(const Duration(milliseconds: 350));
    return db;
  }

  Future<void> disposeTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 10));
  }

  testWidgets('a phone shows the bottom bar, not the rail', (tester) async {
    usePhoneSurface(tester);
    await pumpShell(tester);

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);

    await disposeTree(tester);
  });

  testWidgets('the calendar puts the agenda beside the grid when wide',
      (tester) async {
    useTabletSurface(tester);
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const CalendarScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    // The wide branch is the only one with a divider and a side agenda.
    expect(find.byType(VerticalDivider), findsOneWidget);
    expect(find.byType(GridView), findsOneWidget);
    await disposeTree(tester);
  });

  testWidgets('the calendar stacks on a phone', (tester) async {
    usePhoneSurface(tester);
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const CalendarScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.byType(VerticalDivider), findsNothing);
    expect(find.byType(GridView), findsOneWidget);
    await disposeTree(tester);
  });

  testWidgets('the selected tab survives a restoration', (tester) async {
    usePhoneSurface(tester);
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          restorationScopeId: 'test',
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const HomeShell(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    await tester.tap(find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Settings'),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump(const Duration(milliseconds: 350));

    // Simulates Android killing the app and the engine restoring it.
    await tester.restartAndRestore();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.byType(SettingsScreen), findsOneWidget);
    await disposeTree(tester);
  });

  testWidgets('a tablet shows the rail and can switch tabs from it',
      (tester) async {
    useTabletSurface(tester);
    await pumpShell(tester);

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationRail),
        matching: find.text('Settings'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.byType(SettingsScreen), findsOneWidget);

    await disposeTree(tester);
  });
}
