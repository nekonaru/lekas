import 'dart:convert';
import 'dart:io';
import 'package:android_file_picker/android_file_picker.dart';
import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/services.dart' show PlatformException;
import 'package:path_provider/path_provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:uuid/uuid.dart';
import '../data/database.dart';
import '../data/models.dart';
import '../core/files_channel.dart';
import 'backup_crypto.dart';
import 'package:drift/drift.dart';

/// Thrown when a backup file cannot be trusted. The message is shown to
/// the user, and the import never touches the existing database.
class BackupFormatException implements Exception {
  const BackupFormatException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Roots an imported `file` attachment may never point into.
///
/// The attachment screen shares whatever path a row names, so a hostile
/// backup could plant `/data/user/0/<pkg>/databases/lekas.sqlite` next to a
/// plausible task and have the share sheet hand the database to whichever
/// app the user picks. A path under these prefixes is always app private:
/// no file picker on earth hands one out, so a backup carrying one is
/// either hostile or taken from a dead install and useless here anyway.
const List<String> kUntrustedAttachmentPrefixes = [
  '/data/data/',
  '/data/user/',
  '/data/misc/',
];

/// Whether an imported attachment row may be kept (design section 7.6).
///
/// `file` rows must stay outside app private storage, and `link` rows must
/// really be http links; the schema itself accepts any string, so the
/// import is the last place that can refuse them.
bool isSafeImportedAttachment(
  Attachment row, {
  List<String> blockedPrefixes = kUntrustedAttachmentPrefixes,
}) {
  if (row.kind == 'link') {
    return row.pathOrUrl.startsWith('http://') ||
        row.pathOrUrl.startsWith('https://');
  }
  for (final prefix in blockedPrefixes) {
    if (row.pathOrUrl.startsWith(prefix)) return false;
  }
  return true;
}

class BackupService {
  final AppDatabase db;
  BackupService(this.db);

  static const String backupVersion = '1.0';

  /// Files above this are refused before a single byte is parsed, so a
  /// corrupt or hostile file cannot exhaust memory while decoding.
  static const int maxBackupBytes = 50 * 1024 * 1024;

  /// Settings that belong to the device, not to the data: the app lock
  /// and a route waiting for a notification.
  static const Set<String> _lockKeys = {
    'app_lock_enabled',
    'app_lock_pin',
    'app_lock_salt',
  };
  static const String kPendingRouteSettingKey = 'pending_route';

  /// Columns added after an older backup could have been written, with the
  /// value the old file implies. Kept next to the migration history so a new
  /// non-nullable column gets its entry here at the same time.
  static const Map<String, Map<String, Object>> _backupDefaults = {
    'semesters': {'archived': false},
    'spaces': {'sortOrder': 0},
    'habit_checks': {'kind': 'check'},
    'flash_cards': {'kind': 'qa', 'sortOrder': 0},
  };

