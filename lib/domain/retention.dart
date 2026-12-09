/// Flashcard retention from the review log, pure.
///
/// A review counts as a success when the SM-2 grade was 3 or 5 (hard or
/// easy); 1 means the card was forgotten.
library;

class RetentionReport {
  const RetentionReport({required this.reviews, required this.successes});

  final int reviews;
  final int successes;

  bool get isEmpty => reviews == 0;
  int get forgotten => reviews - successes;

  /// Whole percent, zero when there is nothing to divide.
  int get percent => reviews == 0 ? 0 : ((successes / reviews) * 100).round();
}

RetentionReport buildRetention(Iterable<int> qualities) {
  var reviews = 0;
  var successes = 0;
  for (final quality in qualities) {
    reviews += 1;
    if (quality >= 3) successes += 1;
  }
  return RetentionReport(reviews: reviews, successes: successes);
}

/// Reviews per local day, oldest first, for the retention sparkline.
List<int> reviewsByDay(
  Iterable<int> reviewedAtMs, {
  required DateTime endDay,
  int days = 14,
}) {
  final start = DateTime(endDay.year, endDay.month, endDay.day)
      .subtract(Duration(days: days - 1));
  final counts = List<int>.filled(days, 0);
  for (final ms in reviewedAtMs) {
    final moment = DateTime.fromMillisecondsSinceEpoch(ms);
    final day = DateTime(moment.year, moment.month, moment.day);
    final index = day.difference(start).inDays;
    if (index >= 0 && index < days) counts[index] += 1;
  }
  return counts;
}
