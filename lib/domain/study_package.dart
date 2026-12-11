/// Study package export. Builds one compact JSON file with the data a
/// learner actually studies: tasks, subtasks, flashcards, habits, scores,
/// class slots and simulation history. Unlike a full backup this cannot be
/// imported to replace the database, so it is safe to share with a friend.
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show compute;
import 'package:path_provider/path_provider.dart';

import '../data/database.dart';

Future<File> buildStudyPackage(AppDatabase db) async {
  // One transaction: the tables are read together, so a write in between
  // cannot produce a package that mixes two states.
  final data = await db.transaction(() async {
    // Only live rows: a trashed task or card stays on this phone, it does
    // not travel in a file meant to be shared.
    final tasks =
        await (db.select(db.tasks)..where((t) => t.deletedAt.isNull())).get();
    final taskIds = {for (final task in tasks) task.id};
    // A subtask follows its task: a trashed task's subtasks are not exported.
    final subtasks = (await (db.select(db.subtasks)
              ..where((t) => t.deletedAt.isNull()))
            .get())
        .where((subtask) => taskIds.contains(subtask.taskId))
        .toList();
    final cards = await (db.select(db.flashCards)
          ..where((t) => t.deletedAt.isNull()))
        .get();
    final habits =
        await (db.select(db.habits)..where((t) => t.deletedAt.isNull())).get();
    final habitIds = {for (final habit in habits) habit.id};
    final checks = (await db.select(db.habitChecks).get())
        .where((check) => habitIds.contains(check.habitId))
        .toList();
    final scores = await db.select(db.scores).get();
    final slots = await (db.select(db.classSlots)
          ..where((t) => t.deletedAt.isNull()))
        .get();
    final simulations = await db.select(db.simulationResults).get();

    return <String, dynamic>{
      'kind': 'lekas-study-package',
      'version': 1,
      'exportedAt': DateTime.now().millisecondsSinceEpoch,
      'counts': {
        'tasks': tasks.length,
        'cards': cards.length,
        'scores': scores.length,
        'simulations': simulations.length,
      },
      'tasks': tasks.map((row) => row.toJson()).toList(),
      'subtasks': subtasks.map((row) => row.toJson()).toList(),
      'flashCards': cards.map((row) => row.toJson()).toList(),
      'habits': habits.map((row) => row.toJson()).toList(),
      'habitChecks': checks.map((row) => row.toJson()).toList(),
      'scores': scores.map((row) => row.toJson()).toList(),
      'classSlots': slots.map((row) => row.toJson()).toList(),
      'simulations': simulations.map((row) => row.toJson()).toList(),
    };
  });

  final dir = await getApplicationDocumentsDirectory();
  final file = File(
    '${dir.path}/lekas-study-${DateTime.now().millisecondsSinceEpoch}.json',
  );
  // Off the UI thread, like the backup export: a package can hold thousands
  // of rows.
  await file.writeAsString(await compute(jsonEncode, data));
  return file;
}
