import 'package:flutter_test/flutter_test.dart';
import 'package:lekas/domain/retention.dart';

void main() {
  test('success is a hard or easy grade, a forgot is not', () {
    final report = buildRetention([1, 3, 5, 1]);
    expect(report.reviews, 4);
    expect(report.successes, 2);
    expect(report.forgotten, 2);
    expect(report.percent, 50);
  });

  test('an empty log reports zero, not a divide by zero', () {
    final report = buildRetention(const []);
    expect(report.isEmpty, isTrue);
    expect(report.percent, 0);
  });

  test('reviews bucket into local days, oldest first', () {
    final today = DateTime(2026, 12, 10);
    final yesterday = DateTime(2026, 12, 9, 20);
    final longAgo = DateTime(2026, 11, 1);
    final counts = reviewsByDay(
      [
        today.millisecondsSinceEpoch,
        yesterday.millisecondsSinceEpoch,
        yesterday.add(const Duration(hours: 1)).millisecondsSinceEpoch,
        longAgo.millisecondsSinceEpoch,
      ],
      endDay: today,
      days: 7,
    );
    expect(counts.length, 7);
    expect(counts.last, 1);
    expect(counts[counts.length - 2], 2);
    // Outside the window is ignored.
    expect(counts.fold<int>(0, (a, b) => a + b), 3);
  });
}