  /// The whole database as one compact JSON string, shared by the plain
  /// and the password protected export.
  Future<String> _buildJsonString() async {
    final data = <String, dynamic>{};
    data['version'] = backupVersion;
    data['exportedAt'] = DateTime.now().millisecondsSinceEpoch;

    // Export all tables
    data['semesters'] = (await db.select(db.semesters).get()).map((e) => e.toJson()).toList();
    data['spaces'] = (await db.select(db.spaces).get()).map((e) => e.toJson()).toList();
    data['space_aliases'] = (await db.select(db.spaceAliases).get()).map((e) => e.toJson()).toList();
    data['space_meta'] = (await db.select(db.spaceMeta).get()).map((e) => e.toJson()).toList();
    data['tasks'] = (await db.select(db.tasks).get()).map((e) => e.toJson()).toList();
    data['subtasks'] = (await db.select(db.subtasks).get()).map((e) => e.toJson()).toList();
    data['class_slots'] = (await db.select(db.classSlots).get()).map((e) => e.toJson()).toList();
    data['tags'] = (await db.select(db.tags).get()).map((e) => e.toJson()).toList();
    data['task_tags'] = (await db.select(db.taskTags).get()).map((e) => e.toJson()).toList();
    data['attachments'] = (await db.select(db.attachments).get()).map((e) => e.toJson()).toList();
    data['reminders'] = (await db.select(db.reminders).get()).map((e) => e.toJson()).toList();
    data['task_events'] = (await db.select(db.taskEvents).get()).map((e) => e.toJson()).toList();
    data['focus_sessions'] = (await db.select(db.focusSessions).get()).map((e) => e.toJson()).toList();
    data['task_templates'] = (await db.select(db.taskTemplates).get()).map((e) => e.toJson()).toList();
    data['parser_prefs'] = (await db.select(db.parserPrefs).get()).map((e) => e.toJson()).toList();
    // The lock hash and salt never leave the device: a 4-6 digit PIN with its
    // salt in the same file is no protection at all.
    data['settings'] = (await (db.select(db.settings)
              ..where((t) => t.key.isNotIn(_lockKeys.toList())))
            .get())
        .map((e) => e.toJson())
        .toList();
    data['task_deps'] = (await db.select(db.taskDeps).get()).map((e) => e.toJson()).toList();
    data['class_exceptions'] = (await db.select(db.classExceptions).get()).map((e) => e.toJson()).toList();
    data['space_items'] = (await db.select(db.spaceItems).get()).map((e) => e.toJson()).toList();
    data['quick_links'] = (await db.select(db.quickLinks).get()).map((e) => e.toJson()).toList();
    data['class_notes'] = (await db.select(db.classNotes).get()).map((e) => e.toJson()).toList();
    data['diagnostics'] = (await db.select(db.diagnostics).get()).map((e) => e.toJson()).toList();
    data['grade_components'] = (await db.select(db.gradeComponents).get()).map((e) => e.toJson()).toList();
    data['saved_filters'] = (await db.select(db.savedFilters).get()).map((e) => e.toJson()).toList();
    data['attendance'] = (await db.select(db.attendance).get()).map((e) => e.toJson()).toList();
    data['flash_cards'] = (await db.select(db.flashCards).get()).map((e) => e.toJson()).toList();
    data['scores'] = (await db.select(db.scores).get()).map((e) => e.toJson()).toList();
    data['habits'] = (await db.select(db.habits).get()).map((e) => e.toJson()).toList();
    data['habit_checks'] = (await db.select(db.habitChecks).get()).map((e) => e.toJson()).toList();
    data['simulation_results'] = (await db.select(db.simulationResults).get()).map((e) => e.toJson()).toList();
    data['card_reviews'] = (await db.select(db.cardReviews).get()).map((e) => e.toJson()).toList();
    data['exam_topics'] = (await db.select(db.examTopics).get()).map((e) => e.toJson()).toList();
    data['journal_entries'] = (await db.select(db.journalEntries).get()).map((e) => e.toJson()).toList();

    // Compact encoding: a backup is machine data, and indentation roughly
    // doubles the size of a large database.
    // A large backup is encoded off the UI thread so a 50 MB file does not
    // freeze a frame. jsonEncode is a pure top-level function.
    final jsonString = await compute(jsonEncode, data);
    return jsonString;
  }

  /// Exports all data to a JSON file. [stamp] records the backup time, which
  /// the automatic backup defers until its copy actually succeeded.
  Future<File> exportToJson({bool stamp = true}) async {
    final jsonString = await _buildJsonString();
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/lekas_backup_${DateTime.now().millisecondsSinceEpoch}.json');
    await file.writeAsString(jsonString);
    if (stamp) {
      // Remembered for the weekly summary card about the last backup.
      await db.into(db.settings).insertOnConflictUpdate(Setting(
        key: 'last_backup_at',
        value: '${DateTime.now().millisecondsSinceEpoch}',
      ));
    }
    return file;
  }

