import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../domain/card_types.dart' show kCardKinds;
import '../domain/sm2.dart';
import 'database.dart';

/// One row per deck for the deck list screen.
class DeckSummary {
  /// Null means the general deck (cards that belong to no subject).
  final String? spaceId;
  final int total;
  final int due;

  const DeckSummary({required this.spaceId, required this.total, required this.due});
}

/// Flashcards with their own SM-2 counters on the row (design: v1.16 study
/// tools). Reviews rewrite the row, so no separate log table exists.
class FlashcardRepository {
  FlashcardRepository(this.db);

  final AppDatabase db;

  /// One shared stream per query; the drawer resubscribes on every tab
  /// switch, which otherwise reopens the full table watch each time.
  /// Cached so switching tabs does not reopen the table watch for a badge.
  Stream<int>? _dueCountStream;

  Future<FlashCard> addCard({
    required String front,
    required String back,
    String? spaceId,
    String kind = 'qa',
    String? options,
    String? tags,
    String? imagePath,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final card = FlashCard(
      id: const Uuid().v4(),
      spaceId: spaceId,
      front: front,
      back: back,
      dueAt: now,
      intervalDays: 0,
      easeFactor: 2.5,
      repetitions: 0,
      lapses: 0,
      kind: kind,
      options: options,
      tags: tags,
      imagePath: imagePath,
      sortOrder: 0,
      createdAt: now,
      updatedAt: now,
      deletedAt: null,
    );
    await db.into(db.flashCards).insert(card);
    return card;
  }

  Future<void> updateCard(FlashCard card) async {
    await db.update(db.flashCards).replace(
          card.copyWith(updatedAt: DateTime.now().millisecondsSinceEpoch),
        );
  }

  Future<void> deleteCard(String id) async {
    final existing = await (db.select(db.flashCards)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    await (db.update(db.flashCards)..where((t) => t.id.equals(id))).write(
      FlashCardsCompanion(
        deletedAt: Value(DateTime.now().millisecondsSinceEpoch),
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ),
    );
    // A soft-deleted card cannot be restored, so its copied image is no
    // longer reachable; reclaim the space. A missing file is harmless.
    final imagePath = existing?.imagePath;
    if (imagePath != null) {
      try {
        await _deleteCardImage(imagePath);
      } catch (error) {
        // The card is already gone; a leftover file only wastes space.
        debugPrint('card image cleanup failed: $error');
      }
    }
  }

  /// Restores a soft-deleted card. The undo banner on the delete action
  /// restores it; a removed image file is not recoverable, which matches
  /// what the user can see.
  Future<void> restoreCard(String id) async {
    await (db.update(db.flashCards)..where((t) => t.id.equals(id))).write(
      FlashCardsCompanion(
        deletedAt: const Value(null),
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ),
    );
  }

  Future<void> _deleteCardImage(String relative) async {
    final base =
        '${(await getApplicationDocumentsDirectory()).path}/lekas_card_images';
    final name = relative.split('/').last;
    if (name.isEmpty) return;
    final file = File('$base/$name');
    if (await file.exists()) await file.delete();
  }

  /// All live cards of one deck, oldest first.
  Future<List<FlashCard>> cardsOf(String? spaceId) {
    return (db.select(db.flashCards)
          ..where((t) => t.deletedAt.isNull())
          ..where((t) => spaceId == null ? t.spaceId.isNull() : t.spaceId.equals(spaceId))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .get();
  }

  /// Cards due today in one deck, most overdue first.
  Future<List<FlashCard>> dueCards(String? spaceId) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return (db.select(db.flashCards)
          ..where((t) => t.deletedAt.isNull())
          ..where((t) => t.dueAt.isSmallerOrEqualValue(now))
          ..where((t) => spaceId == null ? t.spaceId.isNull() : t.spaceId.equals(spaceId))
          ..orderBy([(t) => OrderingTerm.asc(t.dueAt)]))
        .get();
  }

  /// Deck summaries for the deck list: one row for the general deck first
  /// when it holds cards, then one row per subject that has cards.
  Future<List<DeckSummary>> summaries() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    // Counted in SQL: loading every card just to produce four ints per deck
    // shipped all card text across the isolate on each deck list rebuild.
    final count = db.flashCards.id.count();
    final due = db.flashCards.dueAt
        .count(filter: db.flashCards.dueAt.isSmallerOrEqualValue(now));
    final rows = await (db.selectOnly(db.flashCards)
          ..addColumns([db.flashCards.spaceId, count, due])
          ..where(db.flashCards.deletedAt.isNull())
          ..groupBy([db.flashCards.spaceId]))
        .get();
    final result = [
      for (final row in rows)
        DeckSummary(
          spaceId: row.read(db.flashCards.spaceId),
          total: row.read(count) ?? 0,
          due: row.read(due) ?? 0,
        ),
    ]..sort((a, b) {
        if (a.spaceId == null) return -1;
        if (b.spaceId == null) return 1;
        return a.spaceId!.compareTo(b.spaceId!);
      });
    return result;
  }

  /// Live count of due cards for the drawer badge; the cutoff is read at
  /// every emission so a long-lived drawer never goes stale. Only the due
  /// column crosses the isolate: watching whole rows shipped every card's
  /// front, back and options text just to count them.
  Stream<int> watchDueCount() {
    final cached = _dueCountStream;
    if (cached != null) return cached;
    final dueAt = db.flashCards.dueAt;
    final query = db.selectOnly(db.flashCards)
      ..addColumns([dueAt])
      ..where(db.flashCards.deletedAt.isNull());
    return _dueCountStream = query.watch().map((rows) {
      final now = DateTime.now().millisecondsSinceEpoch;
      return rows.where((row) => (row.read(dueAt) ?? 0) <= now).length;
    });
  }

  /// Every live card across all decks, for reports that need the whole set.
  Future<List<FlashCard>> allCards() {
    return (db.select(db.flashCards)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .get();
  }

  /// Cards due right now across every deck.
  Future<List<FlashCard>> dueCardsAny() {
    final now = DateTime.now().millisecondsSinceEpoch;
    return (db.select(db.flashCards)
          ..where((t) => t.deletedAt.isNull())
          ..where((t) => t.dueAt.isSmallerOrEqualValue(now))
          ..orderBy([(t) => OrderingTerm.asc(t.dueAt)]))
        .get();
  }

  /// Applies one SM-2 review, persists the new counters and appends the
  /// review to the log in the same transaction.
  Future<void> reviewCard(FlashCard card, int quality) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.transaction(() async {
      // The caller's row may be stale (two reviews of the same card from one
      // loaded list). The counters are read fresh inside the transaction so
      // the card and its log never disagree.
      final fresh = await (db.select(db.flashCards)
            ..where((t) => t.id.equals(card.id)))
          .getSingleOrNull();
      if (fresh == null) return;
      final next = scheduleReview(
        repetitions: fresh.repetitions,
        intervalDays: fresh.intervalDays,
        easeFactor: fresh.easeFactor,
        quality: quality,
      );
      await (db.update(db.flashCards)..where((t) => t.id.equals(card.id)))
          .write(FlashCardsCompanion(
        repetitions: Value(next.repetitions),
        intervalDays: Value(next.intervalDays),
        easeFactor: Value(next.easeFactor),
        dueAt: Value(next.dueAt),
        lapses: Value(quality < 3 ? fresh.lapses + 1 : fresh.lapses),
        updatedAt: Value(now),
      ));
      await db.into(db.cardReviews).insert(CardReview(
            id: const Uuid().v4(),
            cardId: card.id,
            spaceId: fresh.spaceId,
            quality: quality,
            intervalDays: next.intervalDays,
            easeFactor: next.easeFactor,
            reviewedAt: now,
          ));
    });
  }

  /// Reviews since [sinceMs], oldest first, for retention reports.
  Future<List<CardReview>> reviewsSince(int sinceMs) {
    return (db.select(db.cardReviews)
          ..where((t) => t.reviewedAt.isBiggerOrEqualValue(sinceMs))
          ..orderBy([(t) => OrderingTerm.asc(t.reviewedAt)]))
        .get();
  }

  /// Total cards per state for the stats screen, counted in SQL.
  Future<({int total, int due})> totals() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final count = db.flashCards.id.count();
    final due = db.flashCards.dueAt
        .count(filter: db.flashCards.dueAt.isSmallerOrEqualValue(now));
    final row = await (db.selectOnly(db.flashCards)
          ..addColumns([count, due])
          ..where(db.flashCards.deletedAt.isNull()))
        .getSingle();
    return (total: row.read(count) ?? 0, due: row.read(due) ?? 0);
  }

