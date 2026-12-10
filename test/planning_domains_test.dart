import 'package:flutter_test/flutter_test.dart';
import 'package:lekas/domain/gpa.dart';
import 'package:lekas/domain/ics_rrule.dart';
import 'package:lekas/domain/schedule_conflicts.dart';
import 'package:lekas/domain/template_placeholders.dart';

SlotView slot(String id, int weekday, int start, int end) => (
      id: id,
      spaceId: 'space-a',
      weekday: weekday,
      startMin: start,
      endMin: end,
    );

void main() {
  group('schedule conflicts', () {
    test('overlapping slots on the same weekday are paired once', () {
      final conflicts = findScheduleConflicts([
        slot('a', DateTime.monday, 60, 120),
        slot('b', DateTime.monday, 90, 150),
        slot('c', DateTime.tuesday, 90, 150),
      ]);
      expect(conflicts, hasLength(1));
      expect(conflicts.single.a.id, 'a');
      expect(conflicts.single.b.id, 'b');
    });

    test('touching slots do not conflict', () {
      expect(
        findScheduleConflicts([
          slot('a', DateTime.monday, 60, 120),
          slot('b', DateTime.monday, 120, 180),
        ]),
        isEmpty,
      );
    });

    test('an alternative start avoids every occupied window', () {
      final conflict = findScheduleConflicts([
        slot('a', DateTime.monday, 60, 120),
        slot('b', DateTime.monday, 90, 150),
      ]).single;
      final free = suggestFreeStart(
        conflict,
        [slot('a', DateTime.monday, 60, 120), slot('b', DateTime.monday, 90, 150)],
        durationMin: 45,
      );
      expect(free, 0);
    });
  });

  group('template placeholders', () {
    test('known placeholders resolve from a moment and a space', () {
      final context = TemplateContext.from(
        title: 'Kalkulus',
        at: DateTime(2026, 11, 30, 14, 5),
        category: 'UTS',
      );
      expect(
        resolvePlaceholders('{title} {category} {date} {time}', context),
        'Kalkulus UTS 2026-11-30 14:05',
      );
      expect(hasPlaceholders('Review {title}'), isTrue);
      expect(hasPlaceholders('Review materials'), isFalse);
    });

    test('unknown placeholders are left visible', () {
      final context = TemplateContext(
        title: 'A',
        date: 'd',
        time: 't',
        category: 'c',
        weekday: 'w',
      );
      expect(resolvePlaceholders('{typo} {title}', context), '{typo} A');
    });
  });

  group('GPA', () {
    test('grades convert to the four point scale', () {
      expect(gradePoint(90), 4.0);
      expect(gradePoint(82), 3.5);
      expect(gradePoint(50), 0.0);
    });

    test('the average is weighted by SKS', () {
      final value = weightedGpa([
        (sks: 3, finalGrade: 90.0),
        (sks: 1, finalGrade: 70.0),
      ]);
      expect(value, closeTo((4.0 * 3 + 2.5) / 4, 0.0001));
    });

    test('ungraded courses are excluded, not counted as zero', () {
      final value = weightedGpa([
        (sks: 3, finalGrade: 90.0),
        (sks: 3, finalGrade: null),
      ]);
      expect(value, 4.0);
      expect(weightedGpa([(sks: 3, finalGrade: null)]), isNull);
    });

    test('progress reports the target gap', () {
      final progress = gpaProgress(current: 3.2, target: 3.5);
      expect(progress.percent, 91);
      expect(progress.reached, isFalse);
      expect(gpaProgress(current: 3.6, target: 3.5).reached, isTrue);
    });
  });

  group('weekly RRULE', () {
    test('BYDAY expands into matching weekdays', () {
      final rule = parseWeeklyRRule('FREQ=WEEKLY;BYDAY=MO,WE');
      expect(rule, isNotNull);
      final dates = expandWeeklyRRule(
        rule!,
        dtstart: DateTime(2026, 12, 1),
        start: DateTime(2026, 12, 1),
        end: DateTime(2026, 12, 14),
      );
      expect(dates, [
        DateTime(2026, 12, 2),
        DateTime(2026, 12, 7),
        DateTime(2026, 12, 9),
        DateTime(2026, 12, 14),
      ]);
    });

    test('COUNT and UNTIL bound the series', () {
      final countRule = parseWeeklyRRule('FREQ=WEEKLY;BYDAY=MO;COUNT=2')!;
      expect(
        expandWeeklyRRule(
          countRule,
          dtstart: DateTime(2026, 12, 1),
          start: DateTime(2026, 12, 1),
          end: DateTime(2026, 12, 31),
        ),
        [DateTime(2026, 12, 7), DateTime(2026, 12, 14)],
      );
      final untilRule =
          parseWeeklyRRule('FREQ=WEEKLY;BYDAY=MO;UNTIL=20261213')!;
      expect(
        expandWeeklyRRule(
          untilRule,
          dtstart: DateTime(2026, 12, 1),
          start: DateTime(2026, 12, 1),
          end: DateTime(2026, 12, 31),
        ),
        [DateTime(2026, 12, 7)],
      );
    });

    test('unsupported rules are rejected', () {
      expect(parseWeeklyRRule('FREQ=DAILY'), isNull);
      expect(parseWeeklyRRule('FREQ=WEEKLY;BYDAY=XX'), isNull);
      expect(parseWeeklyRRule(null), isNull);
    });
  });
}
