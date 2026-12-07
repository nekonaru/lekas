import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' show Value;
import '../../data/providers.dart';
import '../../data/models.dart';
import '../../core/date_util.dart';
import '../../l10n/app_localizations.dart';

class OverdueReminderScreen extends ConsumerStatefulWidget {
  const OverdueReminderScreen({super.key});

  @override
  ConsumerState<OverdueReminderScreen> createState() => _OverdueReminderScreenState();
}

class _OverdueReminderScreenState extends ConsumerState<OverdueReminderScreen> {
  late Future<List<Task>> _tasks;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  /// One read per visit instead of one per rebuild.
  void _reload() {
    _tasks = ref.read(taskRepositoryProvider).getTasks(includeInbox: false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.overdueTaskReminderTitle)),
      body: FutureBuilder<List<Task>>(
        future: _tasks,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final now = DateTime.now();
          final today = DateUtil.startOfDay(now);
          final overdue = snapshot.data?.where((t) =>
              t.deadline != null &&
              t.status != 'done' &&
              DateTime.fromMillisecondsSinceEpoch(t.deadline!).isBefore(today)).toList() ?? [];

          if (overdue.isEmpty) {
            return Center(child: Text(l10n.noOverdueTasks));
          }

          return ListView.builder(
            itemCount: overdue.length,
            itemBuilder: (context, index) {
              final task = overdue[index];
              final deadline = DateTime.fromMillisecondsSinceEpoch(task.deadline!);
              final daysLate = DateUtil.calendarDaysLate(now, deadline);

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: ListTile(
                  title: Text(task.title),
                  subtitle: Text(
                    l10n.overdueDaysLabel(
                      daysLate,
                      DateUtil.formatDate(deadline, locale),
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextButton(
                        onPressed: () async {
                          await ref
                              .read(taskRepositoryProvider)
                              .markDone(task.id);
                          if (mounted) setState(_reload);
                        },
                        child: Text(l10n.done),
                      ),
                      TextButton(
                        onPressed: () => _resetDeadline(context, task),
                        child: Text(l10n.resetDeadlineLabel),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _resetDeadline(BuildContext context, Task task) async {
    final newDeadline = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (newDeadline != null) {
      await ref.read(taskRepositoryProvider).updateTask(task.copyWith(
        deadline: Value(newDeadline.millisecondsSinceEpoch),
        updatedAt: DateTime.now().millisecondsSinceEpoch,
      ));
      if (mounted) setState(() {});
    }
  }
}
