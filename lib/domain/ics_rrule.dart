/// Weekly RRULE expansion for `.ics` import. Pure.
///
/// Only `FREQ=WEEKLY` with optional `BYDAY`, `INTERVAL`, `COUNT` and `UNTIL`
/// is understood. Anything else is reported as unsupported so the importer
/// can tell the user instead of silently dropping events.
library;

const Map<String, int> kIcsWeekdayIndex = {
  'MO': DateTime.monday,
  'TU': DateTime.tuesday,
  'WE': DateTime.wednesday,
  'TH': DateTime.thursday,
  'FR': DateTime.friday,
  'SA': DateTime.saturday,
  'SU': DateTime.sunday,
};

class WeeklyRRule {
  const WeeklyRRule({
    required this.weekdays,
    required this.interval,
    this.count,
    this.until,
  });

  final List<int> weekdays;
  final int interval;
  final int? count;
  final DateTime? until;

}

/// Parses a weekly rule. Returns null when the rule is not weekly or uses
/// an unsupported part.
WeeklyRRule? parseWeeklyRRule(String? rrule) {
  if (rrule == null || rrule.trim().isEmpty) return null;
  final parts = <String, String>{};
  for (final piece in rrule.split(';')) {
    final pair = piece.split('=');
    if (pair.length != 2) return null;
    parts[pair.first.trim().toUpperCase()] = pair.last.trim();
  }
  final freq = parts['FREQ']?.toUpperCase();
  if (freq != 'WEEKLY') return null;
  if (parts.keys.any((key) => !{
        'FREQ',
        'BYDAY',
        'INTERVAL',
        'COUNT',
        'UNTIL',
      }.contains(key))) {
    return null;
  }
  final byDay = parts['BYDAY'];
  final weekdays = <int>{};
  if (byDay != null && byDay.isNotEmpty) {
    for (final token in byDay.split(',')) {
      final day = kIcsWeekdayIndex[token.trim().toUpperCase()];
      if (day == null) return null;
      weekdays.add(day);
    }
  }
  // BYDAY is optional: without it the series repeats on DTSTART's weekday,
  // resolved by the caller that knows DTSTART.
  final interval = int.tryParse(parts['INTERVAL'] ?? '1') ?? 1;
  if (interval < 1) return null;
  final count = int.tryParse(parts['COUNT'] ?? '');
  DateTime? until;
  final rawUntil = parts['UNTIL'];
  if (rawUntil != null && rawUntil.isNotEmpty) {
    until = _parseIcsDate(rawUntil);
    if (until == null) return null;
  }
  return WeeklyRRule(
    weekdays: weekdays.toList()..sort(),
    interval: interval,
    count: count,
    until: until,
  );
}

DateTime? _parseIcsDate(String raw) {
  final digits = raw.replaceAll(RegExp(r'[^0-9T]'), '');
  if (digits.length < 8) return null;
  final year = int.tryParse(digits.substring(0, 4));
  final month = int.tryParse(digits.substring(4, 6));
  final day = int.tryParse(digits.substring(6, 8));
  if (year == null || month == null || day == null) return null;
  return DateTime(year, month, day);
}

/// Every occurrence inside [start] to [end], capped at [max].
///
/// The series is generated from [dtstart], as RFC 5545 requires: the week
/// phase of INTERVAL comes from DTSTART's own week, and COUNT counts from
/// there too, including occurrences before the requested window. Importing a
/// series mid-term therefore keeps the right Mondays and the right count.
List<DateTime> expandWeeklyRRule(
  WeeklyRRule rule, {
  required DateTime dtstart,
  required DateTime start,
  required DateTime end,
  int max = 500,
}) {
  final firstDay = DateTime(dtstart.year, dtstart.month, dtstart.day);
  final anchor = DateTime(
    firstDay.year,
    firstDay.month,
    firstDay.day - (firstDay.weekday - DateTime.monday),
  );
  // No BYDAY: the series repeats on DTSTART's own weekday.
  final weekdays = rule.weekdays.isEmpty
      ? <int>[firstDay.weekday]
      : rule.weekdays;
  // The window starts at a moment; the occurrences are days. Compare days,
  // or today's occurrence is dropped for the whole day.
  final firstVisible = DateTime(start.year, start.month, start.day);
  final dates = <DateTime>[];
  var produced = 0;
  for (var step = 0; step < 5200; step++) {
    // Calendar arithmetic, not Duration: a DST change is not 24 hours.
    final week =
        DateTime(anchor.year, anchor.month, anchor.day + 7 * rule.interval * step);
    if (week.isAfter(end)) break;
    for (final weekday in weekdays) {
      final moment =
          DateTime(week.year, week.month, week.day + (weekday - DateTime.monday));
      if (moment.isBefore(firstDay)) continue;
      if (moment.isAfter(end)) continue;
      if (rule.until != null && moment.isAfter(rule.until!)) continue;
      produced += 1;
      if (rule.count != null && produced > rule.count!) {
        return dates..sort();
      }
      if (dates.length >= max) return dates..sort();
      if (!moment.isBefore(firstVisible)) dates.add(moment);
    }
    if (rule.count != null && produced >= rule.count!) break;
  }
  return dates..sort();
}
