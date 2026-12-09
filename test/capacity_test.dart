import 'package:flutter_test/flutter_test.dart';
import 'package:lekas/domain/capacity.dart';

void main() {
  test('only positive estimates count', () {
    expect(plannedMinutes([30, null, 0, -5, 15]), 45);
    expect(plannedMinutes(const []), 0);
  });

  test('remaining and over follow the capacity', () {
    final under = capacityState(capacity: 120, estimates: [30, 40]);
    expect(under.remaining, 50);
    expect(under.over, isFalse);
    expect(under.ratio, closeTo(70 / 120, 0.0001));

    final over = capacityState(capacity: 60, estimates: [45, 45]);
    expect(over.remaining, -30);
    expect(over.over, isTrue);
    expect(over.ratio, 1);
  });

  test('a zero capacity is treated as one, never a divide by zero', () {
    final state = capacityState(capacity: 0, estimates: [10]);
    expect(state.capacity, 1);
    expect(state.ratio, 1);
  });
}
