import 'package:flutter_test/flutter_test.dart';
import 'package:lekas/domain/ics.dart';
import 'package:lekas/domain/ics_rrule.dart';

/// Weekly RRULE expansion for the .ics importer: supported rules become
/// individual dated events inside the horizon, unsupported ones stay a
/// single event so nothing is silently dropped.
void main() {
  test('a weekly RRULE on an ICS event expands into dated events', () {
    final rule = parseWeeklyRRule('FREQ=WEEKLY;BYDAY=MO,WE;COUNT=3')!;
    final dates = expandWeeklyRRule(
      rule,
      dtstart: DateTime(2026, 12, 1),
      start: DateTime(2026, 12, 1),
      end: DateTime(2026, 12, 31),
    );
    expect(dates.length, 3);
    expect(
      dates.every((d) => d.weekday == DateTime.monday ||
          d.weekday == DateTime.wednesday),
      isTrue,
    );
  });

  test('a two week interval skips alternate weeks', () {
    final rule = parseWeeklyRRule('FREQ=WEEKLY;BYDAY=MO;INTERVAL=2')!;
    final dates = expandWeeklyRRule(
      rule,
      // A Tuesday start: the two week phase comes from its own week.
      dtstart: DateTime(2026, 12, 1),
      start: DateTime(2026, 12, 1),
      end: DateTime(2026, 12, 31),
    );
    expect(dates, [DateTime(2026, 12, 14), DateTime(2026, 12, 28)]);
  });

  test('a supported rule survives an ICS round trip', () {
    final source = IcsEvent(
      uid: 'weekly-1',
      start: DateTime(2026, 12, 7, 8),
      summary: 'Kuliah',
      rrule: 'FREQ=WEEKLY;BYDAY=MO',
    );
    final parsed = parseIcs(buildIcsCalendar([source]));
    expect(parseWeeklyRRule(parsed.single.rrule), isNotNull);
    expect(parseWeeklyRRule(parsed.single.rrule)!.weekdays, [
      DateTime.monday,
    ]);
  });
}
