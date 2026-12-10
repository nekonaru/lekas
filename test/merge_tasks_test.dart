import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lekas/data/database.dart';
import 'package:lekas/data/task_repository.dart';

/// Merging duplicates must keep every child row and never leave a self
/// dependency, while the merged task goes to the trash (restorable).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Task task(String id, {int? deadline}) => Task(
        id: id,
        title: id,
        priority: 1,
        status: 'todo',
        isGroup: false,
        pinned: false,
        inbox: false,
        deadline: deadline,
        createdAt: 1,
        updatedAt: 1,
      );

  test('a merge moves children and rewires dependencies', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = TaskRepository(db);
    for (final id in ['a', 'b', 'c', 'd']) {
      await repo.insertTask(task(id, deadline: id == 'b' ? 5000 : null));
    }
    await db.into(db.subtasks).insert(Subtask(
          id: 'sub-b',
          taskId: 'b',
          title: 'Sub',
          done: false,
          sortOrder: 0,
          updatedAt: 1,
        ));
    await db.into(db.tags).insert(const Tag(id: 'tag-1', name: 'uts'));
    await db
        .into(db.taskTags)
        .insert(const TaskTag(taskId: 'b', tagId: 'tag-1'));
    await db.into(db.attachments).insert(Attachment(
          id: 'att-b',
          taskId: 'b',
          kind: 'file',
          pathOrUrl: '/tmp/x.pdf',
          createdAt: 1,
        ));
    // b waits on c, d waits on b.
    await db.into(db.taskDeps).insert(const TaskDep(taskId: 'b', dependsOn: 'c'));
    await db.into(db.taskDeps).insert(const TaskDep(taskId: 'd', dependsOn: 'b'));

    await repo.mergeTasks(survivorId: 'a', mergedIds: ['b']);

    // The merged task is in the trash, not gone.
    expect((await repo.getTask('b')).deletedAt, isNotNull);
    // Children moved.
    final subtasks = await (db.select(db.subtasks)
          ..where((t) => t.taskId.equals('a')))
        .get();
    expect(subtasks.map((row) => row.id), ['sub-b']);
    final links = await db.select(db.taskTags).get();
    expect(links.single.taskId, 'a');
    expect(links.single.tagId, 'tag-1');
    expect((await db.select(db.attachments).get()).single.taskId, 'a');
    // Dependencies now point at the survivor, with no self edge.
    final deps = await db.select(db.taskDeps).get();
    expect(
      deps.map((row) => '${row.taskId}>${row.dependsOn}').toSet(),
      {'a>c', 'd>a'},
    );
    // The survivor inherits the earliest deadline it lacked.
    expect((await repo.getTask('a')).deadline, 5000);
  });

  test('merging into itself is a no-op', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = TaskRepository(db);
    await repo.insertTask(task('a'));
    await repo.mergeTasks(survivorId: 'a', mergedIds: ['a']);
    expect((await repo.getTask('a')).deletedAt, isNull);
  });
}
