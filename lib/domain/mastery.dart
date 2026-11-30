/// Flashcard mastery levels and report. Pure.
library;

/// A card is mastered when it survived several reviews with few lapses,
/// learning when it has been seen but is not stable yet, and needs review
/// when it has never been recalled or has been forgotten repeatedly.
enum MasteryLevel { mastered, learning, review }

typedef MasteryCard = ({
  int repetitions,
  int lapses,
  int intervalDays,
  double easeFactor,
});

MasteryLevel masteryOf(MasteryCard card) {
  if (card.repetitions >= 3 && card.lapses <= 1 && card.intervalDays >= 6) {
    return MasteryLevel.mastered;
  }
  if (card.repetitions >= 1 && card.lapses <= 2) {
    return MasteryLevel.learning;
  }
  return MasteryLevel.review;
}

class MasteryReport {
  const MasteryReport({
    required this.mastered,
    required this.learning,
    required this.review,
  });

  final int mastered;
  final int learning;
  final int review;

  int get total => mastered + learning + review;

  /// The next session should focus on these cards first.
  String get recommendation {
    if (review > 0) return 'review';
    if (learning > 0) return 'learning';
    return 'maintain';
  }
}

MasteryReport buildMasteryReport(Iterable<MasteryCard> cards) {
  var mastered = 0;
  var learning = 0;
  var review = 0;
  for (final card in cards) {
    switch (masteryOf(card)) {
      case MasteryLevel.mastered:
        mastered++;
      case MasteryLevel.learning:
        learning++;
      case MasteryLevel.review:
        review++;
    }
  }
  return MasteryReport(mastered: mastered, learning: learning, review: review);
}
