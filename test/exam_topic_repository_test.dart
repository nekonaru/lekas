import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lekas/data/database.dart';
import 'package:lekas/data/exam_topic_repository.dart';
import 'package:lekas/domain/exam_coverage.dart';

/// Exam topics are the checklist behind the coverage meter. One read serves
/// the whole exam list, and a checked topic raises coverage.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late ExamTopicRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = ExamTopicRepository(db);
    addTearDown(db.close);
  });

  test('topics are grouped per exam and survive toggles', () async {
    await repo.addTopic('exam-1', 'Bab 1');
    await repo.addTopic('exam-1', 'Bab 2', sortOrder: 1);
    await repo.addTopic('exam-2', 'Rumus');

    final grouped = await repo.getAllTopics();
    expect(grouped['exam-1'], hasLength(2));
    expect(grouped['exam-2'], hasLength(1));
    expect(grouped['exam-1']!.first.title, 'Bab 1');

    await repo.toggleTopic(grouped['exam-1']!.first.id, true);
    final after = await repo.getAllTopics();
    expect(after['exam-1']!.first.done, isTrue);

    await repo.deleteTopic(grouped['exam-2']!.single.id);
    expect((await repo.getAllTopics()).containsKey('exam-2'), isFalse);
  });

  test('checked topics count in the coverage meter', () {
    final noTopics = buildExamCoverage(tasks: const [], cards: const []);
    final withTopics = buildExamCoverage(
      tasks: const [],
      cards: const [],
      topics: const [(done: true), (done: false)],
    );
    expect(noTopics.percent, 0);
    expect(withTopics.topicsTotal, 2);
    expect(withTopics.topicsDone, 1);
    expect(withTopics.percent, 50);
  });
}
