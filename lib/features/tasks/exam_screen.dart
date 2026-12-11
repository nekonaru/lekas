import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../data/providers.dart';
import '../../data/models.dart';
import '../../core/date_util.dart';
import '../../core/design_tokens.dart';
import '../../domain/exam_coverage.dart';
import '../../l10n/app_localizations.dart';

class ExamScreen extends ConsumerStatefulWidget {
  final String spaceId;
  const ExamScreen({super.key, required this.spaceId});

  @override
  ConsumerState<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends ConsumerState<ExamScreen> {
  late Future<(List<Task>, List<FlashCard>, Map<String, List<ExamTopic>>)>
      _dataFuture;
  bool _planning = false;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  /// Reads the three sources once. Called again after a plan, a topic or a
  /// delete changed the data.
  void _reload() {
    _dataFuture = () async {
      final tasks = await ref
          .read(taskRepositoryProvider)
          .getTasks(spaceId: widget.spaceId);
      final cards = await ref
          .read(flashcardRepositoryProvider)
          .cardsOf(widget.spaceId);
      final topics =
          await ref.read(examTopicRepositoryProvider).getAllTopics();
      return (tasks, cards, topics);
    }();
  }

  /// Adds one topic to an exam from a short dialog.
  Future<void> _addTopic(Task exam, int sortOrder) async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController();
    final title = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.addExamTopic),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(hintText: l10n.examTopicHint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    controller.dispose();
    final trimmed = title?.trim() ?? '';
    if (trimmed.isEmpty || !mounted) return;
    await ref
        .read(examTopicRepositoryProvider)
        .addTopic(exam.id, trimmed, sortOrder: sortOrder);
    if (mounted) setState(_reload);
  }

  Future<void> _createPlan(Task exam) async {
    if (_planning) return;
    _planning = true;
    final l10n = AppLocalizations.of(context)!;
    final deadline = exam.deadline == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(exam.deadline!);
    if (deadline == null) {
      _planning = false;
      return;
    }
    final now = DateTime.now();
    final repo = ref.read(taskRepositoryProvider);
    final planTitle = l10n.examPlanTask(exam.title);
    var created = 0;
    try {
      // A second tap must not stack another plan on top of the first.
      final alreadyPlanned = {
        for (final task in await repo.getTasks(includeInbox: true))
          if (task.sourceText == 'lekas:exam-plan' &&
              task.title == planTitle &&
              task.deadline != null)
            task.deadline!,
      };
      // Evenly spread review days, more for a long runway, never on the
      // exam day itself.
      for (final day in studyPlanDates(now: now, deadline: deadline)) {
        final due = DateTime(
          day.year,
          day.month,
          day.day,
          deadline.hour,
          deadline.minute,
        );
        if (!due.isAfter(now)) continue;
        if (alreadyPlanned.contains(due.millisecondsSinceEpoch)) continue;
        final stamp = now.millisecondsSinceEpoch;
        await repo.insertTask(Task(
              id: const Uuid().v4(),
              spaceId: exam.spaceId,
              title: planTitle,
              priority: 1,
              status: 'todo',
              isGroup: false,
              pinned: false,
              inbox: false,
              deadline: due.millisecondsSinceEpoch,
              sourceText: 'lekas:exam-plan',
              createdAt: stamp,
              updatedAt: stamp,
            ));
        created += 1;
      }
    } finally {
      // A failed write must never leave the button dead.
      _planning = false;
    }
    if (!mounted) return;
    // The plan tasks are new rows: the coverage meter and the card refresh.
    setState(_reload);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.examPlanCreated(created))),
    );
  }

  /// The checklist of one exam: checked topics feed the coverage meter, and
  /// a topic is added or removed without leaving the card.
  Widget _topicsSection(Task exam, List<ExamTopic> topics) {
    final l10n = AppLocalizations.of(context)!;
    final repo = ref.read(examTopicRepositoryProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 8, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final topic in topics)
            Row(
              children: [
                Checkbox(
                  value: topic.done,
                  onChanged: (value) async {
                    await repo.toggleTopic(topic.id, value ?? false);
                    if (mounted) setState(_reload);
                  },
                ),
                Expanded(
                  child: Text(
                    topic.title,
                    style: topic.done
                        ? const TextStyle(decoration: TextDecoration.lineThrough)
                        : null,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  tooltip: l10n.deleteLabel,
                  onPressed: () async {
                    await repo.deleteTopic(topic.id);
                    if (mounted) setState(_reload);
                  },
                ),
              ],
            ),
          TextButton.icon(
            onPressed: () => _addTopic(exam, topics.length),
            icon: const Icon(Icons.add, size: 18),
            label: Text(l10n.addExamTopic),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.examStudyMaterialsTitle)),
      body: FutureBuilder<
          (List<Task>, List<FlashCard>, Map<String, List<ExamTopic>>)>(
        future: _dataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final allTasks = snapshot.data?.$1 ?? const <Task>[];
          final cards = snapshot.data?.$2 ?? const <FlashCard>[];
          final topicsByExam = snapshot.data?.$3 ?? const <String, List<ExamTopic>>{};
          final exams = allTasks.where((t) =>
              t.type == 'quiz' || t.type == 'midterm' || t.type == 'final').toList();

          if (exams.isEmpty) {
            return Center(child: Text(l10n.noExamsYet));
          }

          // One clock read for the whole list: per-row DateTime.now() can
          // make two rows disagree within one frame.
          final now = DateTime.now();
          return ListView.builder(
            itemCount: exams.length,
            itemBuilder: (context, index) {
              final exam = exams[index];
              final deadline = exam.deadline != null
                  ? DateTime.fromMillisecondsSinceEpoch(exam.deadline!)
                  : null;
              final daysLeft = deadline?.difference(now).inDays;
              // Coverage is per exam: its own topics and the review tasks
              // generated from it, not every exam's in the space.
              final planTitle = l10n.examPlanTask(exam.title);
              final coverage = buildExamCoverage(
                tasks: [
                  for (final task in allTasks)
                    if (task.sourceText == 'lekas:exam-plan' &&
                        task.title == planTitle)
                      (
                        id: task.id,
                        status: task.status,
                        sourceText: task.sourceText,
                      ),
                ],
                cards: [
                  for (final card in cards)
                    (repetitions: card.repetitions, lapses: card.lapses),
                ],
                topics: [
                  for (final topic in topicsByExam[exam.id] ?? const <ExamTopic>[])
                    (done: topic.done),
                ],
              );

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                ListTile(
                  title: Text(exam.title),
                  subtitle: Text(
                    '${deadline != null
                        ? '${DateUtil.formatDate(deadline, locale)}\n${l10n.daysRemaining(daysLeft!)}'
                        : l10n.examNoDeadline}\n'
                    '${l10n.examCoverage(coverage.percent)}',
                  ),
                  trailing: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        exam.type == 'quiz'
                            ? l10n.quizLabel
                            : exam.type == 'midterm'
                                ? l10n.midtermLabel
                                : l10n.finalExamLabel,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      if (daysLeft != null && daysLeft < 14)
                        Icon(
                          Icons.warning,
                          color: AppSemantic.warning(
                            Theme.of(context).brightness == Brightness.dark,
                          ),
                        ),
                      IconButton(
                        icon: const Icon(Icons.event_available_outlined),
                        tooltip: l10n.examPlanAction,
                        onPressed: () => _createPlan(exam),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: LinearProgressIndicator(
                    value: coverage.percent / 100,
                  ),
                ),
                _topicsSection(exam, topicsByExam[exam.id] ?? const []),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
