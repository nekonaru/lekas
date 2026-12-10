import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/gestures.dart' show kLongPressTimeout;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lekas/data/database.dart';
import 'package:lekas/data/providers.dart';
import 'package:lekas/data/task_repository.dart';
import 'package:lekas/features/calendar/day_tasks_screen.dart';
import 'package:lekas/l10n/app_localizations.dart';

/// Dragging a task chip to another hour of the day grid rewrites its deadline
/// time, the time blocking interaction.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('dropping a chip on a later hour moves the deadline',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final day = DateTime(2026, 12, 10, 9, 30);
    final repo = TaskRepository(db);
    await repo.insertTask(Task(
      id: 't1',
      title: 'Due at nine',
      priority: 1,
      status: 'todo',
      isGroup: false,
      pinned: false,
      inbox: false,
      deadline: day.millisecondsSinceEpoch,
      createdAt: 1,
      updatedAt: 1,
    ));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: DayTasksScreen(date: day),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final chip = find.byType(LongPressDraggable<String>).first;
    expect(chip, findsOneWidget);
    // Hold first so the draggable wins over the vertical scroll, then move
    // one row (44 logical pixels) up to the previous hour, which is inside
    // the short timeline viewport.
    final gesture = await tester.startGesture(tester.getCenter(chip));
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
    await gesture.moveBy(const Offset(0, -44));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    final after = await repo.getTask('t1');
    final moved = DateTime.fromMillisecondsSinceEpoch(after.deadline!);
    expect(moved.hour, 8);
    expect(moved.minute, 30);
    expect(moved.day, 10);

    // The undo banner holds a five second timer; let it fire before the
    // test ends or the framework reports a pending timer.
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 10));
  });
}
