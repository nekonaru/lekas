import 'dart:async' show StreamController;

import 'package:drift/drift.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:uuid/uuid.dart';
import '../domain/template_placeholders.dart';
import 'database.dart';
import 'task_dep_repository.dart';
import 'task_template_repository.dart' show decodeSubtaskTitles;

class TaskRepository {
  final AppDatabase db;
  TaskRepository(this.db);

  /// Tasks that became startable because the task passed to [markDone] was
  /// their last open prerequisite (design section 5.27). The notification
  /// layer listens; nothing else subscribes.
  final StreamController<String> _unblockedController =
      StreamController<String>.broadcast();

  Stream<String> get justUnblocked => _unblockedController.stream;

  /// Closes [justUnblocked] when the provider that owns this repository is
  /// disposed, so no listener is called on a dead container.
  void dispose() {
    _unblockedController.close();
  }

  /// Query streams already handed out, keyed by their arguments.
  ///
  /// drift reuses the stream behind a query, but every `watch()` call wraps
  /// it in a new object. A `StreamBuilder` compares streams by identity, so
  /// building a screen with `stream: repo.watchTasks(...)` used to cancel and
  /// reopen the subscription on every rebuild: one extra query, one pass
  /// through the waiting state (a spinner flash) for every tap in selection
  /// mode. Returning the same instance keeps a single subscription alive for
  /// as long as anyone listens.
  final Map<String, Stream<Object>> _watchCache = {};

  Stream<T> _watch<T extends Object>(String key, Stream<T> Function() build) {
    final cached = _watchCache[key];
    if (cached != null) return cached as Stream<T>;
    final created = build();
    _watchCache[key] = created;
    return created;
  }

  Stream<List<Task>> watchTasks({String? spaceId, bool includeInbox = false}) {
    return _watch('tasks:${spaceId ?? '*'}:$includeInbox', () {
      final query = db.select(db.tasks)..where((t) => t.deletedAt.isNull());
      if (spaceId != null) {
        query.where((t) => t.spaceId.equals(spaceId));
      } else if (!includeInbox) {
        query.where((t) => t.inbox.equals(false));
      }
      return query.watch();
    });
  }

  Future<List<Task>> getTasks(
      {String? spaceId, bool includeInbox = false}) async {
    final query = db.select(db.tasks)..where((t) => t.deletedAt.isNull());
    if (spaceId != null) {
      query.where((t) => t.spaceId.equals(spaceId));
    } else if (!includeInbox) {
      query.where((t) => t.inbox.equals(false));
    }
    return query.get();
  }

  Future<Task> getTask(String id) async {
    return (db.select(db.tasks)..where((t) => t.id.equals(id))).getSingle();
  }

  /// The most recently created task that is still in the app (design
  /// section 7.16): the source for "repeat space, type and deadline time".
  /// Inbox and completed tasks count, they are just as recent as the rest.
  Future<Task?> getLatestTask() async {
    final query = db.select(db.tasks)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
      ..limit(1);
    final rows = await query.get();
    return rows.isEmpty ? null : rows.first;
  }

  Future<void> insertTask(Task task) async {
    await db.into(db.tasks).insert(task);
  }

  Future<void> updateTask(Task task) async {
    await db.update(db.tasks).replace(task);
  }

  Future<void> softDeleteTask(String id) async {
    // Write only the two columns: replace() would rebuild the row from
    // scratch and drop notes, deadline, space and every other field.
    await (db.update(db.tasks)..where((t) => t.id.equals(id))).write(
      TasksCompanion(
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
        deletedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ),
    );
  }

  Future<void> restoreTask(String id) async {
    await (db.update(db.tasks)..where((t) => t.id.equals(id))).write(
      TasksCompanion(
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
        deletedAt: const Value(null),
      ),
    );
  }

