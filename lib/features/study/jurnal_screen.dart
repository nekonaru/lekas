import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/date_util.dart';
import '../../data/database.dart';
import '../../data/providers.dart';
import '../../domain/habits.dart' show dayKeyOf;
import '../../l10n/app_localizations.dart';

/// The daily journal (schema 17): pick a mood, write a line, save. Past days
/// stay editable from the history below, and a day never has two entries.
class JurnalScreen extends ConsumerStatefulWidget {
  const JurnalScreen({super.key});

  @override
  ConsumerState<JurnalScreen> createState() => _JurnalScreenState();
}

class _JurnalScreenState extends ConsumerState<JurnalScreen> {
  final _controller = TextEditingController();
  late String _date = dayKeyOf(DateTime.now());
  int? _mood;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load(_date);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _load(String date) async {
    final entry = await ref.read(journalRepositoryProvider).entryOf(date);
    if (!mounted) return;
    setState(() {
      _date = date;
      _mood = entry?.mood;
      _controller.text = entry?.note ?? '';
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(journalRepositoryProvider).save(
            date: _date,
            mood: _mood,
            note: _controller.text,
          );
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.journalSaved)),
      );
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.saveFailed)),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// The five moods, from low to great.
  static const List<(int, IconData)> _moods = [
    (1, Icons.sentiment_very_dissatisfied),
    (2, Icons.sentiment_dissatisfied),
    (3, Icons.sentiment_neutral),
    (4, Icons.sentiment_satisfied),
    (5, Icons.sentiment_very_satisfied),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).languageCode;
    final isToday = _date == dayKeyOf(DateTime.now());

    return Scaffold(
      appBar: AppBar(title: Text(l10n.journalTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Text(
                isToday ? l10n.todayTitle : _date,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.today),
                tooltip: l10n.todayTitle,
                onPressed: () => _load(dayKeyOf(DateTime.now())),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final (value, icon) in _moods)
                IconButton.filledTonal(
                  isSelected: _mood == value,
                  tooltip: switch (value) {
                    1 => l10n.moodLow,
                    2 => l10n.moodBad,
                    3 => l10n.moodOkay,
                    4 => l10n.moodGood,
                    _ => l10n.moodGreat,
                  },
                  onPressed: () =>
                      setState(() => _mood = _mood == value ? null : value),
                  icon: Icon(icon),
                ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            minLines: 3,
            maxLines: 6,
            decoration: InputDecoration(
              labelText: l10n.journalNote,
              hintText: l10n.journalNoteHint,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(l10n.save),
          ),
          const Divider(height: 32),
          Text(
            l10n.journalHistory,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 8),
          StreamBuilder<List<JournalEntry>>(
            stream: ref.watch(journalRepositoryProvider).watchRecent(),
            builder: (context, snapshot) {
              final entries = snapshot.data ?? const <JournalEntry>[];
              if (entries.isEmpty) {
                return Text(
                  l10n.journalEmpty,
                  style: TextStyle(color: colors.onSurfaceVariant),
                );
              }
              return Column(
                children: [
                  for (final entry in entries)
                    ListTile(
                      dense: true,
                      leading: Icon(
                        _moods
                                .where((m) => m.$1 == entry.mood)
                                .map((m) => m.$2)
                                .firstOrNull ??
                            Icons.book_outlined,
                        color: colors.primary,
                      ),
                      title: Text(
                        entry.note?.trim().isNotEmpty == true
                            ? entry.note!
                            : DateUtil.formatDate(
                                DateTime.parse(entry.date),
                                locale,
                              ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(entry.date),
                      onTap: () => _load(entry.date),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: l10n.deleteLabel,
                        onPressed: () => ref
                            .read(journalRepositoryProvider)
                            .delete(entry.id),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
