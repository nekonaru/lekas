import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';

class TargetPribadiScreen extends ConsumerStatefulWidget {
  const TargetPribadiScreen({super.key, required this.taskId});

  final String taskId;

  @override
  ConsumerState<TargetPribadiScreen> createState() =>
      _TargetPribadiScreenState();
}

class _TargetPribadiScreenState extends ConsumerState<TargetPribadiScreen> {
  DateTime? _targetAt;
  Task? _task;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// Seeds the date from the task. Without this the screen showed "not set"
  /// for a saved target and saving could clear it.
  Future<void> _load() async {
    Task? task;
    try {
      task = await ref.read(taskRepositoryProvider).getTask(widget.taskId);
    } catch (_) {
      task = null;
    }
    if (!mounted) return;
    setState(() {
      _task = task;
      _targetAt = task?.targetAt == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(task!.targetAt!);
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    final task = _task;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.personalTargetTitle)),
      body: task == null
          ? Center(child: Text(l10n.recordNotFound))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(task.title,
                    style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 24),
                ListTile(
                  title: Text(l10n.targetCompletionDate),
                  subtitle: Text(_targetAt != null
                      ? '${_targetAt!.day}/${_targetAt!.month}/${_targetAt!.year}'
                      : l10n.notSetYet),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      firstDate: DateTime.now(),
                      lastDate: task.deadline != null
                          ? DateTime.fromMillisecondsSinceEpoch(task.deadline!)
                          : DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      if (!mounted) return;
                      setState(() => _targetAt = date);
                    }
                  },
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(l10n.cancel),
                    ),
                    const Spacer(),
                    ElevatedButton(
                      onPressed: () async {
                        final navigator = Navigator.of(context);
                        final messenger = ScaffoldMessenger.of(context);
                        try {
                          await ref.read(taskRepositoryProvider).updateTask(
                                task.copyWith(
                                  targetAt: Value(
                                      _targetAt?.millisecondsSinceEpoch),
                                  updatedAt:
                                      DateTime.now().millisecondsSinceEpoch,
                                ),
                              );
                        } catch (_) {
                          messenger.showSnackBar(
                            SnackBar(content: Text(l10n.saveFailed)),
                          );
                          return;
                        }
                        navigator.pop();
                      },
                      child: Text(l10n.save),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}