  /// Marks a task done. If the task carries a repeat kind, the next
  /// occurrence is created automatically; nothing else happens to it.
  Future<void> markDone(String id, {int? completedAt}) async {
    // Read, update and the recurring insert must be one atomic write. Two
    // rapid taps on the same task would otherwise both create the next
    // occurrence of a recurring series.
    await db.transaction(() async {
      final existing = await getTask(id);
      // Already done: leave completedAt alone (a second call used to move it,
      // and streaks and the daily review key on that timestamp) and open no
      // doors twice.
      if (existing.status == 'done') return;
      await db.update(db.tasks).replace(existing.copyWith(
        status: 'done',
        completedAt: Value(completedAt ?? DateTime.now().millisecondsSinceEpoch),
        updatedAt: DateTime.now().millisecondsSinceEpoch,
      ));
      // Recurring task: schedule the next occurrence.
      if (existing.repeatKind != null) {
        final next = _nextOccurrence(existing);
        if (next != null) await insertTask(next);
      }
      for (final freed in await TaskDepRepository(db).unblockedBy(id)) {
        if (!_unblockedController.isClosed) _unblockedController.add(freed);
      }
    });
  }

  /// Moves a recurring task to its next occurrence without completing this
  /// one: "skip this week" keeps the series and its history intact. The
  /// start date moves by the same amount as the deadline. Returns false
  /// when the task does not repeat or has no deadline to advance.
  Future<bool> skipOccurrence(String id) async {
    final task = await getTask(id);
    if (task.repeatKind == null || task.deadline == null) return false;
    final next = _nextOccurrence(task);
    final nextDeadline = next?.deadline;
    if (next == null || nextDeadline == null) return false;
    final shift = nextDeadline - task.deadline!;
    await db.update(db.tasks).replace(task.copyWith(
          deadline: Value(nextDeadline),
          startAt: task.startAt == null
              ? const Value.absent()
              : Value(task.startAt! + shift),
          updatedAt: DateTime.now().millisecondsSinceEpoch,
        ));
    return true;
  }

  /// The next occurrence of a recurring [task] (design: simple recurring
  /// tasks). Returns null when the kind is unknown.
  Task? _nextOccurrence(Task task) {
    final baseMs = task.deadline ?? task.createdAt;
    final from = DateTime.fromMillisecondsSinceEpoch(baseMs);
    final every = task.repeatEvery ?? 1;
    DateTime next;
    switch (task.repeatKind) {
      case 'daily':
        next = from.add(Duration(days: every));
      case 'weekly':
        next = from.add(Duration(days: 7 * every));
      case 'weekdays':
        final wanted = (task.repeatDays ?? '')
            .split(',')
            .map((part) => int.tryParse(part.trim()))
            .whereType<int>()
            .where((day) => day >= 1 && day <= 7)
            .toSet();
        if (wanted.isEmpty) return null;
        next = from;
        for (var step = 1; step <= 7; step++) {
          final candidate = from.add(Duration(days: step));
          if (wanted.contains(candidate.weekday)) {
            next = candidate;
            break;
          }
        }
      case 'monthly':
        // Dart rolls over when a day does not exist in the target month
        // (Jan 31 + 1 month would be Mar 3), so clamp to the month's last day.
        final target =
            DateTime(from.year, from.month + every, 1, from.hour, from.minute);
        final lastDay = DateTime(target.year, target.month + 1, 0).day;
        next = DateTime(
          target.year,
          target.month,
          from.day < lastDay ? from.day : lastDay,
          from.hour,
          from.minute,
        );
      default:
        return null;
    }
    // The start date follows the deadline, like skipOccurrence does: a next
    // occurrence must not stay visible from the old start day.
    final shift = task.deadline == null
        ? 0
        : next.millisecondsSinceEpoch - task.deadline!;
    return task.copyWith(
      id: const Uuid().v4(),
      status: 'todo',
      pinned: false,
      focusDate: const Value(null),
      completedAt: const Value(null),
      repeatKind: Value(task.repeatKind),
      repeatEvery: Value(task.repeatEvery),
      repeatDays: Value(task.repeatDays),
      createdAt: DateTime.now().millisecondsSinceEpoch,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
      startAt: task.startAt == null
          ? const Value.absent()
          : Value(task.startAt! + shift),
      deadline: task.deadline != null ? Value(next.millisecondsSinceEpoch) : const Value.absent(),
    );
  }
  /// Puts a finished task back on the list: the undo snackbars and the
  /// focus picker both need it (design section 5.24).
  Future<void> reopenTask(String id) async {
    final existing = await getTask(id);
    await db.update(db.tasks).replace(existing.copyWith(
      status: 'todo',
      completedAt: const Value(null),
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    ));
  }

