/// Flashcard tag parsing and deck filters. Pure.
library;

import 'mastery.dart';

/// Comma separated tags, trimmed and lowercased so `UTS` and `uts` match.
List<String> parseCardTags(String? raw) {
  if (raw == null || raw.trim().isEmpty) return const <String>[];
  return [
    for (final piece in raw.split(','))
      if (piece.trim().isNotEmpty) piece.trim().toLowerCase(),
  ];
}

String formatCardTags(Iterable<String> tags) => tags.join(', ');

enum CardFilter { all, forgotten, notMastered, ready, due }

typedef FilterCard = ({
  int repetitions,
  int lapses,
  int intervalDays,
  double easeFactor,
  int dueAt,
  String? tags,
});

bool matchesCardFilter(
  FilterCard card,
  CardFilter filter, {
  required int nowMs,
}) {
  switch (filter) {
    case CardFilter.all:
      return true;
    case CardFilter.due:
      return card.dueAt <= nowMs;
    case CardFilter.forgotten:
      return card.lapses > 0;
    case CardFilter.notMastered:
      return masteryOf((
            repetitions: card.repetitions,
            lapses: card.lapses,
            intervalDays: card.intervalDays,
            easeFactor: card.easeFactor,
          )) != MasteryLevel.mastered;
    case CardFilter.ready:
      return masteryOf((
            repetitions: card.repetitions,
            lapses: card.lapses,
            intervalDays: card.intervalDays,
            easeFactor: card.easeFactor,
          )) == MasteryLevel.mastered;
  }
}

bool hasCardTag(FilterCard card, String tag) =>
    parseCardTags(card.tags).contains(tag.toLowerCase().trim());