  /// The same backup, sealed with a password (PBKDF2 + AES-GCM) into a
  /// `.lekas` file. Safe to keep in a cloud folder.
  Future<File> exportEncryptedToJson(String password) async {
    final jsonString = await _buildJsonString();
    final sealed = BackupCrypto.encrypt(
      plain: utf8.encode(jsonString),
      password: password,
    );
    final dir = await getApplicationDocumentsDirectory();
    final file = File(
      '${dir.path}/lekas_backup_${DateTime.now().millisecondsSinceEpoch}.lekas',
    );
    await file.writeAsBytes(sealed);
    await db.into(db.settings).insertOnConflictUpdate(Setting(
      key: 'last_backup_at',
      value: '${DateTime.now().millisecondsSinceEpoch}',
    ));
    return file;
  }

  /// Imports a `.lekas` file by decrypting it to a temporary JSON file and
  /// running the same validated import as a plain backup.
  Future<Map<String, int>> importEncryptedFromJson(
    File file, {
    required String password,
    String mode = 'replace',
  }) async {
    // The same size guard as a plain backup, checked before the file is read
    // or decrypted: an envelope is never smaller than its plaintext.
    final size = await file.length();
    if (size > maxBackupBytes) {
      throw BackupFormatException(
        'Backup is larger than ${maxBackupBytes ~/ (1024 * 1024)} MB.',
      );
    }
    final bytes = await file.readAsBytes();
    // A wrong password throws BackupPasswordException, which the caller
    // shows as its own message.
    final plain = BackupCrypto.decrypt(envelope: bytes, password: password);
    final temp = File(
      '${Directory.systemTemp.path}/lekas_decrypted_'
      '${DateTime.now().microsecondsSinceEpoch}.json',
    );
    try {
      await temp.writeAsBytes(plain);
      return await importFromJson(temp, mode: mode);
    } finally {
      if (await temp.exists()) await temp.delete();
    }
  }

