/// Grade math for the school (SMA) grade book. Pure functions, testable
/// without a database.
library;

import 'csv.dart';

class ScoreLike {
  const ScoreLike({required this.label, required this.value});

  /// The free-form label, e.g. "Harian 1", "UTS", "UAS".
  final String label;

  /// 0 to 100, Indonesian school convention.
  final int value;
}

/// The class-average rule for one subject:
///
/// 1. Scores are first averaged per label (a subject may carry several
///    Ulangan Harian rows; they count as one component).
/// 2. Labels that match a grade component contribute with its weight.
/// 3. If no scored label carries an explicit weight, the result is the
///    plain mean of the per-label means.
///
/// Weights are renormalized over the labels that actually have scores, so
/// a missing component never drags the average down to zero. Returns null
/// when there is nothing to average.
double? averageScore(
  Iterable<ScoreLike> scores,
  Map<String, double> weightsByLabel,
) {
  final perLabel = <String, List<int>>{};
  for (final score in scores) {
    final key = score.label.trim().toLowerCase();
    if (key.isEmpty) continue;
    (perLabel[key] ??= []).add(score.value.clamp(0, 100));
  }
  if (perLabel.isEmpty) return null;

  final labelMeans = <String, double>{
    for (final entry in perLabel.entries)
      entry.key: entry.value.reduce((a, b) => a + b) / entry.value.length,
  };

  double weightOf(String label) {
    final weight = weightsByLabel[label];
    return (weight != null && weight > 0) ? weight : 0;
  }

  final weighted = labelMeans.entries.where((e) => weightOf(e.key) > 0);
  if (weighted.isEmpty) {
    final values = labelMeans.values;
    return values.reduce((a, b) => a + b) / values.length;
  }

  var numerator = 0.0;
  var denominator = 0.0;
  for (final entry in weighted) {
    final weight = weightOf(entry.key);
    numerator += entry.value * weight;
    denominator += weight;
  }
  return numerator / denominator;
}

/// The KKM check used by the grade book and the report card.
bool meetsKkm(double average, int kkm) => average >= kkm;

/// What a subject needs on its remaining components to reach a target.
class GradeProjection {
  const GradeProjection({
    required this.current,
    required this.needed,
    required this.remainingWeight,
    required this.totalWeight,
  });

  /// Weighted average of the graded components, 0 to 100.
  final double current;

  /// Average needed on the remaining weight, null when nothing is left.
  final double? needed;

  final double remainingWeight;
  final double totalWeight;

  /// Even a perfect 100 on the rest cannot reach the target.
  bool get impossible => needed != null && needed! > 100;

  /// The target is already secured even with zeros on the rest.
  bool get reached => needed != null && needed! <= 0;
}

/// Projects the score still needed on the ungraded components.
///
/// Uses the same per-label means and weights as [averageScore], then solves
/// `(earned + x * remaining) / total = target`. Weights of components with
/// no score yet are the remaining weight. Returns a null [needed] when every
/// weighted component is graded, or when no component carries a weight.
GradeProjection projectFinalGrade({
  required Iterable<ScoreLike> scores,
  required Map<String, double> weightsByLabel,
  required double target,
}) {
  final perLabel = <String, List<int>>{};
  for (final score in scores) {
    final key = score.label.trim().toLowerCase();
    if (key.isEmpty) continue;
    (perLabel[key] ??= []).add(score.value.clamp(0, 100));
  }
  final means = <String, double>{
    for (final entry in perLabel.entries)
      entry.key: entry.value.reduce((a, b) => a + b) / entry.value.length,
  };

  double weightOf(String label) {
    final weight = weightsByLabel[label];
    return (weight != null && weight > 0) ? weight : 0;
  }

  final totalWeight = weightsByLabel.values
      .where((weight) => weight > 0)
      .fold<double>(0, (sum, weight) => sum + weight);
  var earned = 0.0;
  var gradedWeight = 0.0;
  for (final entry in means.entries) {
    final weight = weightOf(entry.key);
    if (weight <= 0) continue;
    earned += entry.value * weight;
    gradedWeight += weight;
  }
  final current = gradedWeight <= 0 ? 0.0 : earned / gradedWeight;
  final remaining = totalWeight - gradedWeight;
  if (totalWeight <= 0 || remaining <= 0) {
    return GradeProjection(
      current: current,
      needed: null,
      remainingWeight: 0,
      totalWeight: totalWeight,
    );
  }
  final needed = (target * totalWeight - earned) / remaining;
  return GradeProjection(
    current: current,
    needed: needed,
    remainingWeight: remaining,
    totalWeight: totalWeight,
  );
}

/// One score row read from a CSV import.
typedef ImportedScore = ({
  String label,
  int value,
  String? note,
  DateTime? takenAt,
});

/// Reads the grade book CSV, the same header its export writes: `label`
/// and `value` are required, `note` and `date` optional. Rows without a
/// label or with an unreadable value are skipped, and values are clamped to
/// 0 to 100 like a typed score.
List<ImportedScore> parseScoreCsv(String content) {
  final rows = parseCsv(content);
  if (rows.isEmpty) return const [];
  final header = rows.first
      .map((cell) => cell.trim().toLowerCase())
      .toList();
  final labelCol = header.indexOf('label');
  final valueCol = header.indexOf('value');
  if (labelCol < 0 || valueCol < 0) return const [];
  final noteCol = header.indexOf('note');
  final dateCol = header.indexOf('date');
  final result = <ImportedScore>[];
  for (final row in rows.skip(1)) {
    final label = labelCol < row.length ? row[labelCol].trim() : '';
    final value =
        valueCol < row.length ? int.tryParse(row[valueCol].trim()) : null;
    if (label.isEmpty || value == null) continue;
    final note =
        noteCol >= 0 && noteCol < row.length ? row[noteCol].trim() : '';
    final date = dateCol >= 0 && dateCol < row.length
        ? DateTime.tryParse(row[dateCol].trim())
        : null;
    result.add((
      label: label,
      value: value.clamp(0, 100),
      note: note.isEmpty ? null : note,
      takenAt: date,
    ));
  }
  return result;
}
