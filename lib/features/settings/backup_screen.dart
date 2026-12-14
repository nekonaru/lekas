import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../data/backup_crypto.dart';
import '../../data/backup_service.dart';
import '../../data/providers.dart';
import '../../domain/markdown_export.dart';
import '../../domain/study_package.dart';
import '../../l10n/app_localizations.dart';

class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  bool _isExporting = false;
  bool _isImporting = false;

  /// Warns that a restore replaces every row, before the file is imported.
  Future<bool?> _confirmReplace() {
    final l10n = AppLocalizations.of(context)!;
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.importBackup),
        content: Text(l10n.replaceAllWarning),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.importFileLabel),
          ),
        ],
      ),
    );
  }

  /// Asks for a password, twice when [confirm] is set. Null on cancel.
  Future<String?> _askPassword({required bool confirm}) async {
    final l10n = AppLocalizations.of(context)!;
    final first = TextEditingController();
    final second = TextEditingController();
    final password = await showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          final mismatch =
              confirm && second.text.isNotEmpty && first.text != second.text;
          final valid = first.text.isNotEmpty &&
              (!confirm || (second.text.isNotEmpty && !mismatch));
          return AlertDialog(
            title: Text(l10n.encryptedPasswordTitle),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: first,
                  autofocus: true,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: l10n.encryptedPasswordLabel,
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (_) => setDialogState(() {}),
                ),
                if (confirm) ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: second,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: l10n.encryptedPasswordConfirm,
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (_) => setDialogState(() {}),
                  ),
                ],
                if (mismatch) ...[
                  const SizedBox(height: 8),
                  Text(
                    l10n.passwordMismatch,
                    style: TextStyle(
                      color: Theme.of(dialogContext).colorScheme.error,
                    ),
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                onPressed: valid
                    ? () => Navigator.pop(dialogContext, first.text)
                    : null,
                child: Text(confirm ? l10n.save : l10n.unlockLabel),
              ),
            ],
          );
        },
      ),
    );
    first.dispose();
    second.dispose();
    return password;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final backup = ref.watch(backupServiceProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.backupTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            title: Text(l10n.exportBackup),
            trailing: _isExporting
                ? const CircularProgressIndicator()
                : const Icon(Icons.file_download),
            onTap: _isExporting
                ? null
                : () async {
                    final messenger = ScaffoldMessenger.of(context);
                    setState(() => _isExporting = true);
                    try {
                      final file = await backup.exportToJson();
                      messenger.showSnackBar(
                        SnackBar(content: Text(l10n.exportedTo(file.path))),
                      );
                    } catch (e) {
                      messenger.showSnackBar(
                        SnackBar(content: Text(l10n.exportFailed)),
                      );
                    } finally {
                      if (mounted) setState(() => _isExporting = false);
                    }
                  },
          ),
          ListTile(
            title: Text(l10n.importBackup),
            trailing: _isImporting
                ? const CircularProgressIndicator()
                : const Icon(Icons.file_upload),
            onTap: _isImporting
                ? null
                : () async {
                    final messenger = ScaffoldMessenger.of(context);
                    setState(() => _isImporting = true);
                    try {
                      final result = await FilePicker.platform.pickFiles(
                        type: FileType.any,
                        allowedExtensions: ['json'],
                      );
                      if (result != null && result.files.single.path != null) {
                        if (!mounted) return;
                        // A plain import replaces everything: say so before
                        // the data is gone.
                        final go = await _confirmReplace();
                        if (go != true || !mounted) return;
                        final file = File(result.files.single.path!);
                        final stats = await backup.importFromJson(file);
                        final tasks =
                            int.tryParse('${stats['tasks']}') ?? 0;
                        messenger.showSnackBar(
                          SnackBar(content: Text(l10n.importedTasks(tasks))),
                        );
                      }
                    } catch (e) {
                      // The service validates before it deletes anything,
                      // so the current data is still here after this.
                      messenger.showSnackBar(
                        SnackBar(content: Text(l10n.importFailed)),
                      );
                    } finally {
                      if (mounted) setState(() => _isImporting = false);
                    }
                  },
          ),
          ListTile(
            title: Text(l10n.studyPackageExport),
            subtitle: Text(l10n.studyPackageHint),
            trailing: const Icon(Icons.school_outlined),
            onTap: () async {
              final messenger = ScaffoldMessenger.of(context);
              try {
                final file = await buildStudyPackage(
                  ref.read(appDatabaseProvider),
                );
                await SharePlus.instance.share(
                  ShareParams(
                    files: [XFile(file.path)],
                    subject: l10n.studyPackageExport,
                  ),
                );
              } catch (_) {
                messenger.showSnackBar(
                  SnackBar(content: Text(l10n.exportFailed)),
                );
              }
            },
          ),
          ListTile(
            title: Text(l10n.markdownExport),
            subtitle: Text(l10n.markdownExportHint),
            trailing: const Icon(Icons.article_outlined),
            onTap: () async {
              final messenger = ScaffoldMessenger.of(context);
              try {
                final spaces =
                    await ref.read(spaceRepositoryProvider).getSpaces();
                final names = {for (final space in spaces) space.id: space.name};
                final tasks = await ref
                    .read(taskRepositoryProvider)
                    .getTasks(includeInbox: true);
                final cards =
                    await ref.read(flashcardRepositoryProvider).allCards();
                // Readable Markdown instead of a locked database dump.
                final markdown =
                    '${tasksToMarkdown(tasks, spaceNames: names)}\n\n'
                    '${cardsToMarkdown(cards, spaceNames: names)}';
                final dir = await getApplicationDocumentsDirectory();
                final file = File(
                  '${dir.path}/lekas-export-'
                  '${DateTime.now().millisecondsSinceEpoch}.md',
                );
                await file.writeAsString(markdown);
                await SharePlus.instance.share(
                  ShareParams(
                    files: [XFile(file.path)],
                    subject: l10n.markdownExport,
                  ),
                );
              } catch (_) {
                messenger.showSnackBar(
                  SnackBar(content: Text(l10n.exportFailed)),
                );
              }
            },
          ),
          ListTile(
            title: Text(l10n.encryptedBackup),
            subtitle: Text(l10n.encryptedBackupHint),
            trailing: const Icon(Icons.lock_outline),
            onTap: () async {
              final messenger = ScaffoldMessenger.of(context);
              final password = await _askPassword(confirm: true);
              if (password == null) return;
              try {
                final file = await backup.exportEncryptedToJson(password);
                await SharePlus.instance.share(
                  ShareParams(
                    files: [XFile(file.path)],
                    subject: l10n.encryptedBackup,
                  ),
                );
              } catch (_) {
                messenger.showSnackBar(
                  SnackBar(content: Text(l10n.exportFailed)),
                );
              }
            },
          ),
          ListTile(
            title: Text(l10n.encryptedImport),
            subtitle: Text(l10n.encryptedImportHint),
            trailing: const Icon(Icons.lock_open_outlined),
            onTap: () async {
              final messenger = ScaffoldMessenger.of(context);
              final result = await FilePicker.platform.pickFiles(
                type: FileType.any,
                allowedExtensions: ['lekas'],
              );
              final path = result?.files.singleOrNull?.path;
              if (path == null || !mounted) return;
              final go = await _confirmReplace();
              if (go != true || !mounted) return;
              final password = await _askPassword(confirm: false);
              if (password == null) return;
              try {
                final stats = await backup.importEncryptedFromJson(
                  File(path),
                  password: password,
                );
                final tasks = int.tryParse('${stats['tasks']}') ?? 0;
                messenger.showSnackBar(
                  SnackBar(content: Text(l10n.importedTasks(tasks))),
                );
              } on BackupPasswordException {
                messenger.showSnackBar(
                  SnackBar(content: Text(l10n.wrongPassword)),
                );
              } catch (_) {
                messenger.showSnackBar(
                  SnackBar(content: Text(l10n.importFailed)),
                );
              }
            },
          ),
          const Divider(),
          ListTile(
            title: Text(l10n.autoBackupFolder),
            subtitle: Text(l10n.autoBackupFolderHint),
            trailing: const Icon(Icons.folder),
            onTap: () async {
              final messenger = ScaffoldMessenger.of(context);
              final folder = await ref.read(backupServiceProvider).pickBackupFolder();
              if (folder == null) return;
              // Remembered so the daily automatic backup knows where to go.
              await ref
                  .read(settingsRepositoryProvider)
                  .set(BackupService.autoBackupFolderKey, folder);
              // A SAF tree uri is long; the last segment is what the user
              // recognises.
              final label = folder.startsWith('content://')
                  ? Uri.decodeComponent(folder.split('/').last)
                  : folder;
              messenger.showSnackBar(
                SnackBar(content: Text(l10n.folderPicked(label))),
              );
            },
          ),
        ],
      ),
    );
  }
}
