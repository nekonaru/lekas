import 'package:flutter_test/flutter_test.dart';
import 'package:lekas/domain/start_date.dart';

void main() {
  final now = DateTime(2026, 12, 10, 9);

  test('a task without a start date is available', () {
    expect(hasStarted(null, now), isTrue);
  });

  test('a future start hides the task, a past one does not', () {
    expect(
      hasStarted(now.add(const Duration(hours: 1)).millisecondsSinceEpoch, now),
      isFalse,
    );
    expect(
      hasStarted(now.subtract(const Duration(hours: 1)).millisecondsSinceEpoch,
          now),
      isTrue,
    );
  });

  test('startedOnly keeps the started subset', () {
    final rows = [
      (id: 'a', startAt: null),
      (id: 'b', startAt: now.add(const Duration(days: 1)).millisecondsSinceEpoch),
      (id: 'c', startAt: now.millisecondsSinceEpoch),
    ];
    final kept = startedOnly(rows, startAt: (row) => row.startAt, now: now);
    expect(kept.map((row) => row.id), ['a', 'c']);
  });
}
