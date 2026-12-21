import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/components/animated_progress.dart';
import '../../core/components/empty_state.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../domain/attendance.dart';
import '../../domain/gpa.dart';
import '../../domain/grades.dart';
import '../../l10n/app_localizations.dart';
import '../../core/design_tokens.dart';
import 'buku_nilai_screen.dart';

/// The report card (SMA only): every subject of the active semester with
/// its live average, the semester average on top, a KKM verdict per
/// subject and one tap to share the whole thing as text.
class RaportScreen extends ConsumerStatefulWidget {
  const RaportScreen({super.key});

  @override
  ConsumerState<RaportScreen> createState() => _RaportScreenState();
}

class _RaportScreenState extends ConsumerState<RaportScreen> {
  late Future<_RaportData> _data;
  bool _isSchool = true;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  /// Rebuilds the screen once the data lands: the app bar title and the GPA
  /// action read `_isSchool`, which the FutureBuilder alone would not
  /// refresh.
  void _reload() {
    final future = _load();
    setState(() => _data = future);
    future.then(
      (_) {
        if (mounted) setState(() {});
      },
      onError: (Object _) {},
    );
  }

  Future<_RaportData> _load() async {
    final level = await ref.read(levelProvider.future);
    final isSchool = level == 'school';
    _isSchool = isSchool;
    final settings = ref.read(settingsRepositoryProvider);
    final kkm = int.tryParse(await settings.get('kkm') ?? '') ?? 75;
    final gpaTarget =
        double.tryParse(await settings.get('gpa_target') ?? '') ?? 3.5;
    final active = await ref.read(semesterRepositoryProvider).activeSemester();
    final spaces = await ref.read(spaceRepositoryProvider).getSpaces();
    final subjects = spaces
        .where((space) =>
            space.kind != 'category' && space.semesterId == active?.id)
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));

    final scoreRepo = ref.read(scoreRepositoryProvider);
    final gradeRepo = ref.read(gradeComponentRepositoryProvider);
    final attendanceRepo = ref.read(attendanceRepositoryProvider);

    // Three bulk reads instead of three queries per subject: ten subjects
    // used to mean thirty isolate round trips before the report painted.
    final allScores = await scoreRepo.getAllScores();
    final allComponents = await gradeRepo.getAllGradeComponents();
    final recordsBySpace = await attendanceRepo.recordsBySpace();
    final scoresBySpace = <String, List<Score>>{};
    for (final score in allScores) {
      (scoresBySpace[score.spaceId] ??= <Score>[]).add(score);
    }
    final componentsBySpace = <String, List<GradeComponent>>{};
    for (final component in allComponents) {
      (componentsBySpace[component.spaceId] ??= <GradeComponent>[]).add(component);
    }

    final rows = <_RaportRow>[];
    for (final subject in subjects) {
      final scores = scoresBySpace[subject.id] ?? const <Score>[];
      final components =
          componentsBySpace[subject.id] ?? const <GradeComponent>[];
      final average = isSchool
          ? averageScore(
              [
                for (final score in scores)
                  ScoreLike(label: score.label, value: score.value),
              ],
              {
                for (final component in components)
                  component.key.trim().toLowerCase(): component.weightPercent,
              },
            )
          : double.tryParse(subject.finalGrade ?? '');
      final attendance = summarizeAttendance(
        totalMeetings: subject.totalMeetings,
        maxAbsentPercent: subject.maxAbsentPercent,
        excusedCountsAbsent: subject.excusedCountsAbsent ?? false,
        statuses: [
          for (final record in recordsBySpace[subject.id] ?? const [])
            record.status,
        ],
      );
      rows.add(_RaportRow(
        subject: subject,
        average: average,
        count: scores.length,
        attendance: attendance,
      ));
    }

    final averages = [
      for (final row in rows)
        if (row.average != null) row.average!,
    ];
    final semesterAverage = averages.isEmpty
        ? null
        : averages.reduce((a, b) => a + b) / averages.length;
    // IPK uses the 4.0 scale and SKS weights. School subjects have no SKS,
    // so the projection is only meaningful in college mode.
    final gpa = isSchool
        ? null
        : weightedGpa([
            for (final subject in subjects)
              (
                sks: subject.sks ?? 0,
                finalGrade: double.tryParse(subject.finalGrade ?? ''),
              ),
          ]);

    return _RaportData(
      semesterName: active?.name,
      kkm: kkm,
      rows: rows,
      average: semesterAverage,
      isSchool: isSchool,
      gpa: gpa,
      gpaTarget: gpaTarget,
    );
  }

  static String? _avgText(double? value) {
    if (value == null) return null;
    return value.toStringAsFixed(value == value.roundToDouble() ? 0 : 1);
  }

  Future<void> _share(_RaportData data) async {
    final l10n = AppLocalizations.of(context)!;
    final lines = <String>[
      (data.isSchool ? l10n.raportTitle : l10n.transcriptTitle),
      if (data.semesterName != null) data.semesterName!,
      '',
      for (final row in data.rows)
        row.average == null
            ? '${row.subject.name}: -'
            : '${row.subject.name}: ${_avgText(row.average)} '
                '(${l10n.raportAttendance(row.attendance.attended, row.attendance.planned)})',
      '',
      '${l10n.raportAverage}: ${_avgText(data.average) ?? '-'}',
      '${l10n.kkmLabel}: ${data.kkm}',
      'Lekas',
    ];
    await SharePlus.instance.share(
      ShareParams(
        text: lines.join('\n'),
        subject: data.isSchool ? l10n.raportTitle : l10n.transcriptTitle,
      ),
    );
  }

  Future<void> _editGpaTarget(double current) async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController(text: '$current');
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.gpaTargetTitle),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: l10n.gpaTargetLabel,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    final parsed = double.tryParse(controller.text.trim());
    controller.dispose();
    if (saved != true || parsed == null || !mounted) return;
    await ref.read(settingsRepositoryProvider).set('gpa_target', '$parsed');
    if (mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isSchool ? l10n.raportTitle : l10n.transcriptTitle,
        ),
        actions: [
          if (!_isSchool)
            IconButton(
              tooltip: l10n.gpaTargetTitle,
              icon: const Icon(Icons.flag_outlined),
              onPressed: () async {
                final data = await _data;
                if (!mounted) return;
                await _editGpaTarget(data.gpaTarget);
              },
            ),
          IconButton(
            tooltip: l10n.raportShare,
            icon: const Icon(Icons.share_outlined),
            onPressed: () async {
              final data = await _data;
              if (!mounted || data.rows.isEmpty) return;
              await _share(data);
            },
          ),
        ],
      ),
      body: FutureBuilder<_RaportData>(
        future: _data,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = snapshot.data;
          if (data == null || data.rows.isEmpty) {
            return EmptyState(
              message: l10n.raportSubjectEmpty,
              icon: Icons.assignment_outlined,
            );
          }
          final progress = data.average == null
              ? 0.0
              : (data.average! / 100).clamp(0.0, 1.0);

          return RefreshIndicator(
            onRefresh: () async => _reload(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                // The semester headline on the brand gradient.
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: AppTheme.brandGradient,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (data.semesterName != null)
                        Text(
                          data.semesterName!,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.4,
                          ),
                        ),
                      const SizedBox(height: 6),
                      Text(
                        _avgText(data.average) ?? '-',
                        style: Theme.of(context).textTheme.displayMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -1,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.raportAverage.toUpperCase(),
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.75),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 12),
                      AnimatedProgressRing(
                        value: progress,
                        size: 56,
                        strokeWidth: 7,
                        color: Colors.white,
                        center: '${(progress * 100).round()}%',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                if (!data.isSchool && data.gpa != null)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            l10n.gpaProjectionTitle,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l10n.gpaProjectionValue(
                              data.gpa!.toStringAsFixed(2),
                              data.gpaTarget.toStringAsFixed(2),
                            ),
                          ),
                          const SizedBox(height: 8),
                          AnimatedProgressBar(
                            value: gpaProgress(
                              current: data.gpa!,
                              target: data.gpaTarget,
                            ).percent /
                                100,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            gpaProgress(
                              current: data.gpa!,
                              target: data.gpaTarget,
                            ).reached
                                ? l10n.gpaTargetReached
                                : l10n.gpaTargetPending,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                if (!data.isSchool && data.gpa != null)
                  const SizedBox(height: 14),
                for (final row in data.rows)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _SubjectRow(
                      row: row,
                      kkm: data.kkm,
                      isSchool: data.isSchool,
                      onOpen: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => BukuNilaiScreen(
                              spaceId: row.subject.id,
                              spaceName: row.subject.name,
                            ),
                          ),
                        );
                        if (mounted) _reload();
                      },
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _RaportData {
  const _RaportData({
    required this.semesterName,
    required this.kkm,
    required this.rows,
    required this.average,
    required this.isSchool,
    required this.gpa,
    required this.gpaTarget,
  });

  final String? semesterName;
  final int kkm;
  final List<_RaportRow> rows;
  final double? average;
  final bool isSchool;
  final double? gpa;
  final double gpaTarget;
}

