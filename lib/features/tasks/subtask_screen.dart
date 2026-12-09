import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../data/models.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';

class SubtaskScreen extends ConsumerStatefulWidget {
  final String taskId;
  const SubtaskScreen({super.key, required this.taskId});

  @override
  ConsumerState<SubtaskScreen> createState() => _SubtaskScreenState();
}

class _SubtaskScreenState extends ConsumerState<SubtaskScreen> {
  /// One stream shared by the list and the add button, so the two do not
  /// open two database watches.
  late final Stream<List<Subtask>> _subtasks =
      ref.read(subtaskRepositoryProvider).watchSubtasks(widget.taskId);

  /// Asks for a title, then appends the subtask.
  Future<void> _add(int nextOrder) async {
    final l10n = AppLocalizations.of(context)!;
    final repo = ref.read(subtaskRepositoryProvider);
    final controller = TextEditingController();
    final title = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.addSubtaskTitle),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(hintText: l10n.subtaskTitleHint),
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
    await repo.insertSubtask(
      Subtask(
        id: const Uuid().v4(),
        taskId: widget.taskId,
        title: trimmed,
        done: false,
        sortOrder: nextOrder,
        updatedAt: DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }

  Future<void> _edit(Subtask subtask) async {
    final l10n = AppLocalizations.of(context)!;
    final repo = ref.read(subtaskRepositoryProvider);
    final controller = TextEditingController(text: subtask.title);
    final title = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.editSubtaskTitle),
        content: TextField(controller: controller, autofocus: true),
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
    await repo.updateSubtask(
      subtask.copyWith(
        title: trimmed,
        updatedAt: DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final repo = ref.watch(subtaskRepositoryProvider);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.subtasksTitle)),
      // A stream, not a future: a toggle, edit or delete refreshes the list
      // without a second query, and a drag writes the order it shows.
      body: StreamBuilder<List<Subtask>>(
        stream: _subtasks,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final subtasks = snapshot.data ?? const <Subtask>[];
          if (subtasks.isEmpty) {
            return Center(child: Text(l10n.noSubtasksYet));
          }
          return ReorderableListView.builder(
            itemCount: subtasks.length,
            onReorderItem: (oldIndex, newIndex) async {
              final reordered = [...subtasks];
              final moved = reordered.removeAt(oldIndex);
              reordered.insert(newIndex, moved);
              await repo.reorderSubtasks(reordered);
            },
            itemBuilder: (context, index) {
              final subtask = subtasks[index];
              return CheckboxListTile(
                key: ValueKey('subtask:${subtask.id}'),
                title: Text(subtask.title),
                value: subtask.done,
                onChanged: (v) => repo.toggleSubtask(subtask.id, v ?? false),
                secondary: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: l10n.editLabel,
                      icon: const Icon(Icons.edit, size: 20),
                      onPressed: () => _edit(subtask),
                    ),
                    IconButton(
                      tooltip: l10n.deleteLabel,
                      icon: Icon(Icons.delete, size: 20, color: colors.error),
                      onPressed: () => repo.deleteSubtask(subtask.id),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: StreamBuilder<List<Subtask>>(
        stream: _subtasks,
        builder: (context, snapshot) => FloatingActionButton.extended(
          onPressed: () => _add(snapshot.data?.length ?? 0),
          icon: const Icon(Icons.add),
          label: Text(l10n.addLabel),
        ),
      ),
    );
  }
}
