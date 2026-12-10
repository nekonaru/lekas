import 'package:flutter_test/flutter_test.dart';
import 'package:lekas/domain/grades.dart';

void main() {
  test('plain average when no scored label carries a weight', () {
    final average = averageScore(
      const [
        ScoreLike(label: 'Harian 1', value: 80),
        ScoreLike(label: 'Harian 2', value: 90),
        ScoreLike(label: 'UTS', value: 60),
      ],
      const {},
    );
    expect(average, closeTo((80 + 90 + 60) / 3, 1e-9));
  });

  test('repeated labels average into one component first', () {
    final average = averageScore(
      const [
        ScoreLike(label: 'Harian 1', value: 80),
        ScoreLike(label: 'Harian 1', value: 100),
        ScoreLike(label: 'UTS', value: 60),
      ],
      const {},
    );
    // Components: Harian 1 = 90, UTS = 60.
    expect(average, closeTo(75, 1e-9));
  });

  test('weighted components renormalize over scored labels', () {
    final average = averageScore(
      const [
        ScoreLike(label: 'UTS', value: 50),
        ScoreLike(label: 'UAS', value: 90),
      ],
      const {'uts': 40, 'uas': 60},
    );
    // (50*40 + 90*60) / 100 = 74
    expect(average, closeTo(74, 1e-9));
  });

  test('labels without a weight are ignored when a weighted label exists', () {
    final average = averageScore(
      const [
        ScoreLike(label: 'UTS', value: 80),
        ScoreLike(label: 'Kuis', value: 20),
      ],
      const {'uts': 100},
    );
    expect(average, 80);
  });

  test('zero and negative weights are treated as absent weights', () {
    final average = averageScore(
      const [
        ScoreLike(label: 'UTS', value: 80),
        ScoreLike(label: 'UAS', value: 100),
      ],
      const {'uts': 0, 'uas': -5},
    );
    // No usable weights, so plain mean of the two means.
    expect(average, 90);
  });

  test('empty or whitespace labels are skipped', () {
    expect(
      averageScore(const [ScoreLike(label: '   ', value: 50)], const {}),
      isNull,
    );
    expect(averageScore(const [], const {}), isNull);
  });

  test('label matching is case and space insensitive', () {
    final average = averageScore(
      const [ScoreLike(label: '  UTS  ', value: 70)],
      const {'uts': 100},
    );
    expect(average, 70);
  });

  test('out-of-range values are clamped to 0-100', () {
    final average = averageScore(
      const [
        ScoreLike(label: 'UTS', value: 150),
        ScoreLike(label: 'UAS', value: -20),
      ],
      const {},
    );
    expect(average, 50);
  });

  test('meetsKkm compares inclusively', () {
    expect(meetsKkm(75.0, 75), isTrue);
    expect(meetsKkm(74.9, 75), isFalse);
  });

  group('score CSV import', () {
    test('reads the header its own export writes', () {
      const content = 'label,value,date,note\n'
          'UTS,80,2026-12-01,\n'
          'UAS,90,2026-12-05,bagus\n'
          'rusak,x,,\n'
          ',70,,\n';
      final rows = parseScoreCsv(content);
      expect(rows, hasLength(2));
      expect(rows.first.label, 'UTS');
      expect(rows.first.value, 80);
      expect(rows.first.takenAt, DateTime(2026, 12, 1));
      expect(rows.first.note, isNull);
      expect(rows[1].note, 'bagus');
    });

    test('a file without label and value columns yields nothing', () {
      expect(parseScoreCsv('a,b\n1,2'), isEmpty);
      expect(parseScoreCsv(''), isEmpty);
    });

    test('values are clamped like a typed score', () {
      final rows = parseScoreCsv('label,value\nX,500\nY,-3');
      expect(rows.map((row) => row.value), [100, 0]);
    });
  });

  group('needed grade projection', () {
    test('solves the score needed on the remaining weight', () {
      // UTS 50 with weight 40 is graded; UAS 60 is still open.
      final projection = projectFinalGrade(
        scores: const [ScoreLike(label: 'UTS', value: 50)],
        weightsByLabel: const {'uts': 40, 'uas': 60},
        target: 70,
      );
      // (50*40 + x*60) / 100 = 70  ->  x = (7000 - 2000) / 60
      expect(projection.needed, closeTo(5000 / 60, 1e-9));
      expect(projection.current, 50);
      expect(projection.remainingWeight, 60);
      expect(projection.impossible, isFalse);
    });

    test('flags a target that is out of reach or already secured', () {
      final impossible = projectFinalGrade(
        scores: const [ScoreLike(label: 'UTS', value: 10)],
        weightsByLabel: const {'uts': 50, 'uas': 50},
        target: 90,
      );
      // x = (9000 - 500) / 50 = 170
      expect(impossible.impossible, isTrue);

      final secured = projectFinalGrade(
        scores: const [ScoreLike(label: 'UTS', value: 95)],
        weightsByLabel: const {'uts': 50, 'uas': 50},
        target: 60,
      );
      // x = (6000 - 4750) / 50 = 25, still positive: not secured.
      expect(secured.reached, isFalse);

      final reached = projectFinalGrade(
        scores: const [ScoreLike(label: 'UTS', value: 100)],
        weightsByLabel: const {'uts': 90, 'uas': 10},
        target: 90,
      );
      // x = (9000 - 9000) / 10 = 0
      expect(reached.reached, isTrue);
    });

    test('nothing needed when every weighted component is graded', () {
      final projection = projectFinalGrade(
        scores: const [
          ScoreLike(label: 'UTS', value: 80),
          ScoreLike(label: 'UAS', value: 90),
        ],
        weightsByLabel: const {'uts': 40, 'uas': 60},
        target: 85,
      );
      expect(projection.needed, isNull);
      expect(projection.remainingWeight, 0);
    });

    test('no weights means no projection', () {
      final projection = projectFinalGrade(
        scores: const [ScoreLike(label: 'UTS', value: 80)],
        weightsByLabel: const {},
        target: 80,
      );
      expect(projection.needed, isNull);
    });
  });
}
