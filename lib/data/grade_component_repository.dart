import 'package:drift/drift.dart';
import 'database.dart';

class GradeComponentRepository {
  final AppDatabase db;
  GradeComponentRepository(this.db);

  Stream<List<GradeComponent>> watchGradeComponents(String spaceId) {
    return (db.select(db.gradeComponents)
          ..where((t) => t.spaceId.equals(spaceId)))
        .watch();
  }

  Future<List<GradeComponent>> getGradeComponents(String spaceId) async {
    return (db.select(db.gradeComponents)
          ..where((t) => t.spaceId.equals(spaceId)))
        .get();
  }

  /// Every component in one read, for the report card.
  Future<List<GradeComponent>> getAllGradeComponents() =>
      db.select(db.gradeComponents).get();

  Future<void> insertGradeComponent(GradeComponent component) async {
    await db.into(db.gradeComponents).insert(component);
  }

  /// Replaces every weight of one course in one transaction. Saving the
  /// component screen used to insert on top of the existing rows, and the
  /// (space, key) primary key made the second save throw.
  Future<void> setGradeComponents(
    String spaceId,
    Map<String, double> weights,
  ) async {
    await db.transaction(() async {
      await (db.delete(db.gradeComponents)
            ..where((t) => t.spaceId.equals(spaceId)))
          .go();
      for (final entry in weights.entries) {
        await db.into(db.gradeComponents).insert(GradeComponent(
              spaceId: spaceId,
              key: entry.key,
              weightPercent: entry.value,
            ));
      }
    });
  }

  Future<void> updateGradeComponent(GradeComponent component) async {
    await db.update(db.gradeComponents).replace(component);
  }

  Future<void> deleteGradeComponent(String spaceId, String key) async {
    await (db.delete(db.gradeComponents)..where((t) => t.spaceId.equals(spaceId) & t.key.equals(key))).go();
  }
}
