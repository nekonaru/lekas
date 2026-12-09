/// Start date rules, pure. A task with a future start date is hidden from
/// Today (it is not work you can do yet) but stays in the task list.
library;

/// True when the task may appear on Today: no start date, or it has passed.
bool hasStarted(int? startAt, DateTime now) =>
    startAt == null || startAt <= now.millisecondsSinceEpoch;

/// Tasks of [tasks] that are allowed on Today right now.
List<T> startedOnly<T>(Iterable<T> tasks, {required int? Function(T) startAt, required DateTime now}) =>
    [
      for (final task in tasks)
        if (hasStarted(startAt(task), now)) task,
    ];
