import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lekas/data/database.dart';
import 'package:lekas/data/integrity_service.dart';

/// The integrity pass is read only: a healthy database reports healthy, and
/// an orphan row is counted instead of hidden.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
  });

  test('a fresh database is healthy', () async {
    final report = await IntegrityService(db).check();
    expect(report.pragma, 'ok');
    expect(report.orphanTotal, 0);
    expect(report.isHealthy, isTrue);
  });

  test('a child row without its parent is reported', () async {
    // Foreign keys are not enforced by the native executor, which is
    // exactly how an orphan can appear after a bad import.
    await db.into(db.subtasks).insert(Subtask(
          id: 'orphan',
          taskId: 'missing-task',
          title: 'Yatim',
          done: false,
          sortOrder: 0,
          updatedAt: 1,
        ));
    final report = await IntegrityService(db).check();
    expect(report.orphans['subtasks.task'], 1);
    expect(report.orphanTotal, 1);
    expect(report.isHealthy, isFalse);
  });
}
