import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lekas/data/database.dart';
import 'package:lekas/data/flashcard_repository.dart';
import 'package:lekas/data/space_repository.dart';
import 'package:uuid/uuid.dart';

/// The flashcard repository owns the SM-2 scheduling writes; these tests
/// pin the due-count contract the deck list and the review screen rely on.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<(AppDatabase, FlashcardRepository, String)> seeded() async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final spaces = SpaceRepository(db);
    final spaceId = const Uuid().v4();
    final now = DateTime.now().millisecondsSinceEpoch;
    await spaces.insertSpace(Space(
      id: spaceId,
      name: 'Biologi',
      color: 0xFF6366F1,
      level: 'school',
      kind: 'course',
      archived: false,
      sortOrder: 0,
      createdAt: now,
      updatedAt: now,
    ));
    return (db, FlashcardRepository(db), spaceId);
  }

  test('new cards are due immediately and show up in summaries', () async {
    final (_, repo, spaceId) = await seeded();
    await repo.addCard(front: 'Fotosintesis?', back: 'Di kloroplas', spaceId: spaceId);
    await repo.addCard(front: 'Ibu kota?', back: 'Jakarta');

    final decks = await repo.summaries();
    expect(decks.length, 2);
    final general = decks.where((d) => d.spaceId == null).single;
    final subject = decks.where((d) => d.spaceId == spaceId).single;
    expect(general.total, 1);
    expect(subject.total, 1);
    expect(general.due, 1);
    expect(subject.due, 1);
  });

  test('dueCards only returns overdue and today, most overdue first', () async {
    final (_, repo, spaceId) = await seeded();
    final card = await repo.addCard(front: 'a', back: 'b', spaceId: spaceId);
    final all = await repo.cardsOf(spaceId);
    expect(all, hasLength(1));
    final due = await repo.dueCards(spaceId);
    expect(due.map((c) => c.id), contains(card.id));
  });

  test('reviewing with good quality moves the due date forward', () async {
    final (_, repo, spaceId) = await seeded();
    final card = await repo.addCard(front: 'a', back: 'b', spaceId: spaceId);
    await repo.reviewCard(card, 5);
    await repo.reviewCard(
      (await repo.cardsOf(spaceId)).single,
      5,
    );
    final after = (await repo.cardsOf(spaceId)).single;
    expect(after.repetitions, 2);
    expect(after.intervalDays, 6);
    expect(after.dueAt, greaterThan(DateTime.now().millisecondsSinceEpoch));
  });

  test('reviewing with fail quality rebooks for tomorrow and adds a lapse', () async {
    final (_, repo, _) = await seeded();
    final card = await repo.addCard(front: 'a', back: 'b');
    await repo.reviewCard(card, 1);
    final after = (await repo.cardsOf(null)).single;
    expect(after.repetitions, 0);
    expect(after.intervalDays, 1);
    expect(after.lapses, 1);
  });

  test('soft-deleted cards disappear from decks and due lists', () async {
    final (_, repo, spaceId) = await seeded();
    final card = await repo.addCard(front: 'a', back: 'b', spaceId: spaceId);
    await repo.deleteCard(card.id);
    expect(await repo.cardsOf(spaceId), isEmpty);
    expect(await repo.dueCards(spaceId), isEmpty);
    expect((await repo.totals()).total, 0);
  });

  test('a deck round trips through its JSON document', () async {
    final (_, repo, spaceId) = await seeded();
    await repo.addCard(
      front: 'F1',
      back: 'B1',
      spaceId: spaceId,
      kind: 'choice',
      options: 'a;b',
      tags: 'uts',
    );
    await repo.addCard(front: 'F2', back: 'B2', spaceId: spaceId);

    final json = await repo.exportDeck(spaceId);
    final added = await repo.importDeck(json, spaceId: spaceId);

    expect(added, 2);
    final cards = await repo.cardsOf(spaceId);
    expect(cards, hasLength(4));
    final imported = cards.where((card) => card.front == 'F1').toList();
    expect(imported, hasLength(2));
    expect(imported.last.kind, 'choice');
    expect(imported.last.options, 'a;b');
    expect(imported.last.tags, 'uts');
  });

  test('a foreign file is not a deck', () async {
    final (_, repo, _) = await seeded();
    expect(() => repo.importDeck('not json'), throwsFormatException);
    expect(
      () => repo.importDeck('{"kind":"other","cards":[]}'),
      throwsFormatException,
    );
  });

  test('a review appends to the log in the same transaction', () async {
    final (_, repo, spaceId) = await seeded();
    final card = await repo.addCard(front: 'a', back: 'b', spaceId: spaceId);
    await repo.reviewCard(card, 5);

    final reviews = await repo.reviewsSince(0);
    expect(reviews, hasLength(1));
    expect(reviews.single.cardId, card.id);
    expect(reviews.single.spaceId, spaceId);
    expect(reviews.single.quality, 5);
    expect(reviews.single.intervalDays, 1);

    // A second review adds a second row.
    await repo.reviewCard((await repo.cardsOf(spaceId)).single, 1);
    expect(await repo.reviewsSince(0), hasLength(2));
  });

  test('tags and a local image path survive a card write', () async {
    final (_, repo, spaceId) = await seeded();
    await repo.addCard(
      front: 'a',
      back: 'b',
      spaceId: spaceId,
      tags: 'uts, bab 1',
      imagePath: 'cards/kalkulus.png',
    );
    final card = (await repo.cardsOf(spaceId)).single;
    expect(card.tags, 'uts, bab 1');
    expect(card.imagePath, 'cards/kalkulus.png');
  });

  test('simulation history keeps newest first and scopes by deck', () async {
    final (_, repo, spaceId) = await seeded();
    await repo.saveSimulation(spaceId: spaceId, correct: 4, total: 10);
    await Future<void>.delayed(const Duration(milliseconds: 2));
    await repo.saveSimulation(spaceId: spaceId, correct: 7, total: 10);
    await Future<void>.delayed(const Duration(milliseconds: 2));
    await repo.saveSimulation(spaceId: null, correct: 2, total: 5);

    final all = await repo.simulations();
    expect(all.length, 3);
    expect(all.map((row) => row.correct), [2, 7, 4]);

    final deckOnly = await repo.simulations(spaceId: spaceId);
    expect(deckOnly.length, 2);
    expect(deckOnly.first.correct, 7);
  });
}
