/// Class schedule conflict detection. Pure.
///
/// Two class slots conflict when they happen on the same weekday and their
/// minute ranges overlap. The schedule screen uses this to warn before a
/// clash is saved, and the calendar shows the same set so a student can see
/// which periods need attention.
library;

/// The shape of a class slot that conflict detection needs.
typedef SlotView = ({
  String id,
  String spaceId,
  int weekday,
  int startMin,
  int endMin,
});

class ScheduleConflict {
  const ScheduleConflict(this.a, this.b);

  final SlotView a;
  final SlotView b;
}

bool overlaps(SlotView a, SlotView b) =>
    a.weekday == b.weekday &&
    a.startMin < b.endMin &&
    b.startMin < a.endMin;

/// Every overlapping pair, ordered by weekday then start minute. Each pair
/// appears once (a before b by id).
List<ScheduleConflict> findScheduleConflicts(Iterable<SlotView> slots) {
  final live = slots.where((slot) => slot.endMin > slot.startMin).toList();
  final result = <ScheduleConflict>[];
  for (var i = 0; i < live.length; i++) {
    for (var j = i + 1; j < live.length; j++) {
      if (overlaps(live[i], live[j])) {
        result.add(ScheduleConflict(live[i], live[j]));
      }
    }
  }
  result.sort((x, y) {
    final byDay = x.a.weekday.compareTo(y.a.weekday);
    if (byDay != 0) return byDay;
    return x.a.startMin.compareTo(y.a.startMin);
  });
  return result;
}

/// A free start minute on the same weekday where neither slot of [conflict]
/// would overlap any slot in [slots]. Returns null when no gap fits.
int? suggestFreeStart(
  ScheduleConflict conflict,
  Iterable<SlotView> slots, {
  required int durationMin,
}) {
  if (durationMin <= 0) return null;
  final day = conflict.a.weekday;
  final busy = slots
      .where((slot) => slot.weekday == day && slot.endMin > slot.startMin)
      .map((slot) => (start: slot.startMin, end: slot.endMin))
      .toList()
    ..sort((x, y) => x.start.compareTo(y.start));
  var cursor = 0;
  for (final window in busy) {
    if (window.start - cursor >= durationMin) return cursor;
    if (window.end > cursor) cursor = window.end;
  }
  if (1440 - cursor >= durationMin) return cursor;
  return null;
}
