import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lekas/data/database.dart';
import 'package:lekas/data/providers.dart';
import 'package:lekas/data/space_repository.dart';
import 'package:lekas/features/spaces/class_schedule_screen.dart';
import 'package:lekas/l10n/app_localizations.dart';

/// A clash with another course must be visible from either course's own
/// schedule, not only from the weekly planner.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('an overlapping slot shows the conflict warning', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final now = DateTime.now().millisecondsSinceEpoch;
    for (final id in ['a', 'b']) {
      await SpaceRepository(db).insertSpace(Space(
        id: id,
        name: 'Course $id',
        color: 0xFF6366F1,
        kind: 'course',
        sortOrder: 0,
        archived: false,
        createdAt: now,
        updatedAt: now,
      ));
    }
    await db.into(db.classSlots).insert(
          ClassSlot(
            id: 'slot-a',
            spaceId: 'a',
            weekday: DateTime.monday,
            startMin: 8 * 60,
            endMin: 10 * 60,
            kind: 'lecture',
            updatedAt: now,
          ),
        );
    await db.into(db.classSlots).insert(
          ClassSlot(
            id: 'slot-b',
            spaceId: 'b',
            weekday: DateTime.monday,
            startMin: 9 * 60,
            endMin: 11 * 60,
            kind: 'lecture',
            updatedAt: now,
          ),
        );

    await tester.pumpWidget(ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
      child: const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ClassScheduleScreen(spaceId: 'a'),
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Class schedule conflict'), findsOneWidget);
    expect(find.textContaining('1 overlapping'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });
}