  /// Pins or unpins a task (design section 5.9): pinned tasks always come
  /// first on the Today screen, outside the urgency order.
  Future<void> setPinned(String id, bool pinned) async {
    await (db.update(db.tasks)..where((t) => t.id.equals(id))).write(
      TasksCompanion(
        pinned: Value(pinned),
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ),
    );
  }

  /// Picks or releases a task as focus of the day (design section 5.24).
  /// Passing null clears yesterday's focus so it never carries over.
  Future<void> setFocusDate(String id, int? focusDate) async {
    await (db.update(db.tasks)..where((t) => t.id.equals(id))).write(
      TasksCompanion(
        focusDate: Value(focusDate),
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ),
    );
  }

  /// Copies a task with its subtasks and tags in one tap (design section
  /// 5.9). The copy starts fresh: not done, not pinned, deadline unchanged.
  Future<Task> duplicateTask(String id) async {
    final source = await getTask(id);
    final now = DateTime.now().millisecondsSinceEpoch;
    final copy = source.copyWith(
      id: const Uuid().v4(),
      status: 'todo',
      pinned: false,
      focusDate: const Value(null),
      submittedAt: const Value(null),
      completedAt: const Value(null),
      createdAt: now,
      updatedAt: now,
      deletedAt: const Value(null),
    );
    // The copy is all or nothing: the task row, its subtasks and its links
    // are written in one transaction, so the copy never appears half made.
    await db.transaction(() async {
      await insertTask(copy);
      final subtasks = await (db.select(db.subtasks)
            ..where((t) => t.taskId.equals(id) & t.deletedAt.isNull()))
          .get();
      for (final subtask in subtasks) {
        await db.into(db.subtasks).insert(subtask.copyWith(
              id: const Uuid().v4(),
              taskId: copy.id,
              done: false,
              updatedAt: now,
            ));
      }

      final links = await (db.select(db.taskTags)
            ..where((t) => t.taskId.equals(id)))
          .get();
      for (final link in links) {
        await db.into(db.taskTags).insert(
              TaskTag(taskId: copy.id, tagId: link.tagId),
              mode: InsertMode.insertOrIgnore,
            );
      }
    });
    return copy;
  }

