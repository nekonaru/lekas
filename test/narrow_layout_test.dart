import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lekas/data/database.dart';
import 'package:lekas/data/providers.dart';
import 'package:lekas/features/home/home_shell.dart';
import 'package:lekas/features/semester/semester_screen.dart';
import 'package:lekas/features/spaces/spaces_screen.dart';
import 'package:lekas/features/tasks/duplicate_detection_screen.dart';
import 'package:lekas/features/tasks/export_gambar_pdf_screen.dart';
import 'package:lekas/features/tasks/import_merge_screen.dart';
import 'package:lekas/features/tasks/mode_demo_screen.dart';
import 'package:lekas/features/tasks/pintasan_ikon_screen.dart';
import 'package:lekas/features/tasks/tasks_screen.dart';
import 'package:lekas/features/tasks/tugas_berulang_screen.dart';
import 'package:lekas/l10n/app_localizations.dart';

import 'test_surface.dart';

const _channels = [
  'dexterous.com/flutter/local_notifications',
  'dexterous.com/flutter_local_notifications',
  'home_widget',
  'lekas/platform',
  'receive_sharing_intent',
  'speech_to_text',
  'android_intent_handler',
];

/// Every screen must fit a 360dp phone. The suite used to run only at the
/// 800x600 default, which hid a 58 pixel overflow in the semester hero and
/// a 104 pixel one in the task filter chips.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  setUp(() {
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final name in _channels) {
      messenger.setMockMethodCallHandler(MethodChannel(name), (_) async => true);
    }
  });

  tearDown(() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final name in _channels) {
      messenger.setMockMethodCallHandler(MethodChannel(name), null);
    }
  });

  Future<void> disposeTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 10));
  }

  Widget host(AppDatabase db, Widget home) => ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: home,
        ),
      );

  testWidgets('every shell tab fits a 360dp phone', (tester) async {
    usePhoneSurface(tester);
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(host(db, const HomeShell()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(tester.takeException(), isNull, reason: 'Today');

    for (final label in ['Categories', 'Semester', 'Calendar', 'Settings']) {
      await tester.tap(find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(label),
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 350));
      expect(tester.takeException(), isNull, reason: label);
    }
    await disposeTree(tester);
  });

  final screens = <String, Widget>{
    'TugasBerulang': const TugasBerulangScreen(),
    'DuplicateDetection': const DuplicateDetectionScreen(),
    'ImportMerge': const ImportMergeScreen(),
    'ExportGambarPDF': const ExportGambarPDFScreen(),
    'Tasks': const TasksScreen(),
    'Semester': const SemesterScreen(),
    'PintasanIkon': const PintasanIkonScreen(),
    'ModeDemo': const ModeDemoScreen(),
    'SpacesCourses': const SpacesScreen(view: SpaceView.courses),
  };

  for (final entry in screens.entries) {
    testWidgets('${entry.key} fits a 360dp phone', (tester) async {
      usePhoneSurface(tester);
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await tester.pumpWidget(host(db, entry.value));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 350));
      expect(tester.takeException(), isNull);
      await disposeTree(tester);
    });
  }
}
