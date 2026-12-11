import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

part 'database.g.dart';

/// One academic semester. Exactly one row should be active at a time, but
/// the schema does not enforce it: an install that has never seen a write
/// keeps its single default row, and the repository transaction flips the
/// flag for everyone else.
class Semesters extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  BoolColumn get isActive => boolean().withDefault(const Constant(false))();

  /// Archived semesters keep their courses and grades but leave the active
  /// list and the pickers (schema 17).
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// One tracked course or container. Lookups by id use the primary key;
/// the secondary indexes below cover the filters of the lists (schema 3).
@TableIndex(name: 'idx_spaces_deleted', columns: {#deletedAt})
class Spaces extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get code => text().nullable()();
  IntColumn get color => integer()();
  TextColumn get level => text().nullable()();
  TextColumn get period => text().nullable()();
  IntColumn get sks => integer().nullable()();
  TextColumn get targetGrade => text().nullable()();
  TextColumn get finalGrade => text().nullable()();
  TextColumn get kind => text().withDefault(const Constant('course'))();

  /// Attendance (design section 5.19): planned meetings and the absence
  /// limit in percent, both with the campus defaults applied in code.
  IntColumn get totalMeetings => integer().nullable()();
  IntColumn get maxAbsentPercent => integer().nullable()();
  BoolColumn get excusedCountsAbsent => boolean().nullable()();

  /// The optional "mark your attendance" prompt of design section 5.19.
  BoolColumn get attendPrompt => boolean().nullable()();

  BoolColumn get archived => boolean().withDefault(const Constant(false))();

  /// Manual drag order for the spaces list (design: spaces reorder). New
  /// spaces start at 0 and sort by name until the first drag writes
  /// stepped values in.
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  /// The semester this space belongs to. Nullable: rows written before
  /// schema 5 fall into the default semester during the migration.
  TextColumn get semesterId => text().nullable().references(Semesters, #id)();

  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class SpaceAliases extends Table {
  TextColumn get spaceId => text().references(Spaces, #id)();
  TextColumn get alias => text()();

  @override
  Set<Column> get primaryKey => {spaceId, alias};
}

class SpaceMeta extends Table {
  TextColumn get spaceId => text().references(Spaces, #id)();
  TextColumn get key => text()();
  TextColumn get value => text().nullable()();

  @override
  Set<Column> get primaryKey => {spaceId, key};
}

/// Every list screen filters on `deleted_at IS NULL` and then on the
/// deadline, the status or the course, so those four columns are indexed.
@TableIndex(name: 'idx_tasks_deadline', columns: {#deadline})
@TableIndex(name: 'idx_tasks_status', columns: {#status})
@TableIndex(name: 'idx_tasks_space', columns: {#spaceId})
@TableIndex(name: 'idx_tasks_deleted', columns: {#deletedAt})
@TableIndex(name: 'idx_tasks_focus', columns: {#focusDate})
class Tasks extends Table {
  TextColumn get id => text()();
  TextColumn get spaceId => text().nullable().references(Spaces, #id)();
  TextColumn get title => text()();
  TextColumn get notes => text().nullable()();
  TextColumn get type => text().nullable()();
  IntColumn get deadline => integer().nullable()();
  IntColumn get startAt => integer().nullable()();
  TextColumn get energy => text().nullable()();
  IntColumn get priority => integer().withDefault(const Constant(1))();
  TextColumn get status => text().withDefault(const Constant('todo'))();
  RealColumn get weightPercent => real().nullable()();
  RealColumn get scoreObtained => real().nullable()();
  IntColumn get estimateMinutes => integer().nullable()();
  BoolColumn get isGroup => boolean().withDefault(const Constant(false))();
  BoolColumn get pinned => boolean().withDefault(const Constant(false))();
  BoolColumn get inbox => boolean().withDefault(const Constant(false))();
  IntColumn get targetAt => integer().nullable()();
  TextColumn get submitMethod => text().nullable()();
  TextColumn get submitTarget => text().nullable()();
  TextColumn get filenamePattern => text().nullable()();
  IntColumn get submittedAt => integer().nullable()();
  IntColumn get focusDate => integer().nullable()();
  TextColumn get parentId => text().nullable().references(Tasks, #id)();
  TextColumn get repeatKind => text().nullable()();
  IntColumn get repeatEvery => integer().nullable()();
  TextColumn get repeatDays => text().nullable()();
  TextColumn get sourceText => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get completedAt => integer().nullable()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'idx_subtasks_task', columns: {#taskId})
class Subtasks extends Table {
  TextColumn get id => text()();
  TextColumn get taskId => text().references(Tasks, #id)();
  TextColumn get title => text()();
  BoolColumn get done => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'idx_class_slots_space', columns: {#spaceId})
class ClassSlots extends Table {
  TextColumn get id => text()();
  TextColumn get spaceId => text().references(Spaces, #id)();
  IntColumn get weekday => integer()();
  IntColumn get startMin => integer()();
  IntColumn get endMin => integer()();
  TextColumn get room => text().nullable()();
  TextColumn get kind => text().withDefault(const Constant('lecture'))();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class Tags extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().unique()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Reverse lookup by tag: the primary key only covers `tag_id` as its
/// second column, so filtering by tag alone needs its own index.
@TableIndex(name: 'idx_task_tags_tag', columns: {#tagId})
class TaskTags extends Table {
  TextColumn get taskId => text().references(Tasks, #id)();
  TextColumn get tagId => text().references(Tags, #id)();

  @override
  Set<Column> get primaryKey => {taskId, tagId};
}

@TableIndex(name: 'idx_attachments_task', columns: {#taskId})
class Attachments extends Table {
  TextColumn get id => text()();
  TextColumn get taskId => text().references(Tasks, #id)();
  TextColumn get kind => text()();
  TextColumn get pathOrUrl => text()();
  TextColumn get mime => text().nullable()();
  IntColumn get sizeBytes => integer().nullable()();
  IntColumn get createdAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Reminders are read per task and scheduled in `fire_at` order on every
/// sync (design section 5.4).
@TableIndex(name: 'idx_reminders_task', columns: {#taskId})
@TableIndex(name: 'idx_reminders_fire', columns: {#fireAt})
class Reminders extends Table {
  TextColumn get id => text()();
  TextColumn get taskId => text().nullable().references(Tasks, #id)();
  TextColumn get classSlotId => text().nullable().references(ClassSlots, #id)();
  IntColumn get fireAt => integer()();
  TextColumn get kind => text().nullable()();
  IntColumn get notifId => integer()();
  BoolColumn get fired => boolean().withDefault(const Constant(false))();
  IntColumn get ackedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'idx_task_events_task', columns: {#taskId})
class TaskEvents extends Table {
  TextColumn get id => text()();
  TextColumn get taskId => text().references(Tasks, #id)();
  TextColumn get kind => text()();
  TextColumn get oldValue => text().nullable()();
  TextColumn get newValue => text().nullable()();
  TextColumn get note => text().nullable()();
  IntColumn get createdAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'idx_focus_sessions_task', columns: {#taskId})
class FocusSessions extends Table {
  TextColumn get id => text()();
  TextColumn get taskId => text().references(Tasks, #id)();
  IntColumn get startedAt => integer()();
  IntColumn get durationSec => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

class TaskTemplates extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get type => text().nullable()();
  IntColumn get estimateMinutes => integer().nullable()();
  TextColumn get subtasksJson => text().nullable()();
  TextColumn get milestonesJson => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class ParserPrefs extends Table {
  TextColumn get key => text()();
  TextColumn get value => text().nullable()();

  @override
  Set<Column> get primaryKey => {key};
}

class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text().nullable()();

  @override
  Set<Column> get primaryKey => {key};
}

class TaskDeps extends Table {
  TextColumn get taskId => text().references(Tasks, #id)();
  TextColumn get dependsOn => text().references(Tasks, #id)();
  @override
  Set<Column> get primaryKey => {taskId, dependsOn};
}

/// Exceptions are read two ways: per slot during the schedule and per
/// calendar day when a holiday clears a class (design section 5.12).
@TableIndex(name: 'idx_class_exceptions_slot', columns: {#classSlotId})
@TableIndex(name: 'idx_class_exceptions_date', columns: {#date})
class ClassExceptions extends Table {
  TextColumn get id => text()();
  TextColumn get classSlotId => text().nullable().references(ClassSlots, #id)();
  TextColumn get date => text()();
  TextColumn get kind => text()();
  IntColumn get newStartMin => integer().nullable()();
  IntColumn get newEndMin => integer().nullable()();
  TextColumn get newRoom => text().nullable()();
  TextColumn get note => text().nullable()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'idx_space_items_space', columns: {#spaceId})
class SpaceItems extends Table {
  TextColumn get id => text()();
  TextColumn get spaceId => text().references(Spaces, #id)();
  TextColumn get title => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  TextColumn get checkedOn => text().nullable()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class QuickLinks extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get url => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'idx_class_notes_space', columns: {#spaceId})
class ClassNotes extends Table {
  TextColumn get id => text()();
  TextColumn get spaceId => text().references(Spaces, #id)();
  IntColumn get meetingNo => integer().nullable()();
  TextColumn get date => text().nullable()();
  TextColumn get title => text().nullable()();
  TextColumn get body => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class Diagnostics extends Table {
  TextColumn get id => text()();
  TextColumn get kind => text()();
  IntColumn get createdAt => integer()();
  TextColumn get result => text().nullable()();
  TextColumn get note => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class GradeComponents extends Table {
  TextColumn get spaceId => text().references(Spaces, #id)();
  TextColumn get key => text()();
  RealColumn get weightPercent => real()();

  @override
  Set<Column> get primaryKey => {spaceId, key};
}

class SavedFilters extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get queryJson => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// One recorded meeting of a class (design section 5.19): `present`,
/// `absent`, `excused` or `sick`, stored per local calendar day.
@TableIndex(name: 'idx_attendance_space_date', columns: {#spaceId, #date})
class Attendance extends Table {
  TextColumn get id => text()();
  TextColumn get spaceId => text().references(Spaces, #id)();
  TextColumn get slotId => text().nullable().references(ClassSlots, #id)();

  /// Local calendar day as `YYYY-MM-DD` (design section 10).
  TextColumn get date => text()();
  TextColumn get status => text()();
  TextColumn get note => text().nullable()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// One study flashcard (v1.16). Scheduling counters follow SM-2: the card
/// carries its own interval, ease factor and repetition count, so reviews
/// need no separate log table. `spaceId` null means the general deck.
@TableIndex(name: 'idx_flash_cards_due', columns: {#dueAt})
class FlashCards extends Table {
  TextColumn get id => text()();
  TextColumn get spaceId => text().nullable().references(Spaces, #id)();
  TextColumn get front => text()();
  TextColumn get back => text()();
  IntColumn get dueAt => integer()();
  IntColumn get intervalDays => integer().withDefault(const Constant(0))();
  RealColumn get easeFactor => real().withDefault(const Constant(2.5))();
  IntColumn get repetitions => integer().withDefault(const Constant(0))();
  IntColumn get lapses => integer().withDefault(const Constant(0))();
  TextColumn get kind => text().withDefault(const Constant('qa'))();
  TextColumn get options => text().nullable()();
  TextColumn get tags => text().nullable()();
  TextColumn get imagePath => text().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// One graded flashcard review (schema 16). The card row keeps only its
/// current counters, so this log is what makes retention over time and
/// per-card history possible.
@TableIndex(name: 'idx_card_reviews_card', columns: {#cardId})
@TableIndex(name: 'idx_card_reviews_at', columns: {#reviewedAt})
class CardReviews extends Table {
  TextColumn get id => text()();
  TextColumn get cardId => text()();
  TextColumn get spaceId => text().nullable()();

  /// The SM-2 grade the user gave: 1 forgot, 3 hard, 5 easy.
  IntColumn get quality => integer()();
  IntColumn get intervalDays => integer()();
  RealColumn get easeFactor => real()();
  IntColumn get reviewedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// One topic to study for an exam (schema 16). An exam is a task typed
/// quiz, midterm or final; its topics are the checklist the coverage meter
/// reads, so coverage no longer depends only on generated study tasks.
@TableIndex(name: 'idx_exam_topics_task', columns: {#examId})
class ExamTopics extends Table {
  TextColumn get id => text()();
  TextColumn get examId => text()();
  TextColumn get title => text()();
  BoolColumn get done => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// One finished exam simulation (schema 14). The score is kept so the
/// learner can see progress per topic across sessions instead of only the
/// last result. History reads order by created_at, so schema 15 indexes it.
@TableIndex(name: 'idx_simulations_created', columns: {#createdAt})
class SimulationResults extends Table {
  TextColumn get id => text()();
  TextColumn get spaceId => text().nullable()();
  IntColumn get correct => integer()();
  IntColumn get total => integer()();
  IntColumn get createdAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// One recorded grade (SMA grade book, schema 7). Each row is one score
/// event: Ulangan Harian, UTS, UAS and friends. Per-label averages and
/// component weights are applied at read time, nothing is pre-baked.
@TableIndex(name: 'idx_scores_space', columns: {#spaceId})
class Scores extends Table {
  TextColumn get id => text()();
  TextColumn get spaceId => text().references(Spaces, #id)();
  TextColumn get label => text()();
  IntColumn get value => integer()();
  TextColumn get note => text().nullable()();
  IntColumn get takenAt => integer()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// One habit to check off every day (schema 8). Kept deliberately small:
/// a name and a color, plus the checks stored in [HabitChecks].
@TableIndex(name: 'idx_habits_deleted', columns: {#deletedAt})
class Habits extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get color => text().withDefault(const Constant('#6366F1'))();

  /// ISO weekdays the habit runs on, comma separated. Null means every day
  /// (schema 17).
  TextColumn get scheduleDays => text().nullable()();

  /// How many check-ins a week the habit aims for. Null means no target.
  IntColumn get weeklyTarget => integer().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// One journal entry per day (schema 17): a mood, a short note, or both.
/// `date` is the local day key, so a day has one entry that edits in place.
@TableIndex(name: 'idx_journal_date', columns: {#date})
class JournalEntries extends Table {
  TextColumn get id => text()();
  TextColumn get date => text()();

  /// 1 (low) to 5 (great), null when only a note was written.
  IntColumn get mood => integer().nullable()();
  TextColumn get note => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// One completed check of a habit on one local calendar day (schema 8).
@TableIndex(name: 'idx_habit_checks_habit_date', columns: {#habitId, #date})
class HabitChecks extends Table {
  TextColumn get id => text()();
  TextColumn get habitId => text().references(Habits, #id)();

  /// Local calendar day as `YYYY-MM-DD` (design section 10).
  TextColumn get date => text()();
  IntColumn get createdAt => integer()();
  TextColumn get kind => text().withDefault(const Constant('check'))();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [
  Semesters,
  Spaces,
  SpaceAliases,
  SpaceMeta,
  Tasks,
  Subtasks,
  ClassSlots,
  Tags,
  TaskTags,
  Attachments,
  Reminders,
  TaskEvents,
  FocusSessions,
  TaskTemplates,
  ParserPrefs,
  Settings,
  TaskDeps,
  ClassExceptions,
  SpaceItems,
  QuickLinks,
  ClassNotes,
  Diagnostics,
  GradeComponents,
  SavedFilters,
  Attendance,
  FlashCards,
  Scores,
  Habits,
  HabitChecks,
  SimulationResults,
  CardReviews,
  ExamTopics,
  JournalEntries,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 17;

  /// Creates the default semester of a fresh install, active, so every
  /// space has a home and the tab is never empty on first run.
  static Future<void> createDefaultSemester(AppDatabase db) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.into(db.semesters).insert(
          SemestersCompanion.insert(
            id: const Uuid().v4(),
            name: 'Semester 1',
            isActive: const Value(true),
            createdAt: now,
            updatedAt: now,
          ),
        );
  }

  /// Schema 4 to 5: build one semester per distinct non empty period used
  /// by the spaces, attach each space to its period, and mark the semester
  /// of the most recently touched space active. Spaces with no period all
  /// land in one default semester; an empty database gets that one active.
  static Future<void> backfillSemesters(AppDatabase db) async {
    final allSpaces = await db.select(db.spaces).get();
    final now = DateTime.now().millisecondsSinceEpoch;
    final byPeriod = <String, String>{};
    for (final space in allSpaces) {
      final period = space.period?.trim() ?? '';
      if (period.isEmpty) continue;
      byPeriod.putIfAbsent(period, () => const Uuid().v4());
    }
    var order = 0;
    for (final entry in byPeriod.entries) {
      await db.into(db.semesters).insert(
            SemestersCompanion.insert(
              id: entry.value,
              name: entry.key,
              createdAt: now + order,
              updatedAt: now + order,
            ),
          );
      order++;
    }
    String? defaultId;
    if (allSpaces.isEmpty ||
        allSpaces.any((space) => (space.period?.trim() ?? '').isEmpty)) {
      defaultId = const Uuid().v4();
      await db.into(db.semesters).insert(
            SemestersCompanion.insert(
              id: defaultId,
              name: 'Semester 1',
              createdAt: now + order,
              updatedAt: now + order,
            ),
          );
    }
    for (final space in allSpaces) {
      final period = space.period?.trim() ?? '';
      final semesterId = period.isEmpty ? defaultId : byPeriod[period];
      if (semesterId == null) continue;
      await (db.update(db.spaces)..where((t) => t.id.equals(space.id))).write(
        SpacesCompanion(semesterId: Value(semesterId)),
      );
    }
    // The semester holding the most recently updated space becomes active,
    // so the tab opens on what the user was last working on.
    final sorted = [...allSpaces]
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    String? activeId;
    if (sorted.isEmpty) {
      activeId = defaultId;
    } else {
      final newest = sorted.first;
      final period = newest.period?.trim() ?? '';
      activeId = period.isEmpty ? defaultId : byPeriod[period];
    }
    if (activeId != null) {
      await (db.update(db.semesters)..where((t) => t.id.equals(activeId!)))
          .write(const SemestersCompanion(isActive: Value(true)));
    }
  }

  /// Creates the full text index over task titles and notes. FTS5 is not
  /// guaranteed on every SQLite build, so it is probed first: when it is
  /// missing the search falls back to LIKE and nothing else breaks.
  static Future<void> createSearchIndex(AppDatabase db) async {
    try {
      // Already built: nothing to do, so this can run on every open and
      // still build the index later if an earlier run lacked FTS5.
      final existing = await db.customSelect(
        "SELECT name FROM sqlite_master WHERE type = 'table' "
        "AND name = 'tasks_fts'",
      ).get();
      if (existing.isNotEmpty) return;
      await db.customStatement(
        'CREATE VIRTUAL TABLE tasks_fts USING fts5('
        "title, notes, content='tasks', content_rowid='rowid', "
        "tokenize='unicode61 remove_diacritics 2')",
      );
      await db.customStatement(
        "INSERT INTO tasks_fts(tasks_fts) VALUES('rebuild')",
      );
      await db.customStatement(
        'CREATE TRIGGER IF NOT EXISTS tasks_fts_ai AFTER INSERT ON tasks BEGIN '
        'INSERT INTO tasks_fts(rowid, title, notes) '
        'VALUES (new.rowid, new.title, new.notes); END',
      );
      await db.customStatement(
        'CREATE TRIGGER IF NOT EXISTS tasks_fts_ad AFTER DELETE ON tasks BEGIN '
        'INSERT INTO tasks_fts(tasks_fts, rowid, title, notes) '
        "VALUES ('delete', old.rowid, old.title, old.notes); END",
      );
      await db.customStatement(
        'CREATE TRIGGER IF NOT EXISTS tasks_fts_au '
        'AFTER UPDATE OF title, notes ON tasks BEGIN '
        'INSERT INTO tasks_fts(tasks_fts, rowid, title, notes) '
        "VALUES ('delete', old.rowid, old.title, old.notes); "
        'INSERT INTO tasks_fts(rowid, title, notes) '
        'VALUES (new.rowid, new.title, new.notes); END',
      );
    } catch (_) {
      // No FTS5 in this SQLite build, or a partial index: the LIKE search
      // stays and the database still opens.
    }
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await createDefaultSemester(this);
          await createSearchIndex(this);
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            // Attendance and the per course settings of design 5.19.
            await m.createTable(attendance);
            await m.addColumn(spaces, spaces.totalMeetings);
            await m.addColumn(spaces, spaces.maxAbsentPercent);
            await m.addColumn(spaces, spaces.excusedCountsAbsent);
            await m.addColumn(spaces, spaces.attendPrompt);
          }
          if (from < 3) {
            // Secondary indexes for the list, reminder and attendance
            // queries (schema 3). The generated objects carry the exact
            // CREATE INDEX statements.
            await m.createIndex(idxSpacesDeleted);
            await m.createIndex(idxTasksDeadline);
            await m.createIndex(idxTasksStatus);
            await m.createIndex(idxTasksSpace);
            await m.createIndex(idxTasksDeleted);
            await m.createIndex(idxTasksFocus);
            await m.createIndex(idxSubtasksTask);
            await m.createIndex(idxClassSlotsSpace);
            await m.createIndex(idxTaskTagsTag);
            await m.createIndex(idxAttachmentsTask);
            await m.createIndex(idxRemindersTask);
            await m.createIndex(idxRemindersFire);
            await m.createIndex(idxTaskEventsTask);
            await m.createIndex(idxFocusSessionsTask);
            await m.createIndex(idxClassExceptionsSlot);
            await m.createIndex(idxClassExceptionsDate);
            await m.createIndex(idxSpaceItemsSpace);
            await m.createIndex(idxClassNotesSpace);
            await m.createIndex(idxAttendanceSpaceDate);
          }
          if (from < 4) {
            // Manual spaces order, drag written in steps of 1024 so a new
            // drag rarely rewrites the whole column.
            await m.addColumn(spaces, spaces.sortOrder);
          }
          if (from < 5) {
            // Semesters become a first class row and every space points at
            // one; existing periods turn into semesters instead of being
            // lost (schema 5).
            await m.createTable(semesters);
            await m.addColumn(spaces, spaces.semesterId);
            await backfillSemesters(this);
          }
          if (from < 6) {
            // Study flashcards with their own SM-2 counters (schema 6).
            await m.createTable(flashCards);
            await m.createIndex(idxFlashCardsDue);
          }
          if (from < 7) {
            // The SMA grade book: one row per score event (schema 7).
            await m.createTable(scores);
            await m.createIndex(idxScoresSpace);
          }
          if (from < 8) {
            // Habit tracker: habits and their daily check-offs (schema 8).
            await m.createTable(habits);
            await m.createIndex(idxHabitsDeleted);
            await m.createTable(habitChecks);
            await m.createIndex(idxHabitChecksHabitDate);
          }
          if (from >= 8 && from < 9) {
            // A schema 8 file has the table without the rest-day kind; a
            // schema 2 file gets the current table from the from < 8 branch.
            await m.addColumn(habitChecks, habitChecks.kind);
          }
          // A lower bound of 9 would skip a schema 6 file, which has the
          // card table but not these columns: the bound is the table's own
          // creation schema, never the column's.
          if (from >= 6 && from < 10) {
            // Cards can be QA, cloze or multiple choice (schema 10).
            await m.addColumn(flashCards, flashCards.kind);
            await m.addColumn(flashCards, flashCards.options);
          }
          if (from < 11) {
            // Repeats can name specific weekdays (schema 11). Tasks existed
            // in every schema, so no lower bound.
            await m.addColumn(tasks, tasks.repeatDays);
          }
          if (from >= 6 && from < 12) {
            // Flashcards gain an explicit order within a deck (schema 12).
            await m.addColumn(flashCards, flashCards.sortOrder);
          }
          if (from < 13) {
            // Tasks carry an energy level for the Today suggestions
            // (schema 13).
            await m.addColumn(tasks, tasks.energy);
          }
          if (from >= 6 && from < 14) {
            // Cards gain tags and an optional local image (schema 14).
            await m.addColumn(flashCards, flashCards.tags);
            await m.addColumn(flashCards, flashCards.imagePath);
          }
          if (from < 14) {
            // Simulation scores are kept so progress can be charted. The
            // table and its index are created together: an index on a table
            // that a schema 12 file never had was the crash.
            await m.createTable(simulationResults);
            await m.createIndex(idxSimulationsCreated);
          }
          if (from < 16) {
            // The review log behind retention and per-card history, and the
            // per exam topic checklist (schema 16).
            await m.createTable(cardReviews);
            await m.createIndex(idxCardReviewsCard);
            await m.createIndex(idxCardReviewsAt);
            await m.createTable(examTopics);
            await m.createIndex(idxExamTopicsTask);
          }
          if (from < 17) {
            // Archived semesters, habit schedules and targets, the daily
            // journal, and the full text index over tasks (schema 17).
            // A file older than 5 or 8 gets the current table from its own
            // branch above, so these columns only apply to newer ones.
            if (from >= 5) await m.addColumn(semesters, semesters.archived);
            if (from >= 8) {
              await m.addColumn(habits, habits.scheduleDays);
              await m.addColumn(habits, habits.weeklyTarget);
            }
            await m.createTable(journalEntries);
            await m.createIndex(idxJournalDate);
            await createSearchIndex(this);
          }
          // Refresh planner statistics after any schema change.
          await m.database.customStatement('PRAGMA optimize');
        },
        // Retries the search index on every open: a file migrated while
        // FTS5 was unavailable gets it once the build has it.
        beforeOpen: (details) async {
          await createSearchIndex(this);
        },
      );
}