  /// Imports data from a JSON file. Mode is 'replace' or 'merge'.
  ///
  /// The whole file is decoded and type checked first, and the write runs
  /// in a single transaction, so a bad file leaves the current data alone.
  Future<Map<String, int>> importFromJson(File file, {String mode = 'replace'}) async {
    final size = await file.length();
    if (size > maxBackupBytes) {
      throw BackupFormatException(
        'Backup is larger than ${maxBackupBytes ~/ (1024 * 1024)} MB.',
      );
    }

    final Object? decoded;
    try {
      decoded = await compute(jsonDecode, await file.readAsString());
    } on FormatException catch (e) {
      throw BackupFormatException('Backup is not valid JSON: ${e.message}');
    } on FileSystemException {
      throw BackupFormatException('The backup file could not be read.');
    }
    if (decoded is! Map<String, dynamic>) {
      throw BackupFormatException('The backup root is not a JSON object.');
    }
    final data = decoded;

    final version = data['version'];
    if (version is! String || version.isEmpty) {
      throw BackupFormatException('The backup has no valid version field.');
    }

    // Decode every row before anything is deleted.
    final semesters = _decode<Semester>(data, 'semesters', Semester.fromJson);
    final spaces = _decode<Space>(data, 'spaces', Space.fromJson);
    final aliases = _decode<SpaceAliase>(data, 'space_aliases', SpaceAliase.fromJson);
    final spaceMeta = _decode<SpaceMetaData>(data, 'space_meta', SpaceMetaData.fromJson);
    final tasks = _decode<Task>(data, 'tasks', Task.fromJson);
    final subtasks = _decode<Subtask>(data, 'subtasks', Subtask.fromJson);
    final slots = _decode<ClassSlot>(data, 'class_slots', ClassSlot.fromJson);
    // A class slot only makes sense on one weekday of a real lesson hour;
    // an imported row outside that range made the schedule screen index
    // past the end of its weekday list and shifted the quiet hour window.
    slots.removeWhere((row) =>
        row.weekday < 1 ||
        row.weekday > 7 ||
        row.startMin < 0 ||
        row.endMin > 24 * 60 ||
        row.startMin >= row.endMin);
    final tags = _decode<Tag>(data, 'tags', Tag.fromJson);
    final taskTags = _decode<TaskTag>(data, 'task_tags', TaskTag.fromJson);
    final attachments = _decode<Attachment>(data, 'attachments', Attachment.fromJson);
    // A row only says where a file was; the attachment screen reads that
    // path and shares the file, so the import drops rows that point into
    // app private storage or claim to be links they are not.
    attachments.removeWhere((row) => !isSafeImportedAttachment(row));
    final reminders = _decode<Reminder>(data, 'reminders', Reminder.fromJson);
    final events = _decode<TaskEvent>(data, 'task_events', TaskEvent.fromJson);
    final sessions = _decode<FocusSession>(data, 'focus_sessions', FocusSession.fromJson);
    final templates = _decode<TaskTemplate>(data, 'task_templates', TaskTemplate.fromJson);
    final parserPrefs = _decode<ParserPref>(data, 'parser_prefs', ParserPref.fromJson);
    final settings = _decode<Setting>(data, 'settings', Setting.fromJson);
    final deps = _decode<TaskDep>(data, 'task_deps', TaskDep.fromJson);
    final exceptions = _decode<ClassException>(data, 'class_exceptions', ClassException.fromJson);
    final items = _decode<SpaceItem>(data, 'space_items', SpaceItem.fromJson);
    final quickLinks = _decode<QuickLink>(data, 'quick_links', QuickLink.fromJson);
    final classNotes = _decode<ClassNote>(data, 'class_notes', ClassNote.fromJson);
    final diagnostics = _decode<Diagnostic>(data, 'diagnostics', Diagnostic.fromJson);
    final grades = _decode<GradeComponent>(data, 'grade_components', GradeComponent.fromJson);
    final filters = _decode<SavedFilter>(data, 'saved_filters', SavedFilter.fromJson);
    final attendance = _decode<AttendanceData>(data, 'attendance', AttendanceData.fromJson);
    final flashCards = _decode<FlashCard>(data, 'flash_cards', FlashCard.fromJson);
    final scores = _decode<Score>(data, 'scores', Score.fromJson);
    final habits = _decode<Habit>(data, 'habits', Habit.fromJson);
    final habitChecks = _decode<HabitCheck>(data, 'habit_checks', HabitCheck.fromJson);
    final simulations =
        _decode<SimulationResult>(data, 'simulation_results', SimulationResult.fromJson);
    final cardReviews =
        _decode<CardReview>(data, 'card_reviews', CardReview.fromJson);
    final examTopics =
        _decode<ExamTopic>(data, 'exam_topics', ExamTopic.fromJson);
    final journalEntries =
        _decode<JournalEntry>(data, 'journal_entries', JournalEntry.fromJson);

    final stats = <String, int>{};
    void count(String key, List<dynamic> rows) {
      if (data.containsKey(key)) stats[key] = rows.length;
    }

    count('semesters', semesters);
    count('spaces', spaces);
    count('space_aliases', aliases);
    count('space_meta', spaceMeta);
    count('tasks', tasks);
    count('subtasks', subtasks);
    count('class_slots', slots);
    count('tags', tags);
    count('task_tags', taskTags);
    count('attachments', attachments);
    count('reminders', reminders);
    count('task_events', events);
    count('focus_sessions', sessions);
    count('task_templates', templates);
    count('parser_prefs', parserPrefs);
    count('settings', settings);
    count('task_deps', deps);
    count('class_exceptions', exceptions);
    count('space_items', items);
    count('quick_links', quickLinks);
    count('class_notes', classNotes);
    count('diagnostics', diagnostics);
    count('grade_components', grades);
    count('saved_filters', filters);
    count('attendance', attendance);
    count('flash_cards', flashCards);
    count('scores', scores);
    count('habits', habits);
    count('habit_checks', habitChecks);
    count('simulation_results', simulations);
    count('card_reviews', cardReviews);
    count('exam_topics', examTopics);
    count('journal_entries', journalEntries);

    // The lock lives on this device only. A backup from another phone would
    // otherwise enable it with a PIN the user may not know, so the current
    // values are kept and the file's are ignored.
    final localLock = <String, String?>{
      for (final row in await db.select(db.settings).get())
        if (_lockKeys.contains(row.key)) row.key: row.value,
    };

    // One journal entry per day: a file entry for a day that already has one
    // is dropped (the local day wins in a merge), so the day stays readable.
    final journalDates = <String>{
      if (mode != 'replace')
        for (final row in await db.select(db.journalEntries).get()) row.date,
    };
    final journalToWrite = <JournalEntry>[
      for (final entry in journalEntries)
        if (journalDates.add(entry.date)) entry,
    ];

    // In a merge, a tag with the same name but another id already exists.
    // The file's tag row is then ignored by the unique name, so its links
    // are remapped to the local id instead of dangling.
    var tagsToWrite = tags;
    var taskTagsToWrite = taskTags;
    if (mode != 'replace') {
      final localByName = {
        for (final tag in await db.select(db.tags).get()) tag.name: tag.id,
      };
      final remap = <String, String>{};
      tagsToWrite = <Tag>[];
      for (final tag in tags) {
        final localId = localByName[tag.name];
        if (localId != null && localId != tag.id) {
          remap[tag.id] = localId;
        } else {
          tagsToWrite.add(tag);
        }
      }
      if (remap.isNotEmpty) {
        taskTagsToWrite = [
          for (final link in taskTags)
            TaskTag(taskId: link.taskId, tagId: remap[link.tagId] ?? link.tagId),
        ];
      }
    }

    await db.transaction(() async {
      if (mode == 'replace') {
        // Children first: delete everything this app owns.
        await db.delete(db.journalEntries).go();
        await db.delete(db.examTopics).go();
        await db.delete(db.cardReviews).go();
        await db.delete(db.simulationResults).go();
        await db.delete(db.habitChecks).go();
        await db.delete(db.habits).go();
        await db.delete(db.scores).go();
        await db.delete(db.flashCards).go();
        await db.delete(db.savedFilters).go();
        await db.delete(db.attendance).go();
        await db.delete(db.gradeComponents).go();
        await db.delete(db.diagnostics).go();
        await db.delete(db.classNotes).go();
        await db.delete(db.quickLinks).go();
        await db.delete(db.spaceItems).go();
        await db.delete(db.classExceptions).go();
        await db.delete(db.taskDeps).go();
        await db.delete(db.settings).go();
        await db.delete(db.parserPrefs).go();
        await db.delete(db.taskTemplates).go();
        await db.delete(db.focusSessions).go();
        await db.delete(db.taskEvents).go();
        await db.delete(db.reminders).go();
        await db.delete(db.attachments).go();
        await db.delete(db.taskTags).go();
        await db.delete(db.tags).go();
        await db.delete(db.classSlots).go();
        await db.delete(db.subtasks).go();
        await db.delete(db.tasks).go();
        await db.delete(db.spaceMeta).go();
        await db.delete(db.spaceAliases).go();
        // Spaces reference the semesters, so spaces go first.
        await db.delete(db.spaces).go();
        await db.delete(db.semesters).go();
      }

      // One batched write per table: a large backup used to cost one
      // round trip per row. A merge never overwrites a local row: the
      // screen promises it does not lose what is already there.
      final writeMode = mode == 'replace'
          ? InsertMode.insertOrReplace
          : InsertMode.insertOrIgnore;
      await db.batch((batch) {
        batch.insertAll(db.semesters, semesters, mode: writeMode);
        batch.insertAll(db.spaces, spaces, mode: writeMode);
        batch.insertAll(db.flashCards, flashCards, mode: writeMode);
        batch.insertAll(db.scores, scores, mode: writeMode);
        batch.insertAll(db.habits, habits, mode: writeMode);
        batch.insertAll(db.habitChecks, habitChecks, mode: writeMode);
        batch.insertAll(db.simulationResults, simulations, mode: writeMode);
        batch.insertAll(db.cardReviews, cardReviews, mode: writeMode);
        batch.insertAll(db.examTopics, examTopics, mode: writeMode);
        batch.insertAll(db.journalEntries, journalToWrite, mode: writeMode);
        batch.insertAll(db.spaceAliases, aliases, mode: writeMode);
        batch.insertAll(db.spaceMeta, spaceMeta, mode: writeMode);
        batch.insertAll(db.tasks, tasks, mode: writeMode);
        batch.insertAll(db.subtasks, subtasks, mode: writeMode);
        batch.insertAll(db.classSlots, slots, mode: writeMode);
        batch.insertAll(db.tags, tagsToWrite, mode: writeMode);
        batch.insertAll(db.taskTags, taskTagsToWrite, mode: writeMode);
        batch.insertAll(db.attachments, attachments, mode: writeMode);
        batch.insertAll(db.reminders, reminders, mode: writeMode);
        batch.insertAll(db.taskEvents, events, mode: writeMode);
        batch.insertAll(db.focusSessions, sessions, mode: writeMode);
        batch.insertAll(db.taskTemplates, templates, mode: writeMode);
        batch.insertAll(db.parserPrefs, parserPrefs, mode: writeMode);
        batch.insertAll(
          db.settings,
          [
            for (final row in settings)
              if (!_lockKeys.contains(row.key) &&
                  row.key != kPendingRouteSettingKey)
                row,
          ],
          mode: writeMode,
        );
        batch.insertAll(db.taskDeps, deps, mode: writeMode);
        batch.insertAll(db.classExceptions, exceptions, mode: writeMode);
        batch.insertAll(db.spaceItems, items, mode: writeMode);
        batch.insertAll(db.quickLinks, quickLinks, mode: writeMode);
        batch.insertAll(db.classNotes, classNotes, mode: writeMode);
        batch.insertAll(db.diagnostics, diagnostics, mode: writeMode);
        batch.insertAll(db.gradeComponents, grades, mode: writeMode);
        batch.insertAll(db.savedFilters, filters, mode: writeMode);
        batch.insertAll(db.attendance, attendance, mode: writeMode);
      });
      if (mode == 'replace') {
        for (final entry in localLock.entries) {
          await db.into(db.settings).insertOnConflictUpdate(
                Setting(key: entry.key, value: entry.value),
              );
        }
      }
      // A backup written before schema 5 carries no semesters, and a replace
      // import wipes them: give the imported rows a home anyway, so no
      // space is left pointing at nothing.
      await _ensureSemesterConsistency();
    });

    return stats;
  }