  /// Builds a new task from a template: the name, type and estimate are
  /// copied and every subtask of the template is added, unchecked, so a new
  /// task comes pre filled (design section 5.9).
  Future<Task> createFromTemplate(
    TaskTemplate template, {
    String? spaceId,
    int? deadline,
    TemplateContext? placeholders,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final title = placeholders == null
        ? template.name
        : resolvePlaceholders(template.name, placeholders);
    final task = Task(
      id: const Uuid().v4(),
      spaceId: spaceId,
      title: title,
      type: template.type,
      estimateMinutes: template.estimateMinutes,
      deadline: deadline,
      priority: 1,
      status: 'todo',
      isGroup: false,
      pinned: false,
      inbox: spaceId == null,
      createdAt: now,
      updatedAt: now,
    );
    await insertTask(task);

    // A template either fills the task completely or not at all.
    await db.transaction(() async {
      var order = 0;
      final subtaskTitles = placeholders == null
          ? decodeSubtaskTitles(template.subtasksJson)
          : resolvePlaceholderList(
              decodeSubtaskTitles(template.subtasksJson), placeholders);
      for (final title in subtaskTitles) {
        await db.into(db.subtasks).insert(
              Subtask(
                id: const Uuid().v4(),
                taskId: task.id,
                title: title,
                done: false,
                sortOrder: order++,
                updatedAt: now,
              ),
            );
      }
    });
    return task;
  }

  Stream<List<Task>> watchInbox() {
    return _watch('inbox', () {
      return (db.select(db.tasks)
            ..where((t) => t.inbox.equals(true) & t.deletedAt.isNull()))
          .watch();
    });
  }

  /// Open task counts per space and for the inbox, aggregated in SQL. The
  /// spaces list only shows an int per row; watching every task shipped
  /// notes and source text of the whole table on each write.
  Stream<({Map<String, int> bySpace, int inbox})> watchOpenCounts() {
    return _watch('open-counts', () {
      final count = db.tasks.id.count();
      final query = db.selectOnly(db.tasks)
        ..addColumns([db.tasks.spaceId, db.tasks.inbox, count])
        ..where(db.tasks.status.equals('done').not() &
            db.tasks.deletedAt.isNull())
        ..groupBy([db.tasks.spaceId, db.tasks.inbox]);
      return query.watch().map((rows) {
        final bySpace = <String, int>{};
        var inbox = 0;
        for (final row in rows) {
          final n = row.read(count) ?? 0;
          final spaceId = row.read(db.tasks.spaceId);
          if (spaceId != null) {
            bySpace[spaceId] = n;
          } else if (row.read(db.tasks.inbox) ?? false) {
            inbox += n;
          }
        }
        return (bySpace: bySpace, inbox: inbox);
      });
    });
  }

  /// Turns user text into a safe FTS5 query: each token becomes a quoted
  /// prefix term, so punctuation and quotes can never break the MATCH.
  static String _ftsQuery(String raw) {
    final tokens = raw
        .split(RegExp(r'[^\p{L}\p{N}]+', unicode: true))
        .where((token) => token.isNotEmpty)
        .map((token) => '"${token.replaceAll('"', '""')}"*');
    return tokens.isEmpty ? '""' : tokens.join(' ');
  }

  /// Full text search over titles and notes, newest deadline first.
  ///
  /// Both paths apply the same rule: every whitespace-separated token must
  /// appear. The FTS index matches them as word prefixes, the LIKE fallback
  /// (used when the SQLite build has no FTS5) as substrings, so a short
  /// token behaves the same and a partial word can differ at the edges.
  Future<List<Task>> searchTasks(String query, {int limit = 50}) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const [];
    final tokens = trimmed
        .split(RegExp(r'\s+'))
        .where((token) => token.isNotEmpty)
        .toList();
    if (tokens.isEmpty) return const [];
    try {
      final rows = await db.customSelect(
        'SELECT t.* FROM tasks t JOIN tasks_fts f ON f.rowid = t.rowid '
        'WHERE tasks_fts MATCH ? AND t.deleted_at IS NULL '
        'ORDER BY t.deadline IS NULL, t.deadline LIMIT ?',
        variables: [
          Variable.withString(_ftsQuery(trimmed)),
          Variable.withInt(limit),
        ],
      ).get();
      return [for (final row in rows) db.tasks.map(row.data)];
    } catch (_) {
      // No FTS5 in this build: the plain substring search still works, with
      // the LIKE wildcards escaped and an explicit escape character.
      Expression<bool>? match;
      for (final token in tokens) {
        final escaped = token
            .replaceAll('\\', '\\\\')
            .replaceAll('%', '\\%')
            .replaceAll('_', '\\_');
        final like = '%$escaped%';
        final one = db.tasks.title.like(like, escapeChar: '\\') |
            db.tasks.notes.like(like, escapeChar: '\\');
        match = match == null ? one : match & one;
      }
      return (db.select(db.tasks)
            ..where((t) => t.deletedAt.isNull() & match!)
            ..orderBy([
              (t) => OrderingTerm.asc(t.deadline.isNull()),
              (t) => OrderingTerm.asc(t.deadline),
            ])
            ..limit(limit))
          .get();
    }
  }

  /// The tasks with the given ids, watched. Used where a screen resolves a
  /// few references (dependencies) instead of loading the whole table.
  Stream<List<Task>> watchTasksByIds(Iterable<String> ids) {
    final sorted = ids.toSet().toList()..sort();
    return _watch('byIds:${sorted.join(',')}', () {
      return (db.select(db.tasks)..where((t) => t.id.isIn(sorted))).watch();
    });
  }

  /// Tasks whose deadline falls in [start, end), sorted by deadline. The day
  /// screen needs one day, not the whole table.
  Stream<List<Task>> watchTasksBetween(DateTime start, DateTime end) {
    final from = start.millisecondsSinceEpoch;
    final to = end.millisecondsSinceEpoch;
    return _watch('between:$from:$to', () {
      return (db.select(db.tasks)
            ..where((t) =>
                t.deletedAt.isNull() &
                t.deadline.isBiggerOrEqualValue(from) &
                t.deadline.isSmallerThanValue(to))
            ..orderBy([(t) => OrderingTerm.asc(t.deadline)]))
          .watch();
    });
  }

  /// How many rows sit in the trash, counted in SQL for the drawer badge.
  Stream<int> watchTrashCount() {
    return _watch('trash-count', () {
      final count = db.tasks.id.count();
      final query = db.selectOnly(db.tasks)
        ..addColumns([count])
        ..where(db.tasks.deletedAt.isNotNull());
      return query.watchSingle().map((row) => row.read(count) ?? 0);
    });
  }

  /// Rows sitting in the trash: only the soft deleted ones, newest first.
  Stream<List<Task>> watchTrash() {
    return _watch('trash', () {
      return (db.select(db.tasks)
            ..where((t) => t.deletedAt.isNotNull())
            ..orderBy([(t) => OrderingTerm.desc(t.deletedAt)]))
          .watch();
    });
  }

  /// Folds [mergedIds] into [survivorId]: subtasks, tags, attachments,
  /// reminders, events, focus sessions, dependencies and children move to the
  /// survivor, then the merged rows are soft deleted so the trash can still
  /// bring them back.
  Future<void> mergeTasks({
    required String survivorId,
    required Iterable<String> mergedIds,
  }) async {
    final ids = mergedIds.where((id) => id != survivorId).toSet().toList();
    if (ids.isEmpty) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.transaction(() async {
      // Children and simple owners: one update each.
      await (db.update(db.subtasks)..where((t) => t.taskId.isIn(ids)))
          .write(SubtasksCompanion(taskId: Value(survivorId)));
      await (db.update(db.attachments)..where((t) => t.taskId.isIn(ids)))
          .write(AttachmentsCompanion(taskId: Value(survivorId)));
      await (db.update(db.reminders)..where((t) => t.taskId.isIn(ids)))
          .write(RemindersCompanion(taskId: Value(survivorId)));
      await (db.update(db.taskEvents)..where((t) => t.taskId.isIn(ids)))
          .write(TaskEventsCompanion(taskId: Value(survivorId)));
      await (db.update(db.focusSessions)..where((t) => t.taskId.isIn(ids)))
          .write(FocusSessionsCompanion(taskId: Value(survivorId)));
      await (db.update(db.tasks)..where((t) => t.parentId.isIn(ids)))
          .write(TasksCompanion(parentId: Value(survivorId)));
      await (db.update(db.examTopics)..where((t) => t.examId.isIn(ids)))
          .write(ExamTopicsCompanion(examId: Value(survivorId)));

      // Tags: copy the links first so an existing survivor tag wins the
      // primary key, then drop the old links.
      final links = await (db.select(db.taskTags)
            ..where((t) => t.taskId.isIn(ids)))
          .get();
      for (final link in links) {
        await db.into(db.taskTags).insert(
              TaskTag(taskId: survivorId, tagId: link.tagId),
              mode: InsertMode.insertOrIgnore,
            );
      }
      await (db.delete(db.taskTags)..where((t) => t.taskId.isIn(ids))).go();

      // Dependencies point both ways: rebuild them against the survivor and
      // never leave a self edge or a duplicate.
      final deps = await (db.select(db.taskDeps)
            ..where((t) => t.taskId.isIn(ids) | t.dependsOn.isIn(ids)))
          .get();
      await (db.delete(db.taskDeps)
            ..where((t) => t.taskId.isIn(ids) | t.dependsOn.isIn(ids)))
          .go();
      for (final dep in deps) {
        final taskId = ids.contains(dep.taskId) ? survivorId : dep.taskId;
        final dependsOn =
            ids.contains(dep.dependsOn) ? survivorId : dep.dependsOn;
        if (taskId == dependsOn) continue;
        await db.into(db.taskDeps).insert(
              TaskDep(taskId: taskId, dependsOn: dependsOn),
              mode: InsertMode.insertOrIgnore,
            );
      }

      // The earliest deadline of the group is not lost when the survivor
      // had none.
      final survivor = await getTask(survivorId);
      if (survivor.deadline == null) {
        final deadlines = (await (db.select(db.tasks)
                  ..where((t) => t.id.isIn(ids) & t.deadline.isNotNull()))
                .get())
            .map((t) => t.deadline!)
            .toList()
          ..sort();
        if (deadlines.isNotEmpty) {
          await (db.update(db.tasks)..where((t) => t.id.equals(survivorId)))
              .write(TasksCompanion(deadline: Value(deadlines.first)));
        }
      }

      await (db.update(db.tasks)..where((t) => t.id.isIn(ids))).write(
        TasksCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
        ),
      );
    });
  }

