import 'database.dart';

/// The result of a local integrity pass: SQLite's own verdict plus the
/// orphan counts of the relations the schema cannot enforce.
class IntegrityReport {
  const IntegrityReport({
    required this.pragma,
    required this.orphans,
    this.errors = const [],
  });

  /// `ok`, or the first problem SQLite reported.
  final String pragma;

  /// Rows whose parent is missing, keyed by relation.
  final Map<String, int> orphans;

  /// Relations whose check could not run at all (a locked or malformed
  /// database). A failed check is never reported as a clean one.
  final List<String> errors;

  int get orphanTotal =>
      orphans.values.fold(0, (sum, count) => sum + count);

  bool get isHealthy => pragma == 'ok' && orphanTotal == 0 && errors.isEmpty;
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

    final errors = <String>[];
    Future<int> count(String relation, String sql) async {
      try {
        final row = await db.customSelect(sql).getSingle();
        final value = row.data.values.first;
        return value is int ? value : int.tryParse('$value') ?? 0;
      } catch (_) {
        // A missing table on an old file is not an orphan, but a query that
        // could not run at all must not read as "clean" either.
        errors.add(relation);
        return 0;
      }
    }

    String child(String childTable, String childColumn, String parentTable) =>
        'SELECT count(*) AS c FROM $childTable c WHERE '
        'c.$childColumn IS NOT NULL AND NOT EXISTS '
        '(SELECT 1 FROM $parentTable p WHERE p.id = c.$childColumn)';

    final orphans = <String, int>{
      'tasks.space': await count(
        'tasks.space',
        child('tasks', 'space_id', 'spaces'),
      ),
      'subtasks.task': await count(
        'subtasks.task',
        child('subtasks', 'task_id', 'tasks'),
      ),
      'flash_cards.space': await count(
        'flash_cards.space',
        child('flash_cards', 'space_id', 'spaces'),
      ),
      'class_slots.space': await count(
        'class_slots.space',
        child('class_slots', 'space_id', 'spaces'),
      ),
      'task_tags.task': await count(
        'task_tags.task',
        child('task_tags', 'task_id', 'tasks'),
      ),
      'task_tags.tag': await count(
        'task_tags.tag',
        child('task_tags', 'tag_id', 'tags'),
      ),
      'reminders.task': await count(
        'reminders.task',
        child('reminders', 'task_id', 'tasks'),
      ),
      'attachments.task': await count(
        'attachments.task',
        child('attachments', 'task_id', 'tasks'),
      ),
      'task_events.task': await count(
        'task_events.task',
        child('task_events', 'task_id', 'tasks'),
      ),
      'focus_sessions.task': await count(
        'focus_sessions.task',
        child('focus_sessions', 'task_id', 'tasks'),
      ),
      'habit_checks.habit': await count(
        'habit_checks.habit',
        child('habit_checks', 'habit_id', 'habits'),
      ),
      'scores.space': await count(
        'scores.space',
        child('scores', 'space_id', 'spaces'),
      ),
      'attendance.space': await count(
        'attendance.space',
        child('attendance', 'space_id', 'spaces'),
      ),
      'spaces.semester': await count(
        'spaces.semester',
        child('spaces', 'semester_id', 'semesters'),
      ),
    };
    return IntegrityReport(
      pragma: pragma,
      orphans: orphans,
      errors: errors,
    );
  }
}
