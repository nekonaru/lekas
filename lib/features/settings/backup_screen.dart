import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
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
                await Share.shareXFiles(
                  [XFile(file.path)],
                  subject: l10n.studyPackageExport,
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
                await Share.shareXFiles(
                  [XFile(file.path)],
                  subject: l10n.markdownExport,
                );
              } catch (_) {
                messenger.showSnackBar(
                  SnackBar(content: Text(l10n.exportFailed)),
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
              messenger.showSnackBar(
                SnackBar(content: Text(l10n.folderPicked(folder))),
              );
            },
          ),
        ],
      ),
    );
  }
}
