import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lekas/data/database.dart';
import 'package:lekas/data/task_repository.dart';

/// The SQL aggregates the UI now depends on: open counts per space and the
/// inbox, the per-day query of the calendar day screen, and the id filter.
/// Each used to be a whole-table read filtered in Dart.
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

  Task task(
    String id, {
    String? spaceId,
    String status = 'todo',
    bool inbox = false,
    int? deadline,
  }) =>
      Task(
        id: id,
        spaceId: spaceId,
        title: id,
        priority: 1,
        status: status,
        isGroup: false,
        pinned: false,
        inbox: inbox,
        deadline: deadline,
        createdAt: 1,
        updatedAt: 1,
      );

  test('open counts group by space and count the inbox', () async {
    await db.into(db.tasks).insert(task('a', spaceId: 's1'));
    await db.into(db.tasks).insert(task('b', spaceId: 's1', status: 'done'));
    await db.into(db.tasks).insert(task('c', spaceId: 's2'));
    await db.into(db.tasks).insert(task('d', inbox: true));
    await db.into(db.tasks).insert(task('e'));

    final counts = await repo.watchOpenCounts().first;
    expect(counts.bySpace, {'s1': 1, 's2': 1});
    expect(counts.inbox, 1);
  });

  test('the trash count ignores live rows', () async {
    await db.into(db.tasks).insert(task('a'));
    await db.into(db.tasks).insert(task('b', status: 'done'));
    expect(await repo.watchTrashCount().first, 0);

    await repo.softDeleteTask('a');
    expect(await repo.watchTrashCount().first, 1);
  });

  test('a day query returns only that day, sorted by deadline', () async {
    final day = DateTime(2026, 12, 8);
    final start = DateTime(day.year, day.month, day.day);
    final noon = start.add(const Duration(hours: 12)).millisecondsSinceEpoch;
    final evening = start.add(const Duration(hours: 20)).millisecondsSinceEpoch;
    final nextDay = start.add(const Duration(days: 1)).millisecondsSinceEpoch;
    await db.into(db.tasks).insert(task('late', deadline: evening));
    await db.into(db.tasks).insert(task('early', deadline: noon));
    await db.into(db.tasks).insert(task('tomorrow', deadline: nextDay));
    await db.into(db.tasks).insert(task('none'));

    final rows = await repo
        .watchTasksBetween(start, start.add(const Duration(days: 1)))
        .first;
    expect(rows.map((row) => row.id), ['early', 'late']);
  });

  test('an id query returns only the named rows', () async {
    await db.into(db.tasks).insert(task('a'));
    await db.into(db.tasks).insert(task('b'));
    await db.into(db.tasks).insert(task('c'));

    final rows = await repo.watchTasksByIds(['a', 'c', 'missing']).first;
    expect(rows.map((row) => row.id).toSet(), {'a', 'c'});
  });
}
