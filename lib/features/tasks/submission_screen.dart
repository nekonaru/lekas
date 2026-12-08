import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';

class SubmissionScreen extends ConsumerStatefulWidget {
  const SubmissionScreen({super.key, required this.taskId});

  final String taskId;

  @override
  ConsumerState<SubmissionScreen> createState() => _SubmissionScreenState();
}

class _SubmissionScreenState extends ConsumerState<SubmissionScreen> {
  String? _submitMethod;
  final _submitTargetController = TextEditingController();
  final _filenamePatternController = TextEditingController();

  Task? _task;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// Reads the task once and seeds the fields from it. A future created in
  /// build used to re-query on every dropdown change, and the form never
  /// showed the saved values it was editing.
  Future<void> _load() async {
    Task? task;
    try {
      task = await ref.read(taskRepositoryProvider).getTask(widget.taskId);
    } catch (_) {
      task = null;
    }
    if (!mounted) return;
    // A stored value the dropdown does not know (an old or imported row)
    // would trip its assert, so unknown methods seed as empty.
    const knownMethods = {'email', 'lms', 'paper', 'drive', 'other'};
    final method = task?.submitMethod;
    setState(() {
      _task = task;
      _submitMethod = knownMethods.contains(method) ? method : null;
      _submitTargetController.text = task?.submitTarget ?? '';
      _filenamePatternController.text = task?.filenamePattern ?? '';
      _loading = false;
    });
  }

  @override
  void dispose() {
    _submitTargetController.dispose();
    _filenamePatternController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    final task = _task;
    if (task == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.submissionMethodTitle)),
        body: Center(child: Text(l10n.recordNotFound)),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.submissionMethodTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<String>(
            initialValue: _submitMethod,
            decoration: InputDecoration(labelText: l10n.submissionMethodLabel),
            items: [
              const DropdownMenuItem(value: 'email', child: Text('Email')),
              const DropdownMenuItem(value: 'lms', child: Text('LMS / Classroom')),
              DropdownMenuItem(value: 'paper', child: Text(l10n.submitMethodPaper)),
              const DropdownMenuItem(value: 'drive', child: Text('Google Drive')),
              DropdownMenuItem(value: 'other', child: Text(l10n.othersLabel)),
            ],
            onChanged: (v) => setState(() => _submitMethod = v),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _submitTargetController,
            decoration: InputDecoration(labelText: l10n.submitTargetLabel),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _filenamePatternController,
            decoration: InputDecoration(
              labelText: l10n.filenamePatternLabel,
              hintText: '{nim}_{nama}_{matkul}_{judul}',
            ),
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
                            submitMethod: Value(_submitMethod),
                            submitTarget: Value(
                              _submitTargetController.text.isEmpty
                                  ? null
                                  : _submitTargetController.text,
                            ),
                            filenamePattern: Value(
                              _filenamePatternController.text.isEmpty
                                  ? null
                                  : _filenamePatternController.text,
                            ),
                            updatedAt: DateTime.now().millisecondsSinceEpoch,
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