  /// The deck as a portable JSON document: card content, kind, options and
  /// tags. Images stay behind because they are local files.
  Future<String> exportDeck(String? spaceId) async {
    final cards = await cardsOf(spaceId);
    return jsonEncode({
      'kind': 'lekas-deck',
      'version': 1,
      'cards': [
        for (final card in cards)
          {
            'front': card.front,
            'back': card.back,
            'kind': card.kind,
            'options': card.options,
            'tags': card.tags,
          },
      ],
    });
  }

  /// Imports cards from [exportDeck]'s document into a deck. Returns how
  /// many were added; throws [FormatException] when the file is not a deck.
  Future<int> importDeck(String content, {String? spaceId}) async {
    final Object? decoded;
    try {
      decoded = jsonDecode(content);
    } on FormatException {
      throw const FormatException('Not a Lekas deck');
    }
    if (decoded is! Map ||
        decoded['kind'] != 'lekas-deck' ||
        decoded['cards'] is! List) {
      throw const FormatException('Not a Lekas deck');
    }
    var added = 0;
    for (final row in (decoded['cards'] as List).take(1000)) {
      if (row is! Map) continue;
      final front = (row['front'] as String?)?.trim() ?? '';
      final back = (row['back'] as String?)?.trim() ?? '';
      if (front.isEmpty || back.isEmpty) continue;
      final rawKind = (row['kind'] as String?) ?? 'qa';
      await addCard(
        front: front,
        back: back,
        spaceId: spaceId,
        kind: kCardKinds.contains(rawKind) ? rawKind : 'qa',
        options: row['options'] as String?,
        tags: row['tags'] as String?,
      );
      added += 1;
    }
    return added;
  }

  /// Saves one finished simulation so scores can be compared over time.
  Future<SimulationResult> saveSimulation({
    required String? spaceId,
    required int correct,
    required int total,
  }) async {
    final result = SimulationResult(
      id: const Uuid().v4(),
      spaceId: spaceId,
      correct: correct,
      total: total,
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );
    await db.into(db.simulationResults).insert(result);
    return result;
  }

  /// Most recent simulations first, optionally limited to one deck.
  Future<List<SimulationResult>> simulations({String? spaceId, int limit = 20}) {
    final query = db.select(db.simulationResults)
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
      ..limit(limit);
    if (spaceId != null) {
      query.where((t) => t.spaceId.equals(spaceId));
    }
    return query.get();
  }
}
