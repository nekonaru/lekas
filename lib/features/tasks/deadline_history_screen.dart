import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/providers.dart';
import '../../data/models.dart';
import '../../core/date_util.dart';
import '../../l10n/app_localizations.dart';

class DeadlineHistoryScreen extends ConsumerStatefulWidget {
  final String taskId;
  const DeadlineHistoryScreen({super.key, required this.taskId});

  @override
  ConsumerState<DeadlineHistoryScreen> createState() => _DeadlineHistoryScreenState();
}

class _DeadlineHistoryScreenState extends ConsumerState<DeadlineHistoryScreen> {
  /// Read once: a future created in build restarts on every rebuild.
  late final Future<List<TaskEvent>> _events;

  @override
  void initState() {
    super.initState();
    _events =
        ref.read(taskEventRepositoryProvider).getTaskEvents(widget.taskId);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.deadlineHistoryTitle)),
      body: FutureBuilder<List<TaskEvent>>(
        future: _events,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final events = snapshot.data?.where((e) => e.kind == 'deadline_changed').toList() ?? [];

          if (events.isEmpty) {
            return Center(child: Text(l10n.emptyDeadlineHistory));
          }

          return ListView.builder(
            itemCount: events.length,
            itemBuilder: (context, index) {
              final event = events[index];
              return ListTile(
                title: Text(
                  l10n.deadlineChangeLabel(
                    event.oldValue ?? '-',
                    event.newValue ?? '-',
                  ),
                ),
                subtitle: Text(
                  '${DateUtil.formatDateTime(DateTime.fromMillisecondsSinceEpoch(event.createdAt), locale)}\n${event.note ?? ''}',
                ),
                trailing: const Icon(Icons.access_time),
              );
            },
          );
        },
      ),
    );
  }
}
