import 'package:flutter_test/flutter_test.dart';
import 'package:lekas/domain/exam_coverage.dart';
import 'package:lekas/domain/mastery.dart';

void main() {
  group('exam coverage', () {
    test('counts plan tasks and reviewed cards', () {
      final coverage = buildExamCoverage(
        tasks: [
          (id: 'a', status: 'done', sourceText: 'lekas:exam-plan'),
          (id: 'b', status: 'todo', sourceText: 'lekas:exam-plan'),
          (id: 'c', status: 'done', sourceText: null),
        ],
        cards: [
          (repetitions: 3, lapses: 0),
          (repetitions: 0, lapses: 0),
        ],
      );
      expect(coverage.topicsTotal, 2);
      expect(coverage.topicsDone, 1);
      expect(coverage.cardsTotal, 2);
      expect(coverage.cardsReviewed, 1);
      expect(coverage.percent, 50);
    });

    test('an empty exam reports zero, not a divide by zero', () {
      final coverage = buildExamCoverage(tasks: const [], cards: const []);
      expect(coverage.isEmpty, isTrue);
      expect(coverage.percent, 0);
    });
  });

  group('mastery report', () {
    MasteryCard card(int reps, int lapses, int interval) => (
          repetitions: reps,
          lapses: lapses,
          intervalDays: interval,
          easeFactor: 2.5,
        );

    test('cards fall into exactly one level', () {
      expect(masteryOf(card(4, 0, 10)), MasteryLevel.mastered);
      expect(masteryOf(card(2, 1, 3)), MasteryLevel.learning);
      expect(masteryOf(card(0, 0, 0)), MasteryLevel.review);
    });

    test('the report recommends the weakest group first', () {
      final report = buildMasteryReport([
        card(4, 0, 10),
        card(2, 1, 3),
        card(0, 0, 0),
        card(1, 4, 1),
      ]);
      expect(report.total, 4);
      expect(report.mastered, 1);
      expect(report.learning, 1);
      expect(report.review, 2);
      expect(report.recommendation, 'review');
    });

    test('a fully mastered deck recommends maintenance', () {
      final report = buildMasteryReport([card(5, 0, 30)]);
      expect(report.recommendation, 'maintain');
    });
  });
}
