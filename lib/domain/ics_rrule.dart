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

  /// The earliest local date [start] can be moved to on a matching weekday.
  DateTime firstMatchOnOrAfter(DateTime start) {
    var day = DateTime(start.year, start.month, start.day);
    for (var step = 0; step < 7; step++) {
      if (weekdays.contains(day.weekday)) return day;
      day = day.add(const Duration(days: 1));
    }
    return day;
  }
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
  if (weekdays.isEmpty) return null;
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

/// Every occurrence on or after [start] and before [end], capped at [max].
/// A rule with COUNT stops after that many occurrences.
List<DateTime> expandWeeklyRRule(
  WeeklyRRule rule, {
  required DateTime start,
  required DateTime end,
  int max = 500,
}) {
  final dates = <DateTime>[];
  var week = rule.firstMatchOnOrAfter(start);
  while (!week.isAfter(end) && dates.length < max) {
    for (final day in rule.weekdays) {
      final offset = (day - week.weekday + 7) % 7;
      final moment = week.add(Duration(days: offset));
      if (moment.isBefore(start) || moment.isAfter(end)) continue;
      if (rule.until != null && moment.isAfter(rule.until!)) continue;
      if (rule.count != null && dates.length >= rule.count!) {
        return dates;
      }
      dates.add(moment);
    }
    week = week.add(Duration(days: 7 * rule.interval));
  }
  dates.sort();
  return dates;
}
