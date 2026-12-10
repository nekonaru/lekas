import 'package:flutter_test/flutter_test.dart';
import 'package:lekas/domain/card_types.dart';
import 'package:lekas/domain/exam_coverage.dart';

void main() {
  group('study plan dates', () {
    final now = DateTime(2026, 12, 1, 9);

    test('are evenly spread and always before the exam day', () {
      final dates = studyPlanDates(
        now: now,
        deadline: DateTime(2026, 12, 8, 9),
        sessions: 3,
      );
      expect(dates, isNotEmpty);
      for (final date in dates) {
        expect(date.isAfter(DateTime(2026, 12, 1)), isTrue);
        expect(date.isBefore(DateTime(2026, 12, 8)), isTrue);
      }
      // Sorted and unique.
      expect(dates.toSet().length, dates.length);
      for (var i = 1; i < dates.length; i++) {
        expect(dates[i].isAfter(dates[i - 1]), isTrue);
      }
    });

    test('a short runway yields fewer sessions, never duplicates', () {
      final dates = studyPlanDates(
        now: now,
        deadline: DateTime(2026, 12, 2, 9),
        sessions: 3,
      );
      expect(dates, hasLength(1));
      // The day before the exam, never the exam day itself.
      expect(dates.single, DateTime(2026, 12, 1));
    });

    test('no plan for a past or same day exam', () {
      expect(
        studyPlanDates(now: now, deadline: DateTime(2026, 11, 30)),
        isEmpty,
      );
      expect(
        studyPlanDates(now: now, deadline: DateTime(2026, 12, 1, 23)),
        isEmpty,
      );
    });
  });

  group('auto cloze', () {
    test('hides the chosen word and keeps it as the answer', () {
      final built = buildCloze(
        'Fotosintesis terjadi di kloroplas',
        'kloroplas',
      );
      expect(built, isNotNull);
      expect(built!.front, 'Fotosintesis terjadi di ____');
      expect(built.back, 'kloroplas');
    });

    test('matches case-insensitively and refuses a missing word', () {
      final built = buildCloze('Mitochondria makes ATP', 'mitochondria');
      expect(built!.front, '____ makes ATP');
      expect(built.back, 'Mitochondria');
      expect(buildCloze('abc', 'xyz'), isNull);
      expect(buildCloze('abc', '  '), isNull);
    });
  });
}
