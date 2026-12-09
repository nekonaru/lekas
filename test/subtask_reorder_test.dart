import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lekas/data/database.dart';
import 'package:lekas/data/subtask_repository.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('reorder writes every new position in one batch', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.into(db.tasks).insert(Task(
          id: 't1',
          title: 'Tugas',
          priority: 1,
          status: 'todo',
          isGroup: false,
          pinned: false,
          inbox: false,
          createdAt: now,
          updatedAt: now,
        ));
    final repo = SubtaskRepository(db);
    for (var i = 0; i < 3; i++) {
      await repo.insertSubtask(Subtask(
        id: 's$i',
        taskId: 't1',
        title: 'Sub $i',
        done: false,
        sortOrder: i,
        updatedAt: now,
      ));
    }

    final rows = await repo.getSubtasks('t1');
    final reordered = [rows[2], rows[0], rows[1]];
    await repo.reorderSubtasks(reordered);

    final after = await repo.getSubtasks('t1');
    expect(after.map((row) => row.id), ['s2', 's0', 's1']);
    expect(after.map((row) => row.sortOrder), [0, 1, 2]);
  });
}