class _RaportRow {
  const _RaportRow({
    required this.subject,
    required this.average,
    required this.count,
    required this.attendance,
  });

  final Space subject;
  final double? average;
  final int count;
  final AttendanceSummary attendance;
}

class _SubjectRow extends StatelessWidget {
  const _SubjectRow({
    required this.row,
    required this.kkm,
    required this.isSchool,
    required this.onOpen,
  });

  final _RaportRow row;
  final int kkm;
  final bool isSchool;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final average = row.average;
    final passed = average != null && average >= kkm;
    final statusColor =
        passed ? AppColors.accentEmerald : AppColors.accentRed;

    return Material(
      color: colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(16, 6, 10, 6),
        leading: Container(
          width: 10,
          height: 44,
          decoration: BoxDecoration(
            color: Color(row.subject.color),
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        title: Text(
          row.subject.name,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          '${average == null ? l10n.noScoresYet : l10n.scoresCount(row.count)} · '
          '${l10n.raportAttendance(row.attendance.attended, row.attendance.planned)}',
          style: const TextStyle(fontSize: 12),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: average == null
            ? const Icon(Icons.chevron_right)
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    average.toStringAsFixed(
                        average == average.roundToDouble() ? 0 : 1),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: statusColor,
                        ),
                  ),
                  if (isSchool)
                    Text(
                      passed ? l10n.kkmPassed : l10n.kkmFailed,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: statusColor,
                        letterSpacing: 0.6,
                      ),
                    ),
                ],
              ),
        onTap: onOpen,
      ),
    );
  }
}
