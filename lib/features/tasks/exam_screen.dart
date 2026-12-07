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
  late Future<(List<Task>, List<FlashCard>)> _dataFuture;
  bool _planning = false;

  @override
  void initState() {
    super.initState();
    _dataFuture = () async {
      final tasks = await ref
          .read(taskRepositoryProvider)
          .getTasks(spaceId: widget.spaceId);
      final cards = await ref
          .read(flashcardRepositoryProvider)
          .cardsOf(widget.spaceId);
      return (tasks, cards);
    }();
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
    var created = 0;
    for (final lead in [7, 3, 1]) {
      final due = deadline.subtract(Duration(days: lead));
      if (!due.isAfter(now)) continue;
      final stamp = now.millisecondsSinceEpoch;
      await ref.read(taskRepositoryProvider).insertTask(Task(
            id: const Uuid().v4(),
            spaceId: exam.spaceId,
            title: l10n.examPlanTask(exam.title),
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
    _planning = false;
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.examPlanCreated(created))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.examStudyMaterialsTitle)),
      body: FutureBuilder<(List<Task>, List<FlashCard>)>(
        future: _dataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final allTasks = snapshot.data?.$1 ?? const <Task>[];
          final cards = snapshot.data?.$2 ?? const <FlashCard>[];
          final exams = allTasks.where((t) =>
              t.type == 'quiz' || t.type == 'midterm' || t.type == 'final').toList();

          if (exams.isEmpty) {
            return Center(child: Text(l10n.noExamsYet));
          }

          final coverage = buildExamCoverage(
            tasks: [
              for (final task in allTasks)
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
          );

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
