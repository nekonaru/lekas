import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lekas/data/database.dart';
import 'package:lekas/data/journal_repository.dart';

/// The journal keeps one entry per local day: saving again edits it.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late JournalRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = JournalRepository(db);
    addTearDown(db.close);
  });

  test('one entry per day, edited in place', () async {
    await repo.save(date: '2026-12-10', mood: 4, note: '  belajar fts  ');
    final first = await repo.entryOf('2026-12-10');
    expect(first!.mood, 4);
    expect(first.note, 'belajar fts');

    await repo.save(date: '2026-12-10', mood: 2, note: '   ');
    final rows = await repo.watchRecent().first;
    expect(rows, hasLength(1));
    expect(rows.single.mood, 2);
    expect(rows.single.note, isNull);
  });

  test('days are separate and newest first', () async {
    await repo.save(date: '2026-12-09', mood: 3);
    await repo.save(date: '2026-12-10', mood: 5);
    final rows = await repo.watchRecent().first;
    expect(rows.map((row) => row.date), ['2026-12-10', '2026-12-09']);
  });

  test('delete removes the day', () async {
    await repo.save(date: '2026-12-10', mood: 1);
    final entry = await repo.entryOf('2026-12-10');
    await repo.delete(entry!.id);
    expect(await repo.entryOf('2026-12-10'), isNull);
  });
}