  /// Repairs the semester structure after an import: an empty table gets a
  /// default active semester, one without an active flag gets its newest
  /// semester promoted, and spaces that point at nothing land in the
  /// fallback. Idempotent; a consistent backup is left untouched.
  Future<void> _ensureSemesterConsistency() async {
    final semesters = await db.select(db.semesters).get();
    final now = DateTime.now().millisecondsSinceEpoch;
    String? fallbackId;
    if (semesters.isEmpty) {
      fallbackId = const Uuid().v4();
      await db.into(db.semesters).insert(
            SemestersCompanion.insert(
              id: fallbackId,
              name: 'Semester 1',
              isActive: const Value(true),
              createdAt: now,
              updatedAt: now,
            ),
          );
    } else {
      // Exactly one active semester, and never an archived one. A merge
      // import used to leave two active rows, which made activeSemester()
      // throw on its single-row read.
      final open = semesters.where((s) => !s.archived).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      final actives = semesters.where((s) => s.isActive && !s.archived).toList();
      final fallback = actives.isNotEmpty
          ? actives.first
          : (open.isNotEmpty
              ? open.first
              : ([...semesters]
                  ..sort((a, b) => b.createdAt.compareTo(a.createdAt))).first);
      await (db.update(db.semesters)..where((t) => t.id.equals(fallback.id).not()))
          .write(const SemestersCompanion(isActive: Value(false)));
      await (db.update(db.semesters)..where((t) => t.id.equals(fallback.id)))
          .write(SemestersCompanion(
        isActive: const Value(true),
        // A database where every semester was archived still needs one to
        // hold new courses.
        archived: open.isEmpty ? const Value(false) : const Value.absent(),
      ));
      fallbackId = fallback.id;
    }
    final semesterIds =
        (await db.select(db.semesters).get()).map((s) => s.id).toList();
    await (db.update(db.spaces)
          ..where((t) =>
              t.semesterId.isNull() | t.semesterId.isNotIn(semesterIds)))
        .write(
      SpacesCompanion(
        semesterId: Value(fallbackId),
        updatedAt: Value(now),
      ),
    );
  }

