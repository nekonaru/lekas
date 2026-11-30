/// Energy levels for tasks and the Today suggestion rule. Pure.
library;

import '../data/database.dart' show Task;

const List<String> kEnergyLevels = ['light', 'medium', 'heavy'];

/// A suggested task for the current hour: light work late in the day,
/// heavy work in the morning. Falls back to the first non-done task.
Task? suggestByEnergy(Iterable<Task> tasks, DateTime now) {
  final open = tasks.where((task) => task.status != 'done').toList();
  if (open.isEmpty) return null;
  final wanted = now.hour >= 17
      ? 'light'
      : now.hour < 10
          ? 'heavy'
          : 'medium';
  final ranked = [...open]
    ..sort((a, b) {
      final scoreA = _score(a.energy ?? 'medium', wanted);
      final scoreB = _score(b.energy ?? 'medium', wanted);
      if (scoreA != scoreB) return scoreB.compareTo(scoreA);
      final da = a.deadline ?? kNoDeadline;
      final db = b.deadline ?? kNoDeadline;
      return da.compareTo(db);
    });
  return ranked.first;
}

const int kNoDeadline = 9223372036854775807;

int _score(String energy, String wanted) {
  if (energy == wanted) return 2;
  if (energy == 'medium' || wanted == 'medium') return 1;
  return 0;
}
