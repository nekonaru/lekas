import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lekas/data/database.dart';
import 'package:lekas/data/task_repository.dart';

/// Full text search over tasks. Whether the SQLite build has FTS5 or the
/// repository falls back to LIKE, the same queries must find the same tasks.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late TaskRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = TaskRepository(db);
    addTearDown(db.close);
  });

  Task task(String id, String title, {String? notes}) => Task(
        id: id,
        title: title,
        notes: notes,
        priority: 1,
        status: 'todo',
        isGroup: false,
        pinned: false,
        inbox: false,
        createdAt: 1,
        updatedAt: 1,
      );

  test('a title word finds the task', () async {
    await repo.insertTask(task('a', 'Laporan basis data'));
    await repo.insertTask(task('b', 'Kuis kalkulus'));

    final hits = await repo.searchTasks('basis');
    expect(hits.map((row) => row.id), ['a']);
  });

  test('notes are searched too', () async {
    await repo.insertTask(task('a', 'Tugas', notes: 'baca bab fotosintesis'));
    final hits = await repo.searchTasks('fotosintesis');
    expect(hits.map((row) => row.id), ['a']);
  });

  test('a trashed task never comes back from search', () async {
    await repo.insertTask(task('a', 'Laporan basis data'));
    await repo.softDeleteTask('a');
    expect(await repo.searchTasks('basis'), isEmpty);
  });

  test('an empty query matches nothing', () async {
    await repo.insertTask(task('a', 'Laporan'));
    expect(await repo.searchTasks('   '), isEmpty);
  });

  test('a quote in the query does not break the search', () async {
    await repo.insertTask(task('a', 'Bab "satu" laporan'));
    expect(await repo.searchTasks('"satu"'), isNotEmpty);
  });

  test('the index follows updates and inserts', () async {
    await repo.insertTask(task('a', 'Laporan lama'));
    final row = await repo.getTask('a');
    await repo.updateTask(row.copyWith(title: 'Laporan baru'));
    expect((await repo.searchTasks('baru')).map((r) => r.id), ['a']);
  });
}
