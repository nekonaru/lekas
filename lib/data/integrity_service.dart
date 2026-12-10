import 'database.dart';

/// The result of a local integrity pass: SQLite's own verdict plus the
/// orphan counts of the relations the schema cannot enforce.
class IntegrityReport {
  const IntegrityReport({required this.pragma, required this.orphans});

  /// `ok`, or the first problem SQLite reported.
  final String pragma;

  /// Rows whose parent is missing, keyed by relation.
  final Map<String, int> orphans;

  int get orphanTotal =>
      orphans.values.fold(0, (sum, count) => sum + count);

  bool get isHealthy => pragma == 'ok' && orphanTotal == 0;
}

/// Checks that the database is sound and that no child row points at a
/// parent that no longer exists. Read only; nothing is repaired here.
class IntegrityService {
  IntegrityService(this.db);

  final AppDatabase db;

  Future<IntegrityReport> check() async {
    var pragma = 'ok';
    try {
      final rows = await db.customSelect('PRAGMA integrity_check').get();
      final values = [
        for (final row in rows) row.data.values.first?.toString() ?? '',
      ];
      if (values.isNotEmpty && values.first != 'ok') {
        pragma = values.join('; ');
      }
    } catch (error) {
      pragma = '$error';
    }

    Future<int> count(String sql) async {
      try {
        final row = await db.customSelect(sql).getSingle();
        final value = row.data.values.first;
        return value is int ? value : int.tryParse('$value') ?? 0;
      } catch (_) {
        // A missing table on an old file counts as nothing to report.
        return 0;
      }
    }

    final orphans = <String, int>{
      'tasks.space': await count(
        'SELECT count(*) AS c FROM tasks t WHERE t.space_id IS NOT NULL '
        'AND NOT EXISTS (SELECT 1 FROM spaces s WHERE s.id = t.space_id)',
      ),
      'subtasks.task': await count(
        'SELECT count(*) AS c FROM subtasks s WHERE NOT EXISTS '
        '(SELECT 1 FROM tasks t WHERE t.id = s.task_id)',
      ),
      'flash_cards.space': await count(
        'SELECT count(*) AS c FROM flash_cards f WHERE f.space_id IS NOT NULL '
        'AND NOT EXISTS (SELECT 1 FROM spaces s WHERE s.id = f.space_id)',
      ),
      'class_slots.space': await count(
        'SELECT count(*) AS c FROM class_slots c WHERE NOT EXISTS '
        '(SELECT 1 FROM spaces s WHERE s.id = c.space_id)',
      ),
      'task_tags.task': await count(
        'SELECT count(*) AS c FROM task_tags tt WHERE NOT EXISTS '
        '(SELECT 1 FROM tasks t WHERE t.id = tt.task_id)',
      ),
      'task_tags.tag': await count(
        'SELECT count(*) AS c FROM task_tags tt WHERE NOT EXISTS '
        '(SELECT 1 FROM tags t WHERE t.id = tt.tag_id)',
      ),
    };
    return IntegrityReport(pragma: pragma, orphans: orphans);
  }
}
