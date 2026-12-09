import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'database.dart';

/// The per exam topic checklist (schema 16): what has to be studied before
/// the exam, independent of the study tasks generated from it.
class ExamTopicRepository {
  ExamTopicRepository(this.db);

  final AppDatabase db;

  Stream<List<ExamTopic>> watchTopics(String examId) {
    return (db.select(db.examTopics)
          ..where((t) => t.examId.equals(examId) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .watch();
  }

  /// Every live topic in one read, grouped by exam, so a list of exams does
  /// not run one query per card.
  Future<Map<String, List<ExamTopic>>> getAllTopics() async {
    final rows = await (db.select(db.examTopics)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .get();
    final grouped = <String, List<ExamTopic>>{};
    for (final row in rows) {
      (grouped[row.examId] ??= <ExamTopic>[]).add(row);
    }
    return grouped;
  }

  Future<ExamTopic> addTopic(
    String examId,
    String title, {
    int sortOrder = 0,
  }) async {
    final topic = ExamTopic(
      id: const Uuid().v4(),
      examId: examId,
      title: title.trim(),
      done: false,
      sortOrder: sortOrder,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
      deletedAt: null,
    );
    await db.into(db.examTopics).insert(topic);
    return topic;
  }

  Future<void> toggleTopic(String id, bool done) async {
    await (db.update(db.examTopics)..where((t) => t.id.equals(id))).write(
      ExamTopicsCompanion(
        done: Value(done),
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ),
    );
  }

  Future<void> deleteTopic(String id) async {
    await (db.update(db.examTopics)..where((t) => t.id.equals(id))).write(
      ExamTopicsCompanion(
        deletedAt: Value(DateTime.now().millisecondsSinceEpoch),
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ),
    );
  }
}
