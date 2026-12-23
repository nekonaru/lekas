import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/components/undo_snackbar.dart';
import '../../core/date_util.dart';
import '../../core/design_tokens.dart';
import '../../core/theme.dart';
import '../../data/providers.dart';
import '../../data/models.dart';
import '../../domain/focus.dart';
import '../../l10n/app_localizations.dart';
import 'attachment_screen.dart';
import 'deadline_history_screen.dart';
import 'dependensi_tugas_screen.dart';
import 'submission_screen.dart';
import 'subtask_screen.dart';
import 'task_form_sheet.dart';
import 'target_pribadi_screen.dart';

class TaskDetailScreen extends ConsumerStatefulWidget {
  final String taskId;
  const TaskDetailScreen({super.key, required this.taskId});

  @override
  ConsumerState<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends ConsumerState<TaskDetailScreen> {
  late Future<Task> _task;
  late Future<List<Subtask>> _subtasks;
  late Future<List<Tag>> _tags;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  /// Re-reads the three sources. Kept in fields: a future created inside
  /// build restarts on every setState and flashes the spinner.
  void _reload() {
    final repo = ref.read(taskRepositoryProvider);
    _task = repo.getTask(widget.taskId);
    _subtasks = ref.read(subtaskRepositoryProvider).getSubtasks(widget.taskId);
    _tags = ref.read(tagRepositoryProvider).tagsForTask(widget.taskId);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final repo = ref.watch(taskRepositoryProvider);
    final subtaskRepo = ref.watch(subtaskRepositoryProvider);

    return FutureBuilder<Task>(
      future: _task,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final task = snapshot.data;
        if (task == null) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.tasksMenuLabel)),
            body: Center(child: Text(l10n.recordNotFound)),
          );
        }

        return FutureBuilder<List<Subtask>>(
          future: _subtasks,
          builder: (context, subtaskSnapshot) {
            if (subtaskSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final subtasks = subtaskSnapshot.data ?? [];
            final doneCount = subtasks.where((s) => s.done).length;

            return Scaffold(
              appBar: AppBar(title: Text(task.title)),
              // A Column of cards, subtasks and list tiles overflowed on any
              // short screen (landscape, split screen, large fonts): the
              // content has to be able to scroll.
              body: ListView(
                children: [
                  // The identity panel: a tinted header that gathers the
                  // title, the state badges and the two facts a student
                  // checks first (deadline, estimate) before the tools.
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Theme.of(context)
                                .colorScheme
                                .primaryContainer
                                .withValues(alpha: 0.55),
                            Theme.of(context)
                                .colorScheme
                                .secondaryContainer
                                .withValues(alpha: 0.35),
                          ],
                        ),
                        borderRadius: AppRadius.cardGeometry,
                        border: Border.all(
                          color: Theme.of(context)
                              .colorScheme
                              .outlineVariant
                              .withValues(alpha: 0.5),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Hero(
                            tag: 'task-title:${task.id}',
                            child: Material(
                              type: MaterialType.transparency,
                              child: Text(
                                task.title,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall,
                              ),
                            ),
                          ),
                          if (task.notes != null && task.notes!.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              task.notes!,
                              style: TextStyle(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                                height: 1.4,
                              ),
                            ),
                          ],
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              _badge(task.type ?? '-'),
                              _badge(
                                l10n.priorityBadgeLabel(_priorityLabel(task.priority)),
                                tint: _priorityTint(task.priority),
                              ),
                              _badge(_statusLabel(task.status), tint: _statusTint(task.status)),
                            ],
                          ),
                          if (task.deadline != null) ...[
                            const SizedBox(height: 12),
                            _factRow(
                              Icons.access_time_rounded,
                              l10n.deadlineAtLabel(
                                DateUtil.formatDateTime(
                                  DateTime.fromMillisecondsSinceEpoch(task.deadline!),
                                  locale,
                                ),
                              ),
                            ),
                          ],
                          if (task.estimateMinutes != null) ...[
                            const SizedBox(height: 6),
                            _factRow(
                              Icons.timer_outlined,
                              l10n.estimateMinutesLabel(task.estimateMinutes!),
                            ),
                          ],
                          FutureBuilder<List<Tag>>(
                            future: _tags,
                            builder: (context, tagSnapshot) {
                              final tags = tagSnapshot.data ?? const <Tag>[];
                              if (tags.isEmpty) return const SizedBox.shrink();
                              return Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: Wrap(
                                  spacing: 8,
                                  runSpacing: 4,
                                  children: [
                                    for (final tag in tags)
                                      Chip(
                                        label: Text('#${tag.name}'),
                                        visualDensity: VisualDensity.compact,
                                      ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (subtasks.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      child: Row(
                        children: [
                          Text(
                            l10n.subtaskProgressLabel(doneCount, subtasks.length),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: () => _addSubtask(
                              context,
                              task.id,
                              subtasks.length,
                            ),
                            child: Text(l10n.addLabel),
                          ),
                        ],
                      ),
                    ),
                    LinearProgressIndicator(
                      value: subtasks.isEmpty ? 0 : doneCount / subtasks.length,
                    ),
                    ...subtasks.map((subtask) {
                      return CheckboxListTile(
                        title: Text(subtask.title),
                        value: subtask.done,
                        onChanged: (v) async {
                          await subtaskRepo.toggleSubtask(subtask.id, v ?? false);
                          if (mounted) setState(_reload);
                        },
                        secondary: const Icon(Icons.check_box),
                      );
                    }),
                  ],
                  const Divider(),
                  ListTile(
                    title: Text(l10n.deadlineHistoryTitle),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DeadlineHistoryScreen(taskId: task.id),
                        ),
                      );
                    },
                  ),
                  ListTile(
                    title: Text(l10n.submissionMethodTitle),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SubmissionScreen(taskId: task.id),
                        ),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.check_box_outlined),
                    title: Text(l10n.subtasksTitle),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SubtaskScreen(taskId: task.id),
                        ),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.attach_file),
                    title: Text(l10n.attachmentsTitle),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AttachmentScreen(taskId: task.id),
                        ),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.link),
                    title: Text(l10n.taskDependenciesTitle),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              DependensiTugasScreen(taskId: task.id),
                        ),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.flag_outlined),
                    title: Text(l10n.personalTargetTitle),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => TargetPribadiScreen(taskId: task.id),
                        ),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.copy),
                    title: Text(l10n.duplicateTask),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _duplicate(task),
                  ),
                  ListTile(
                    leading: const Icon(Icons.save_alt),
                    title: Text(l10n.saveAsTemplate),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _saveAsTemplate(task, subtasks),
                  ),
                  if (task.repeatKind != null && task.deadline != null)
                    ListTile(
                      leading: const Icon(Icons.skip_next_outlined),
                      title: Text(l10n.skipOccurrence),
                      subtitle: Text(l10n.skipOccurrenceHint),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        final skipped = await repo.skipOccurrence(task.id);
                        if (!mounted) return;
                        if (skipped) {
                          setState(_reload);
                        } else {
                          messenger.showSnackBar(
                            SnackBar(content: Text(l10n.saveFailed)),
                          );
                        }
                      },
                    ),
                  SwitchListTile(
                    secondary: const Icon(Icons.push_pin),
                    title: Text(l10n.pinTaskLabel),
                    value: task.pinned,
                    onChanged: (value) async {
                      await repo.setPinned(task.id, value);
                      if (mounted) setState(_reload);
                    },
                  ),
                  SwitchListTile(
                    secondary: const Icon(Icons.star_outline),
                    title: Text(l10n.todayFocusTitle),
                    value: isFocusOnDay(task.focusDate, DateTime.now()),
                    onChanged: (value) async {
                      await repo.setFocusDate(
                        task.id,
                        value ? startOfDayMs(DateTime.now()) : null,
                      );
                      if (mounted) setState(_reload);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.label_outline),
                    title: Text(l10n.tagsLabel),
                    subtitle: Text(l10n.tagsHint),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _editTags(task),
                  ),
                  ListTile(
                    title: Text(l10n.editTask),
                    trailing: const Icon(Icons.edit),
                    onTap: () async {
                      await showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        builder: (_) => TaskFormSheet(task: task),
                      );
                      // The sheet saves through its own repository; reload
                      // so the detail header and badges show the new values.
                      if (mounted) setState(_reload);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.delete_outline, color: Colors.red),
                    title: Text(l10n.deleteLabel),
                    onTap: () => _deleteTask(task),
                  ),
                ],
              ),
              floatingActionButton: Container(
                decoration: BoxDecoration(
                  gradient: AppTheme.brandGradient,
                  borderRadius: AppRadius.mediumGeometry,
                  boxShadow: AppShadows.floating(Theme.of(context).brightness),
                ),
                child: FloatingActionButton(
                  backgroundColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  highlightElevation: 0,
                  onPressed: () async {
                    // markDone always writes status "done", so the restore
                    // icon has to ask for the reopen explicitly. The write is
                    // awaited before leaving, so a failure never looks saved.
                    if (task.status == 'done') {
                      await repo.reopenTask(widget.taskId);
                    } else {
                      await repo.markDone(widget.taskId,
                          completedAt: DateTime.now().millisecondsSinceEpoch);
                    }
                    if (context.mounted) Navigator.pop(context);
                  },
                  tooltip: task.status == 'done'
                      ? l10n.reopenTooltip
                      : l10n.markDoneTooltip,
                  child: Icon(
                    task.status == 'done' ? Icons.restore : Icons.check,
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _badge(String text, {Color? tint}) {
    final colors = Theme.of(context).colorScheme;
    final accent = tint ?? colors.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: tint == null
            ? colors.surfaceContainerHighest
            : tint.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: tint == null ? colors.onSurfaceVariant : accent,
        ),
      ),
    );
  }

  /// One icon and label line of the header panel.
  Widget _factRow(IconData icon, String label) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 16, color: colors.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: colors.onSurface,
            ),
          ),
        ),
      ],
    );
  }

  Color _priorityTint(int priority) {
    switch (priority) {
      case 0:
        return const Color(0xFF10B981);
      case 2:
        return const Color(0xFFEF4444);
      default:
        return const Color(0xFFF59E0B);
    }
  }

  Color _statusTint(String status) {
    final colors = Theme.of(context).colorScheme;
    switch (status) {
      case 'done':
        return const Color(0xFF10B981);
      case 'doing':
        return colors.primary;
      case 'revision':
        return const Color(0xFFF59E0B);
      default:
        return colors.onSurfaceVariant;
    }
  }

  String _priorityLabel(int priority) {
    final l10n = AppLocalizations.of(context)!;
    switch (priority) {
      case 0: return l10n.priorityLow;
      case 1: return l10n.priorityMedium;
      case 2: return l10n.priorityHigh;
      default: return l10n.priorityMedium;
    }
  }

  String _statusLabel(String status) {
    final l10n = AppLocalizations.of(context)!;
    switch (status) {
      case 'todo': return l10n.statusTodo;
      case 'doing': return l10n.statusDoing;
      case 'revision': return l10n.statusRevision;
      case 'done': return l10n.done;
      default: return l10n.statusTodo;
    }
  }

  /// Delete the task to the trash, then pop: the undo banner is shown on
  /// the messenger captured before the pop, so it survives navigation.
  Future<void> _deleteTask(Task task) async {
    final l10n = AppLocalizations.of(context)!;
    final repo = ref.read(taskRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    await repo.softDeleteTask(task.id);
    if (!mounted) return;
    Navigator.pop(context);
    UndoSnackbar.showOnMessenger(
      messenger,
      l10n.undo,
      l10n.taskDeletedUndo,
      () async {
        await repo.restoreTask(task.id);
      },
    );
  }

  /// Design section 5.9: duplicating a weekly lab report takes one tap.
  Future<void> _duplicate(Task task) async {
    final copy =
        await ref.read(taskRepositoryProvider).duplicateTask(task.id);
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.duplicatedToast)));
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => TaskDetailScreen(taskId: copy.id)),
    );
  }

  /// Design section 5.9: keep the shape of this task, name and subtasks,
  /// so the next weekly report starts pre filled.
  Future<void> _saveAsTemplate(Task task, List<Subtask> subtasks) async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController(text: task.title);
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.saveAsTemplate),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(labelText: l10n.templateNameLabel),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    final name = controller.text;
    controller.dispose();
    if (saved != true || name.isEmpty || !mounted) return;
    await ref.read(taskTemplateRepositoryProvider).saveFromTask(
          task,
          name,
          [for (final subtask in subtasks) subtask.title],
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.templateSavedToast)));
  }

  /// Design section 5.9: free tags, edited as a comma separated list.
  Future<void> _editTags(Task task) async {
    final repo = ref.read(tagRepositoryProvider);
    final current = await repo.tagsForTask(task.id);
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController(
      text: current.map((tag) => tag.name).join(', '),
    );
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.editTagsTitle),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(hintText: l10n.tagsHint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    final names = [
      for (final part in controller.text.split(',')) part.trim(),
    ];
    controller.dispose();
    if (saved != true || !mounted) return;
    await repo.setTaskTags(task.id, names);
    if (mounted) setState(_reload);
  }

  Future<void> _addSubtask(BuildContext context, String taskId, int nextOrder) async {
    final controller = TextEditingController();
    final l10n = AppLocalizations.of(context)!;
    // A second tap before the dialog closes would insert the subtask twice.
    var saving = false;
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.addSubtaskTitle),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(hintText: l10n.subtaskTitleHint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () async {
              if (saving) return;
              if (controller.text.isEmpty) return;
              saving = true;
              final navigator = Navigator.of(context);
              await ref.read(subtaskRepositoryProvider).insertSubtask(Subtask(
                id: const Uuid().v4(),
                taskId: taskId,
                title: controller.text,
                done: false,
                sortOrder: nextOrder,
                updatedAt: DateTime.now().millisecondsSinceEpoch,
              ));
              navigator.pop();
              if (mounted) setState(_reload);
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    controller.dispose();
  }
}
