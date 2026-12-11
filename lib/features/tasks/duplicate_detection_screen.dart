import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/providers.dart';
import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import 'task_detail_screen.dart';

/// Lowercased title with punctuation removed, used to spot lookalikes.
String _normalizeTitle(String value) =>
    value.toLowerCase().replaceAll(RegExp(r'[^\w\s]'), '').trim();

class DuplicateDetectionScreen extends ConsumerStatefulWidget {
  const DuplicateDetectionScreen({super.key});

  @override
  ConsumerState<DuplicateDetectionScreen> createState() =>
      _DuplicateDetectionScreenState();
}

class _DuplicateDetectionScreenState
    extends ConsumerState<DuplicateDetectionScreen> {
  late Future<List<Task>> _tasks;
  bool _merging = false;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  /// One read per visit, refreshed after a merge.
  void _reload() {
    _tasks = ref.read(taskRepositoryProvider).getTasks(includeInbox: false);
  }

  /// Folds every twin into [task] after a confirmation: the children move
  /// over and the merged rows go to the trash, where they can be restored.
  Future<void> _merge(Task task, List<Task> matches, BuildContext sheet) async {
    if (_merging) return;
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.mergeDuplicatesTitle),
        content: Text(l10n.mergeDuplicatesBody(matches.length)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.mergeDuplicatesAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    _merging = true;
    try {
      await ref.read(taskRepositoryProvider).mergeTasks(
            survivorId: task.id,
            mergedIds: matches.map((match) => match.id),
          );
    } finally {
      _merging = false;
    }
    if (!mounted) return;
    if (sheet.mounted) Navigator.pop(sheet);
    setState(_reload);
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.mergedDuplicatesToast(matches.length))),
    );
  }

  /// Shows every other task whose normalized title matches, or says that
  /// this task has no twin yet (design section 7.9).
  void _showDuplicates(Task task, List<Task> tasks) {
    final l10n = AppLocalizations.of(context)!;
    final needle = _normalizeTitle(task.title);
    final matches = tasks
        .where((other) =>
            other.id != task.id && _normalizeTitle(other.title) == needle)
        .toList();

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(task.title),
        content: matches.isEmpty
            ? Text(l10n.noDuplicateFound)
            : SizedBox(
                width: double.maxFinite,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: matches.length,
                  itemBuilder: (context, index) {
                    final match = matches[index];
                    return ListTile(
                      title: Text(match.title),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.pop(dialogContext);
                        Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                TaskDetailScreen(taskId: match.id),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
        actions: [
          if (matches.isNotEmpty)
            FilledButton.icon(
              onPressed: () => _merge(task, matches, dialogContext),
              icon: const Icon(Icons.merge_type),
              label: Text(l10n.mergeDuplicatesAction),
            ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.cancel),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.duplicateDetectionTitle)),
      body: FutureBuilder<List<Task>>(
        future: _tasks,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final tasks = snapshot.data ?? [];
          return ListView.builder(
            itemCount: tasks.length,
            itemBuilder: (context, index) {
              final task = tasks[index];
              return ListTile(
                title: Text(task.title),
                subtitle: Text(l10n.duplicateDetectionItemSubtitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showDuplicates(task, tasks),
              );
            },
          );
        },
      ),
    );
  }
}
