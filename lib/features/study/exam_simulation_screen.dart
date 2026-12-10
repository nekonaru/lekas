import 'dart:async' show unawaited;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models.dart';
import '../../data/providers.dart';
import '../../core/date_util.dart';
import '../../domain/card_types.dart';
import '../../l10n/app_localizations.dart';

/// A short exam simulation built from multiple-choice cards of one deck.
/// No timer is started until the first answer. Each finished run is saved so
/// the learner can see a score trend instead of only the latest result.
class ExamSimulationScreen extends ConsumerStatefulWidget {
  const ExamSimulationScreen({super.key, required this.spaceId});

  final String? spaceId;

  @override
  ConsumerState<ExamSimulationScreen> createState() =>
      _ExamSimulationScreenState();
}

class _ExamSimulationScreenState extends ConsumerState<ExamSimulationScreen> {
  late Future<List<FlashCard>> _cards;
  late Future<List<SimulationResult>> _history;
  int _index = 0;
  int _correct = 0;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _cards = _load();
    _history = _loadHistory();
  }

  Future<List<SimulationResult>> _loadHistory() =>
      ref.read(flashcardRepositoryProvider).simulations(spaceId: widget.spaceId);

  Future<void> _persist(int total) async {
    final repository = ref.read(flashcardRepositoryProvider);
    try {
      await repository.saveSimulation(
        spaceId: widget.spaceId,
        correct: _correct,
        total: total,
      );
    } catch (_) {
      // A failed history write must not crash the result screen; the score
      // is still shown, only the trend row is missing.
      return;
    }
    if (!mounted) return;
    setState(() => _history = _loadHistory());
  }

  Future<List<FlashCard>> _load() async {
    final repo = ref.read(flashcardRepositoryProvider);
    final cards = await repo.cardsOf(widget.spaceId);
    return cards.where((card) => card.kind == 'choice').take(20).toList();
  }

  void _answer(FlashCard card, String option, int total) {
    if (choiceMatches(card.options, card.back, option)) _correct += 1;
    final next = _index + 1;
    setState(() => _index = next);
    if (next >= total && !_saved) {
      _saved = true;
      unawaited(_persist(total));
    }
  }

  void _restart() => setState(() {
        _index = 0;
        _correct = 0;
        _saved = false;
      });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.examSimulationTitle)),
      body: FutureBuilder<List<FlashCard>>(
        future: _cards,
        builder: (context, snapshot) {
          final cards = snapshot.data;
          if (cards == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (cards.isEmpty || _index >= cards.length) {
            return FutureBuilder<List<SimulationResult>>(
              future: _history,
              builder: (context, historySnapshot) => Center(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.grade_outlined,
                        size: 56,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l10n.examSimulationScore(_correct, cards.length),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: _restart,
                        child: Text(l10n.retryLabel),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        l10n.simulationHistoryTitle,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 8),
                      if ((historySnapshot.data ?? const []).isEmpty)
                        Text(l10n.simulationHistoryEmpty)
                      else ...[
                        // The trend at a glance: one bar per run, height by
                        // score, oldest on the left.
                        SizedBox(
                          height: 56,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              for (final row in historySnapshot.data!
                                  .take(8)
                                  .toList()
                                  .reversed)
                                Container(
                                  width: 10,
                                  height: 8 +
                                      48 *
                                          (row.total == 0
                                              ? 0
                                              : row.correct / row.total),
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .primary
                                        .withValues(
                                          alpha: 0.5 +
                                              0.5 *
                                                  (row.total == 0
                                                      ? 0
                                                      : row.correct /
                                                          row.total),
                                        ),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        for (final row in historySnapshot.data!)
                          ListTile(
                            dense: true,
                            leading: const Icon(Icons.history),
                            title: Text(l10n.simulationEntry(
                              row.correct,
                              row.total,
                            )),
                            subtitle: Text(DateUtil.formatDate(
                              DateTime.fromMillisecondsSinceEpoch(row.createdAt),
                              Localizations.localeOf(context).languageCode,
                            )),
                          ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          }
          final card = cards[_index];
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.reviewProgress(_index + 1, cards.length),
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 16),
                Text(
                  card.front,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 24),
                for (final option in parseChoices(card.options))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: OutlinedButton(
                      onPressed: () => _answer(card, option, cards.length),
                      child: Text(option),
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
