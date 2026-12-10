import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lekas/data/database.dart';
import 'package:lekas/data/providers.dart';
import 'package:lekas/features/calendar/calendar_screen.dart';
import 'package:lekas/features/home/home_shell.dart';
import 'package:lekas/features/tasks/trash_screen.dart';
import 'package:lekas/l10n/app_localizations.dart';

import 'test_surface.dart';

/// The palette searches every app action and runs it on tap: a tab entry
/// switches the shell, a screen entry pushes.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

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
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    return db;
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump(const Duration(milliseconds: 350));
  }

  Future<void> openPalette(WidgetTester tester) async {
    await tester.tap(find.descendant(
      of: find.byType(AppBar),
      matching: find.byIcon(Icons.search),
    ));
    await settle(tester);
  }

  testWidgets('a tab entry switches the shell tab', (tester) async {
    await pumpShell(tester);
    await openPalette(tester);

    await tester.enterText(find.byType(TextField), 'calendar');
    await tester.pump();
    await tester.tap(find.descendant(
      of: find.byType(BottomSheet),
      matching: find.text('Calendar'),
    ));
    await settle(tester);

    expect(find.byType(CalendarScreen), findsOneWidget);
    // No second shell was pushed: the palette acted on the running one.
    expect(find.byType(HomeShell), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 10));
  });

  testWidgets('a screen entry is pushed', (tester) async {
    await pumpShell(tester);
    await openPalette(tester);

    await tester.enterText(find.byType(TextField), 'trash');
    await tester.pump();
    await tester.tap(find.descendant(
      of: find.byType(BottomSheet),
      matching: find.text('Trash'),
    ));
    await settle(tester);

    expect(find.byType(TrashScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 10));
  });

  testWidgets('a query with no match says so', (tester) async {
    await pumpShell(tester);
    await openPalette(tester);

    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.pump();

    expect(find.text('Nothing matches that search.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 10));
  });
}