  /// Removes a trashed task for good. This one really deletes the row,
  /// which is what the trash screen promises to the user.
  ///
  /// The schema sets no `ON DELETE CASCADE`, so every child row has to go
  /// here or it is left behind as an orphan that still joins against a task
  /// that no longer exists.
  Future<void> deletePermanently(String id) => deletePermanentlyAll([id]);

  /// The bulk form of [deletePermanently]: one query for the alarms and one
  /// transaction for the whole selection, instead of one of each per task.
  Future<void> deletePermanentlyAll(Iterable<String> ids) async {
    final list = ids.toSet().toList();
    if (list.isEmpty) return;
    // The row deletion hides the reminders from the reconciler, so cancel
    // their plugin alarms here before the rows disappear.
    final alarmIds = (await (db.select(db.reminders)
          ..where((t) => t.taskId.isIn(list)))
        .get())
        .map((row) => row.notifId)
        .toList();
    await db.transaction(() async {
      // Exam topics hang off the exam task id with no foreign key, so they
      // are removed by hand or they stay invisible forever.
      await (db.delete(db.examTopics)..where((t) => t.examId.isIn(list))).go();
      await (db.delete(db.subtasks)..where((t) => t.taskId.isIn(list))).go();
      await (db.delete(db.taskTags)..where((t) => t.taskId.isIn(list))).go();
      await (db.delete(db.attachments)..where((t) => t.taskId.isIn(list))).go();
      await (db.delete(db.reminders)..where((t) => t.taskId.isIn(list))).go();
      await (db.delete(db.taskEvents)..where((t) => t.taskId.isIn(list))).go();
      await (db.delete(db.focusSessions)..where((t) => t.taskId.isIn(list))).go();
      await (db.delete(db.taskDeps)
            ..where((t) => t.taskId.isIn(list) | t.dependsOn.isIn(list)))
          .go();
      // A group task can hold children through `parent_id`; they move to the
      // inbox instead of dangling with a dead parent.
      await (db.update(db.tasks)..where((t) => t.parentId.isIn(list))).write(
        const TasksCompanion(
          parentId: Value(null),
          inbox: Value(true),
        ),
      );
      await (db.delete(db.tasks)..where((t) => t.id.isIn(list))).go();
    });
    // Widget tests and desktop have no notification plugin; a cancellation
    // failure there is harmless because there is no alarm to ring.
    for (final notifId in alarmIds) {
      try {
        await FlutterLocalNotificationsPlugin().cancel(id: notifId);
      } catch (_) {
        // No plugin channel: nothing to cancel.
      }
    }
  }

  Future<int> countInbox() async {
    // COUNT(*) in SQLite instead of loading every row into Dart.
    final count = db.tasks.id.count();
    final query = db.selectOnly(db.tasks)
      ..addColumns([count])
      ..where(db.tasks.inbox.equals(true) & db.tasks.deletedAt.isNull());
    final row = await query.getSingle();
    return row.read(count) ?? 0;
  }
}