  /// Reads one table out of a backup and checks every row, or throws
  /// [BackupFormatException] naming the table and the row at fault.
  List<D> _decode<D>(
    Map<String, dynamic> data,
    String key,
    D Function(Map<String, dynamic> json) fromJson,
  ) {
    final raw = data[key];
    if (raw == null) return <D>[];
    if (raw is! List) {
      throw BackupFormatException('Key "$key" must be a list of objects.');
    }

    final rows = <D>[];
    for (var i = 0; i < raw.length; i++) {
      final item = raw[i];
      if (item is! Map) {
        throw BackupFormatException('Row $i of "$key" is not a JSON object.');
      }
      final json = item.map((dynamic k, dynamic v) => MapEntry(k.toString(), v));
      // A backup written before a column existed has no key for it, and
      // fromJson would fail on a missing non-nullable field. Each entry
      // here is the value an old file implies.
      final defaults = _backupDefaults[key];
      if (defaults != null) {
        for (final entry in defaults.entries) {
          json.putIfAbsent(entry.key, () => entry.value);
        }
      }
      try {
        rows.add(fromJson(json));
      } catch (e) {
        throw BackupFormatException('Row $i of "$key" is not usable: $e');
      }
    }
    return rows;
  }

  /// Picks the folder used for automatic backups. On Android the SAF tree
  /// picker is used, because a raw path from the directory picker cannot be
  /// written to under scoped storage; other platforms fall back to a path.
  /// The fallback asks for a lifetime read+write grant so a picked folder
  /// stays writable after the process restarts, and maps picker failures
  /// to null like the primary path does.
  Future<String?> pickBackupFolder() async {
    final tree = await FilesChannel().pickTree();
    if (tree != null && tree.isNotEmpty) return tree;
    final Uri? uri;
    try {
      uri = await FilePicker.pickDirectory(
        androidOptions: const FilePickerAndroidOptions(
          safOptions: AndroidSAFOptions(
            grant: AndroidSAFGrant.lifetime,
            accessMode: AndroidSAFAccessMode.readWrite,
          ),
        ),
      );
    } on PlatformException {
      return null;
    }
    if (uri == null) return null;
    return uri.scheme == 'file' ? uri.toFilePath() : uri.toString();
  }

