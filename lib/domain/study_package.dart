/// Study package export. Builds one compact JSON file with the data a
/// learner actually studies: tasks, subtasks, flashcards, habits, scores,
/// class slots and simulation history. Unlike a full backup this cannot be
/// imported to replace the database, so it is safe to share with a friend.
library;

import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../data/database.dart';

Future<File> buildStudyPackage(AppDatabase db) async {
  // Each list is already a live row set; the counts below are what the
  // caller reports after sharing.
  final tasks = await db.select(db.tasks).get();
  final subtasks = await db.select(db.subtasks).get();
  final cards = await db.select(db.flashCards).get();
  final habits = await db.select(db.habits).get();
  final checks = await db.select(db.habitChecks).get();
  final scores = await db.select(db.scores).get();
  final slots = await db.select(db.classSlots).get();
  final simulations = await db.select(db.simulationResults).get();

  final data = <String, dynamic>{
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

  final dir = await getApplicationDocumentsDirectory();
  final file = File(
    '${dir.path}/lekas-study-${DateTime.now().millisecondsSinceEpoch}.json',
  );
  await file.writeAsString(jsonEncode(data));
  return file;
}
