/// Grade point average (IPK) math. Pure.
///
/// The numeric final grade of a course (0 to 100) is converted to the
/// Indonesian 4.0 scale, then weighted by SKS. Courses without a final grade
/// are excluded from the projection instead of counting as zero.
library;

typedef GpaCourse = ({int sks, double? finalGrade});

/// Numeric grade to grade point on the 4.0 scale.
double gradePoint(num grade) {
  if (grade >= 85) return 4.0;
  if (grade >= 80) return 3.5;
  if (grade >= 75) return 3.0;
  if (grade >= 70) return 2.5;
  if (grade >= 65) return 2.0;
  if (grade >= 60) return 1.5;
  if (grade >= 55) return 1.0;
  return 0.0;
}

/// SKS weighted average, or null when no course has a grade yet.
double? weightedGpa(Iterable<GpaCourse> courses) {
  var points = 0.0;
  var credits = 0;
  for (final course in courses) {
    final grade = course.finalGrade;
    if (grade == null || course.sks <= 0) continue;
    points += gradePoint(grade) * course.sks;
    credits += course.sks;
  }
  if (credits == 0) return null;
  return points / credits;
}

class GpaProgress {
  const GpaProgress(this.current, this.target);

  final double current;
  final double target;

  /// How far the current GPA is towards the target, as a whole percent.
  int get percent {
    if (target <= 0) return 0;
    return ((current / target) * 100).round().clamp(0, 100);
  }

  bool get reached => current >= target;
}

GpaProgress gpaProgress({
  required double current,
  required double target,
}) =>
    GpaProgress(current, target);
