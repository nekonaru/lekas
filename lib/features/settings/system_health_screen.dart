import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/crash_log.dart';
import '../../core/design_tokens.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../reminders/reminder_service.dart';

/// A read-only health screen: schema version, index count, backup age,
/// notification and exact-alarm permission, and any route waiting from a
/// notification. Nothing here can change data; it is for diagnosing a phone
/// offline without sending anything anywhere.
class SystemHealthScreen extends ConsumerStatefulWidget {
  const SystemHealthScreen({super.key});

  @override
  ConsumerState<SystemHealthScreen> createState() =>
      _SystemHealthScreenState();
}

class _SystemHealthScreenState extends ConsumerState<SystemHealthScreen> {
  Future<_HealthData>? _data;
  String? _integritySummary;
  bool _integrityOk = true;
  bool _checking = false;

  /// Shows the local crash log, with a delete action when there is one.
  Future<void> _showCrashLog() async {
    final l10n = AppLocalizations.of(context)!;
    final text = await readCrashLog();
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.healthCrashLog),
        content: SingleChildScrollView(
          child: Text(
            text ?? l10n.healthNone,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
          ),
        ),
        actions: [
          if (text != null)
            TextButton(
              onPressed: () async {
                await clearCrashLog();
                if (dialogContext.mounted) Navigator.pop(dialogContext);
              },
              child: Text(l10n.deleteLabel),
            ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.closeLabel),
          ),
        ],
      ),
    );
  }

  /// Runs the read-only integrity pass and keeps its one line result.
  Future<void> _runIntegrity() async {
    if (_checking) return;
    setState(() => _checking = true);
    final l10n = AppLocalizations.of(context)!;
    final report = await ref.read(integrityServiceProvider).check();
    if (!mounted) return;
    setState(() {
      _checking = false;
      _integrityOk = report.isHealthy;
      _integritySummary = report.isHealthy
          ? l10n.healthIntegrityOk
          : l10n.healthIntegrityIssues(report.orphanTotal);
    });
  }

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() => setState(() => _data = _load());

  Future<_HealthData> _load() async {
    // Everything from ref is read before the first await, so closing the
    // screen mid-load cannot throw.
    final db = ref.read(appDatabaseProvider);
    final settings = ref.read(settingsRepositoryProvider);
    final service = ref.read(reminderServiceProvider);
    final schema = await db
        .customSelect('PRAGMA user_version')
        .getSingle()
        .then((row) => row.read<int>('user_version'), onError: (_) => 0);
    final indexRows = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'index' "
          "AND name LIKE 'idx_%'",
        )
        .get();
    final backupAtRaw = await settings.get('last_backup_at');
    final backupAt = int.tryParse(backupAtRaw ?? '');
    final pendingRoute = await settings.get(kPendingRouteKey);
    final notifications = await service.notificationsEnabled();
    final exactAlarm = await service.canScheduleExact();
    return _HealthData(
      schemaVersion: schema,
      indexCount: indexRows.length,
      lastBackupAt: backupAt,
      pendingRoute:
          (pendingRoute == null || pendingRoute.isEmpty) ? null : pendingRoute,
      notificationsEnabled: notifications,
      exactAlarmAllowed: exactAlarm,
    );
  }

  String _backupLabel(AppLocalizations l10n, int? at) {
    if (at == null) return l10n.healthNever;
    final days =
        DateTime.now().difference(DateTime.fromMillisecondsSinceEpoch(at)).inDays;
    return l10n.healthDaysAgo(days.clamp(0, 9999));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.healthTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: l10n.healthRefresh,
            onPressed: _reload,
          ),
        ],
      ),
      body: FutureBuilder<_HealthData>(
        future: _data,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final d = snapshot.data;
          if (d == null) return const SizedBox.shrink();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _row(l10n.healthSchema, '${d.schemaVersion}', dark),
              _row(l10n.healthIndexes, '${d.indexCount}', dark),
              _row(
                l10n.healthBackup,
                _backupLabel(l10n, d.lastBackupAt),
                dark,
              ),
              _row(
                l10n.healthNotifications,
                d.notificationsEnabled
                    ? l10n.healthYes
                    : l10n.healthNo,
                dark,
                ok: d.notificationsEnabled,
              ),
              _row(
                l10n.healthExactAlarm,
                d.exactAlarmAllowed == null
                    ? l10n.statusUnknown
                    : (d.exactAlarmAllowed!
                        ? l10n.healthYes
                        : l10n.healthNo),
                dark,
                ok: d.exactAlarmAllowed ?? true,
              ),
              _row(
                l10n.healthPendingRoute,
                d.pendingRoute ?? l10n.healthNone,
                dark,
              ),
              ListTile(
                dense: true,
                leading: const Icon(Icons.bug_report_outlined),
                title: Text(l10n.healthCrashLog),
                trailing: TextButton(
                  onPressed: _showCrashLog,
                  child: Text(l10n.healthCheck),
                ),
              ),
              ListTile(
                dense: true,
                title: Text(l10n.healthIntegrity),
                subtitle: Text(_integritySummary ?? l10n.healthNotChecked),
                trailing: TextButton(
                  onPressed: _checking ? null : _runIntegrity,
                  child: Text(l10n.healthCheck),
                ),
                leading: Icon(
                  _integritySummary == null
                      ? Icons.verified_outlined
                      : _integrityOk
                          ? Icons.verified
                          : Icons.report_problem_outlined,
                  color: _integritySummary == null
                      ? null
                      : _integrityOk
                          ? AppSemantic.success(dark)
                          : AppSemantic.error(dark),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.healthOfflineNote,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _row(String label, String value, bool dark, {bool? ok}) {
    return ListTile(
      dense: true,
      title: Text(label),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (ok != null)
            Icon(
              ok ? Icons.check_circle : Icons.error_outline,
              size: 18,
              color: ok
                  ? AppSemantic.success(dark)
                  : AppSemantic.warning(dark),
            ),
          const SizedBox(width: 8),
          Text(value),
        ],
      ),
    );
  }
}

class _HealthData {
  const _HealthData({
    required this.schemaVersion,
    required this.indexCount,
    required this.lastBackupAt,
    required this.pendingRoute,
    required this.notificationsEnabled,
    required this.exactAlarmAllowed,
  });

  final int schemaVersion;
  final int indexCount;
  final int? lastBackupAt;
  final String? pendingRoute;
  final bool notificationsEnabled;
  final bool? exactAlarmAllowed;
}