  /// Writes a copy of [source] into [folder], which is either a real path or
  /// a SAF tree uri, keeping the newest [keep] copies. Returns the display
  /// name of the written file, or null when the target refused it.
  Future<String?> writeBackupCopy(
    File source,
    String folder, {
    int keep = 5,
  }) async {
    if (!folder.startsWith('content://')) {
      final target = await copyBackupTo(source, folder, keep: keep);
      return target.path.split(RegExp(r'[\\/]')).last;
    }
    // Scoped storage only allows writes through the tree uri the user
    // granted, so the copy goes through the native SAF channel.
    final files = FilesChannel();
    final name = 'lekas_backup_${DateTime.now().millisecondsSinceEpoch}.json';
    final written = await files.importFile(folder, const [], name, source.path);
    if (!written) return null;
    final entries = await files.listFolder(folder, const []);
    final copies = entries
        .where((entry) =>
            !entry.isDirectory &&
            entry.name.startsWith('lekas_backup_') &&
            entry.name.endsWith('.json'))
        .toList()
      ..sort((a, b) => b.name.compareTo(a.name));
    for (final old in copies.skip(keep)) {
      await files.deleteEntry(folder, const [], old.name);
    }
    return name;
  }

  /// Settings key of the folder automatic backups are copied to.
  static const String autoBackupFolderKey = 'backup_folder';

