/// Exam study coverage. Pure.
///
/// An exam is a task typed quiz, midterm or final. Its study plan is made of
/// generated preparation tasks and the review work of a deck's flashcards.
/// This module turns those inputs into a simple percentage so the exam
/// screen can show what has been touched and what is still waiting.
library;

/// Review dates between [now] and [deadline], spread evenly and always
/// before the exam day, oldest first. At most one per day; a short runway
/// yields fewer sessions rather than duplicates.
List<DateTime> studyPlanDates({
  required DateTime now,
  required DateTime deadline,
  int sessions = 3,
}) {
  final start = DateTime(now.year, now.month, now.day);
  final examDay = DateTime(deadline.year, deadline.month, deadline.day);
  final days = examDay.difference(start).inDays;
  if (days <= 0) return const [];
  final count = sessions.clamp(1, days);
  final result = <DateTime>{};
  for (var i = count; i >= 1; i--) {
    // Never the exam day itself: the last useful review is the day before.
    final offset = (days * i / (count + 1)).round().clamp(0, days - 1);
    result.add(start.add(Duration(days: offset)));
  }
  return result.toList()..sort();
}

typedef CoverageTask = ({String id, String status, String? sourceText});
typedef CoverageCard = ({int repetitions, int lapses});
typedef CoverageTopic = ({bool done});

class ExamCoverage {
  const ExamCoverage({
    required this.topicsTotal,
    required this.topicsDone,
    required this.cardsTotal,
    required this.cardsReviewed,
  });

  final int topicsTotal;
  final int topicsDone;
  final int cardsTotal;
  final int cardsReviewed;

  /// Whole percent of known work that has been touched. An exam with no
  /// plan and no cards reports zero rather than dividing by zero.
  int get percent {
    final total = topicsTotal + cardsTotal;
    if (total == 0) return 0;
    final done = topicsDone + cardsReviewed;
    return ((done / total) * 100).round().clamp(0, 100);
  }

  bool get isEmpty => topicsTotal == 0 && cardsTotal == 0;
}

/// Study tasks are the ones the exam screen generated, recognised by their
/// `lekas:exam-plan` source.
bool isStudyPlanTask(CoverageTask task) =>
    task.sourceText == 'lekas:exam-plan';

ExamCoverage buildExamCoverage({
  required Iterable<CoverageTask> tasks,
  required Iterable<CoverageCard> cards,
  Iterable<CoverageTopic> topics = const [],
}) {
  final plan = tasks.where(isStudyPlanTask).toList();
  final topicList = topics.toList();
  final reviewed = cards.where((card) => card.repetitions > 0).length;
  return ExamCoverage(
    topicsTotal: plan.length + topicList.length,
    topicsDone: plan.where((task) => task.status == 'done').length +
        topicList.where((topic) => topic.done).length,
    cardsTotal: cards.length,
    cardsReviewed: reviewed,
  );
}
