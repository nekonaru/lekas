import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/components/undo_snackbar.dart';
import '../../data/providers.dart';
import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../tasks/attendance_screen.dart';
import '../study/buku_nilai_screen.dart';
import '../tasks/catatan_pertemuan_screen.dart';
import '../tasks/daftar_bawaan_screen.dart';
import '../files/files_screen.dart';
import '../tasks/kontak_kelas_screen.dart';
import '../tasks/prediksi_nilai_screen.dart';
import '../tasks/tasks_screen.dart';
import '../tasks/weight_component_screen.dart';
import 'class_schedule_screen.dart';
import 'space_form_dialog.dart';

class SpaceDetailScreen extends ConsumerStatefulWidget {
  final String spaceId;
  const SpaceDetailScreen({super.key, required this.spaceId});

  @override
  ConsumerState<SpaceDetailScreen> createState() => _SpaceDetailScreenState();
}

class _SpaceDetailScreenState extends ConsumerState<SpaceDetailScreen> {
  late Future<({Space? space, String? classYear})> _data;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  /// One read per visit instead of one per rebuild. Refreshed when a pushed
  /// screen comes back, so an edit is still visible at once.
  void _reload() {
    _data = _load();
  }

  // The class year lives in meta; fetch it alongside the space row.
  // A missing row should show the not-found state, not crash the tab.
  Future<({Space? space, String? classYear})> _load() async {
    final repo = ref.read(spaceRepositoryProvider);
    Space? space;
    try {
      space = await repo.getSpace(widget.spaceId);
    } on StateError {
      space = null;
    }
    final classYear =
        space == null ? null : await repo.getMeta(widget.spaceId, 'class_year');
    return (space: space, classYear: classYear);
  }

  Future<void> _push(Widget screen) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => screen),
    );
    if (mounted) setState(_reload);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return FutureBuilder<({Space? space, String? classYear})>(
      future: _data,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final space = snapshot.data?.space;
        final classYear = snapshot.data?.classYear;
        if (space == null) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.spacesTitle)),
            body: Center(child: Text(l10n.recordNotFound)),
          );
        }
        // Courses keep the grade tooling; free categories do not.
        final isCourse = space.semesterId != null || space.kind == 'course';
        return Scaffold(
          appBar: AppBar(title: Text(space.name)),
          body: ListView(
            children: [
              Card(
                margin: const EdgeInsets.all(16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        space.name,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      if (space.code != null)
                        Text(l10n.spaceCodeValue(space.code!)),
                      if (space.level == 'college' || space.level == 'school')
                        Text(l10n.spaceLevelValue(
                            space.level == 'school'
                                ? l10n.school
                                : l10n.college)),
                      if (classYear != null)
                        Text(l10n.classYearValue(classYear)),
                      if (space.period != null)
                        Text(l10n.spacePeriodValue(space.period!)),
                      if (space.sks != null)
                        Text(l10n.spaceSksValue('${space.sks}')),
                      if (space.targetGrade != null)
                        Text(l10n.spaceTargetGradeValue('${space.targetGrade}')),
                    ],
                  ),
                ),
              ),
              ListTile(
                title: Text(l10n.classScheduleTitle),
                leading: const Icon(Icons.schedule),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ClassScheduleScreen(spaceId: space.id),
                    ),
                  );
                },
              ),
              ListTile(
                title: Text(l10n.tasksMenuLabel),
                leading: const Icon(Icons.task),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _push(const TasksScreen()),
              ),
              ListTile(
                title: Text(l10n.attendanceTitle),
                leading: const Icon(Icons.check_circle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _push(AttendanceScreen(spaceId: space.id)),
              ),
              if (isCourse) ...[
                ListTile(
                  title: Text(l10n.componentWeightLabel),
                  leading: const Icon(Icons.percent),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _push(WeightComponentScreen(
                      spaceId: space.id, spaceName: space.name)),
                ),
                ListTile(
                  title: Text(l10n.gradePredictionTitle),
                  leading: const Icon(Icons.grade_outlined),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _push(PrediksiNilaiScreen(spaceId: space.id)),
                ),
              ],
              if (isCourse)
                ListTile(
                  title: Text(l10n.gradeBookTitle),
                  leading: const Icon(Icons.grading_outlined),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _push(BukuNilaiScreen(
                      spaceId: space.id, spaceName: space.name)),
                ),
              ListTile(
                title: Text(l10n.meetingNotesTitle),
                leading: const Icon(Icons.note),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _push(CatatanPertemuanScreen(spaceId: space.id)),
              ),
              ListTile(
                title: Text(l10n.classContactsLinksTitle),
                leading: const Icon(Icons.contact_phone),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _push(KontakKelasScreen(spaceId: space.id)),
              ),
              ListTile(
                title: Text(l10n.defaultChecklistShort),
                leading: const Icon(Icons.inventory),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _push(DaftarBawaanScreen(
                  spaceId: space.id,
                  spaceName: space.name,
                )),
              ),
              ListTile(
                title: Text(l10n.filesLabel),
                subtitle: Text(l10n.filesOpenInFileManager),
                leading: const Icon(Icons.folder_open),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _push(FilesScreen(
                  spaceId: space.id,
                  spaceName: space.name,
                )),
              ),
              const Divider(),
              ListTile(
                title: Text(l10n.editSpaceTitle),
                leading: const Icon(Icons.edit_outlined),
                trailing: const Icon(Icons.edit),
                onTap: () async {
                  await showSpaceFormDialog(context, ref, existing: space);
                  if (mounted) setState(() {});
                },
              ),
              ListTile(
                title: Text(l10n.archiveLabel),
                leading: const Icon(Icons.archive_outlined),
                trailing: const Icon(Icons.archive),
                onTap: () => _archive(space),
              ),
              ListTile(
                title: Text(l10n.deleteSpaceTitle),
                leading:
                    Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.error),
                onTap: () => _delete(space),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Archive hides the space from the list; the undo brings it back. The
  /// messenger is captured before popping so the banner survives.
  Future<void> _archive(Space space) async {
    final l10n = AppLocalizations.of(context)!;
    final repo = ref.read(spaceRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    await repo.archiveSpace(space.id);
    if (!mounted) return;
    Navigator.pop(context);
    UndoSnackbar.showOnMessenger(
      messenger,
      l10n.undo,
      l10n.spacesArchivedUndo(1),
      () async {
        final current = await repo.getSpace(space.id);
        await repo.updateSpace(current.copyWith(
          archived: false,
          updatedAt: DateTime.now().millisecondsSinceEpoch,
        ));
      },
    );
  }

  /// Delete asks first, then the row is gone in one transaction: its
  /// schedule, attendance, notes, grades and checklist children are
  /// removed, and its tasks land in the inbox.
  Future<void> _delete(Space space) async {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteSpaceTitle),
        content: Text(l10n.deleteSpaceBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              l10n.deleteLabel,
              style: TextStyle(color: colors.error),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final repo = ref.read(spaceRepositoryProvider);
    await repo.deleteSpaceCascade(space.id);
    if (mounted) Navigator.pop(context);
  }
}
