import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'database.dart';

/// One journal entry per local day (schema 17): a mood, a note, or both.
/// Saving again on the same day edits the existing row instead of stacking.
class JournalRepository {
  JournalRepository(this.db);

  final AppDatabase db;

  Stream<List<JournalEntry>> watchRecent({int limit = 30}) {
    return (db.select(db.journalEntries)
          ..orderBy([(t) => OrderingTerm.desc(t.date)])
          ..limit(limit))
        .watch();
  }

  Future<JournalEntry?> entryOf(String date) {
    return (db.select(db.journalEntries)..where((t) => t.date.equals(date)))
        .getSingleOrNull();
  }

  /// Writes the day's entry, replacing the mood and note when one exists.
  Future<void> save({
    required String date,
    int? mood,
    String? note,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final trimmed = note?.trim();
    final cleanNote =
        trimmed == null || trimmed.isEmpty ? null : trimmed;
    // The read and the write are one transaction: two saves for the same day
    // (a double tap, the wind-down path) would otherwise both insert.
    await db.transaction(() async {
      final existing = await entryOf(date);
      if (existing == null) {
        await db.into(db.journalEntries).insert(
              JournalEntriesCompanion.insert(
                id: const Uuid().v4(),
                date: date,
                mood: Value(mood),
                note: Value(cleanNote),
                createdAt: now,
                updatedAt: now,
              ),
            );
      } else {
        await (db.update(db.journalEntries)
              ..where((t) => t.id.equals(existing.id)))
            .write(JournalEntriesCompanion(
          mood: Value(mood),
          note: Value(cleanNote),
          updatedAt: Value(now),
        ));
      }
    });
  }

  Future<void> delete(String id) async {
    await (db.delete(db.journalEntries)..where((t) => t.id.equals(id))).go();
  }
}