  /// Copies [source] into [folder] as a dated backup, keeping only the
  /// newest [keep] copies. Pure file work, so it is testable without a
  /// platform directory picker.
  Future<File> copyBackupTo(
    File source,
    String folder, {
    int keep = 5,
  }) async {
    final dir = Directory(folder);
    await dir.create(recursive: true);
    final stamp = DateTime.now()
        .toIso8601String()
        .replaceAll(':', '-')
        .split('.')
        .first;
    final target = File('${dir.path}/lekas_backup_$stamp.json');
    await source.copy(target.path);

    // Rotate: only the newest few copies stay, so the folder never grows
    // without bound.
    final copies = (await dir
            .list()
            .where((entry) =>
                entry is File &&
                entry.path
                    .split(RegExp(r'[\\/]'))
                    .last
                    .startsWith('lekas_backup_') &&
                entry.path.endsWith('.json'))
            .toList())
      ..sort((a, b) => b.path.compareTo(a.path));
    for (final old in copies.skip(keep)) {
      try {
        await old.delete();
      } catch (_) {
        // A file locked by the system stays; the next run retries.
      }
    }
    return target;
  }

  /// Runs the daily automatic backup when a folder was chosen and the last
  /// one is a day old. Returns the written file, or null when nothing ran.
  Future<String?> autoBackupIfDue({
    DateTime? now,
    Future<File> Function()? export,
  }) async {
    final settings = await db.select(db.settings).get();
    String? folder;
    String? lastAt;
    for (final row in settings) {
      if (row.key == autoBackupFolderKey) folder = row.value;
      if (row.key == 'last_backup_at') lastAt = row.value;
    }
    if (folder == null || folder.isEmpty) return null;
    final moment = now ?? DateTime.now();
    final last = int.tryParse(lastAt ?? '');
    if (last != null &&
        moment.millisecondsSinceEpoch - last <
            const Duration(hours: 24).inMilliseconds) {
      return null;
    }
    final staging = export == null;
    final source = await (export ?? () => exportToJson(stamp: false))();
    final written = await writeBackupCopy(source, folder);
    if (written == null) {
      // The folder refused it (permission gone, disk full): keep the stamp
      // where it was so the next launch retries.
      throw FileSystemException('The backup folder refused the copy', folder);
    }
    // The stamp only moves once the copy is really in the folder, so a failed
    // copy is retried on the next launch instead of waiting a day.
    await db.into(db.settings).insertOnConflictUpdate(Setting(
      key: 'last_backup_at',
      value: '${moment.millisecondsSinceEpoch}',
    ));
    // The export was only staging for the copy; without this every daily
    // run left a second full plaintext backup in the app storage forever.
    if (staging) {
      try {
        await source.delete();
      } catch (_) {
        // Kept if the system still holds it; it is a usable backup anyway.
      }
    }
    return written;
  }
}
