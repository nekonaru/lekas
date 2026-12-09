/// Daily workload capacity, pure.
///
/// Adds the estimates of the open tasks planned for a day and compares them
/// with the minutes the user budgeted. Missing estimates count as zero, so
/// a task without one never invents load.
library;

int plannedMinutes(Iterable<int?> estimates) {
  var total = 0;
  for (final minutes in estimates) {
    if (minutes != null && minutes > 0) total += minutes;
  }
  return total;
}

class CapacityState {
  const CapacityState({required this.capacity, required this.planned});

  final int capacity;
  final int planned;

  int get remaining => capacity - planned;
  bool get over => planned > capacity;

  /// 0..1 for the progress bar, saturated at 1.
  double get ratio {
    if (capacity <= 0) return 0;
    return (planned / capacity).clamp(0.0, 1.0);
  }
}

CapacityState capacityState({
  required int capacity,
  required Iterable<int?> estimates,
}) =>
    CapacityState(
      capacity: capacity <= 0 ? 1 : capacity,
      planned: plannedMinutes(estimates),
    );
