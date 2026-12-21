import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/components/flip_card.dart';
import '../../core/components/motion.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../domain/card_types.dart';
import '../../l10n/app_localizations.dart';
import '../../core/design_tokens.dart';

/// The review session: due cards one at a time, tap to flip, then grade.
/// Again (1) rebooks the card for tomorrow, Hard (3) keeps it on a short
/// leash, Easy (5) widens the interval. Progress counts the whole queue.
class FlashcardReviewScreen extends ConsumerStatefulWidget {
  const FlashcardReviewScreen({
    super.key,
    required this.spaceId,
    required this.deckName,
  });

  /// Null means the general deck.
  final String? spaceId;
  final String deckName;

  @override
  ConsumerState<FlashcardReviewScreen> createState() =>
      _FlashcardReviewScreenState();
}

class _FlashcardReviewScreenState
    extends ConsumerState<FlashcardReviewScreen> {
  List<FlashCard> _queue = const [];
  int _index = 0;
  bool _flipped = false;
  bool _loading = true;
  int _reviewed = 0;
  Map<String, String> _imagePaths = const {};

  /// Typed-answer cards: the field, and whether it was checked yet.
  final _typedController = TextEditingController();
  bool _typedChecked = false;
  bool _typedCorrect = false;

  @override
  void dispose() {
    _typedController.dispose();
    super.dispose();
  }

  /// Compares the answer with the card back without grading yet: the learner
  /// sees the expected answer, then picks a grade.
  void _checkTyped(FlashCard card) {
    HapticFeedback.selectionClick();
    setState(() {
      _typedChecked = true;
      _typedCorrect = typedMatches(card.back, _typedController.text);
    });
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final cards = await ref.read(flashcardRepositoryProvider).dueCards(widget.spaceId);
    // Card images are copied into app-owned storage when saved. Resolving
    // the relative name here keeps a moved or deleted source file from
    // breaking the review screen.
    final base =
        '${(await getApplicationDocumentsDirectory()).path}/lekas_card_images';
    final imagePaths = <String, String>{
      for (final card in cards)
        if (card.imagePath != null)
          card.id: '$base/${card.imagePath!.split('/').last}',
    };
    if (!mounted) return;
    setState(() {
      _queue = cards;
      _imagePaths = imagePaths;
      _loading = false;
    });
  }

  bool _grading = false;

  Future<void> _grade(int quality) async {
    if (_grading || _index >= _queue.length) return;
    // A wrong answer gets a firmer tap than a correct one.
    if (quality < 3) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.selectionClick();
    }
    _grading = true;
    final card = _queue[_index];
    try {
      await ref.read(flashcardRepositoryProvider).reviewCard(card, quality);
    } catch (error) {
      // A failed write must not freeze the session on a stuck guard.
      debugPrint('review failed: $error');
      _grading = false;
      if (mounted) setState(() {});
      return;
    }
    if (!mounted) return;
    setState(() {
      _reviewed += 1;
      _flipped = false;
      _typedChecked = false;
      _typedCorrect = false;
      _typedController.clear();
      _index += 1;
      _grading = false;
    });
  }

  /// The typed-answer card: the prompt, and the expected answer once the
  /// user's answer has been checked.
  Widget _typedCard(FlashCard card, TextStyle? style) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: colors.primary.withValues(alpha: 0.35),
          width: 1.5,
        ),
      ),
      padding: const EdgeInsets.all(28),
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(card.front, style: style, textAlign: TextAlign.center),
              if (_typedChecked) ...[
                const SizedBox(height: 20),
                Text(
                  AppLocalizations.of(context)!.answerLabel,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  card.back,
                  style: style,
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _face(FlashCard card, bool flipped, TextStyle? style) {
    if (card.kind == 'order') {
      final steps = parseOrderSteps(card.front);
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!flipped)
            for (var i = 0; i < steps.length; i++)
              ListTile(
                dense: true,
                leading: CircleAvatar(
                  radius: 16,
                  child: Text('${i + 1}'),
                ),
                title: Text(steps[i]),
              )
          else if (steps.length >= 2)
            Text(
              '${steps.first} → ${steps.last}',
              style: style?.copyWith(color: AppColors.accentEmerald),
              textAlign: TextAlign.center,
            ),
        ],
      );
    }
    if (card.kind == 'pair') {
      final pairs = parsePairs(card.front);
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: [
          for (final pair in pairs)
            Chip(
              label: Text(flipped ? '${pair.prompt} → ${pair.answer}' : pair.prompt),
            ),
        ],
      );
    }
    if (card.kind == 'cloze') {
      return Text(
        flipped ? card.front.replaceFirst('____', card.back) : card.front,
        style: flipped
            ? style?.copyWith(color: AppColors.accentEmerald)
            : style,
        textAlign: TextAlign.center,
      );
    }
    return AnimatedSwitcher(
      duration: motionDuration(context, AppMotion.normal),
      child: Text(
        flipped ? card.back : card.front,
        key: ValueKey(flipped),
        style: style,
        textAlign: TextAlign.center,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.deckName)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final done = _index >= _queue.length;
    if (done) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.deckName)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.task_alt,
                  size: 64,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.reviewDoneTitle,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 8),
                Text(l10n.reviewDoneBody(_reviewed)),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(l10n.closeLabel),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final card = _queue[_index];
    final colors = Theme.of(context).colorScheme;

    return PopScope(
      // Back mid-session asks before throwing the graded progress away.
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        final leave = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(l10n.reviewLeaveTitle),
            content: Text(l10n.reviewLeaveBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(l10n.leaveLabel),
              ),
            ],
          ),
        );
        if (leave == true) navigator.pop();
      },
      child: Scaffold(
      appBar: AppBar(
        title: Text(widget.deckName),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(
            value: _queue.isEmpty ? 0 : (_index / _queue.length),
            minHeight: 4,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  l10n.reviewProgress(_index + 1, _queue.length),
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                ),
              ),
              if (_imagePaths[card.id] != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.file(
                      File(_imagePaths[card.id]!),
                      height: 160,
                      width: double.infinity,
                      fit: BoxFit.contain,
                      // Bound the decoded image in memory; a 5 MB photo
                      // still only needs a small bitmap for a 160dp slot.
                      cacheWidth: 800,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              // The card: a real 3D flip with the shared motion curve.
              if (card.kind == 'typed')
                Expanded(
                  child: _typedCard(
                    card,
                    Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          height: 1.35,
                        ),
                  ),
                )
              else
              Expanded(
                child: FlipCard(
                  key: ValueKey(card.id),
                  color: colors.primary,
                  front: _face(
                    card,
                    false,
                    Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          height: 1.35,
                        ),
                  ),
                  back: _face(
                    card,
                    true,
                    Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          height: 1.35,
                        ),
                  ),
                  onFlip: (shown) => setState(() => _flipped = shown),
                ),
              ),
              const SizedBox(height: 12),
              if (!_flipped && card.kind != 'typed')
                Text(
                  l10n.tapToFlip,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                ),
              if (card.kind == 'typed' && !_typedChecked) ...[
                TextField(
                  controller: _typedController,
                  autofocus: true,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _checkTyped(card),
                  decoration: InputDecoration(
                    hintText: l10n.typedAnswerHint,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: () => _checkTyped(card),
                  child: Text(l10n.checkAnswer),
                ),
              ],
              if (card.kind == 'typed' && _typedChecked) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _typedCorrect ? Icons.check_circle : Icons.cancel,
                      color: _typedCorrect ? colors.primary : colors.error,
                      size: 20,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _typedCorrect ? l10n.typedCorrect : l10n.typedWrong,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: _typedCorrect ? colors.primary : colors.error,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
              const SizedBox(height: 12),
              if (card.kind == 'choice' && !_flipped) ...[
                Text(
                  l10n.choicePickPrompt,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final option in parseChoices(card.options))
                      ChoiceChip(
                        label: Text(option),
                        selected: false,
                        onSelected: (_) => choiceMatches(
                              card.options,
                              card.back,
                              option,
                            )
                            ? _grade(5)
                            : _grade(1),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
              Row(
                children: [
                  Expanded(
                    child: _GradeButton(
                      label: l10n.gradeForgot,
                      color: AppColors.accentRed,
                      enabled: _flipped || _typedChecked,
                      onTap: () => _grade(1),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _GradeButton(
                      label: l10n.gradeHard,
                      color: AppColors.accentAmber,
                      enabled: _flipped || _typedChecked,
                      onTap: () => _grade(3),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _GradeButton(
                      label: l10n.gradeEasy,
                      color: AppColors.accentEmerald,
                      enabled: _flipped || _typedChecked,
                      onTap: () => _grade(5),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}

class _GradeButton extends StatelessWidget {
  const _GradeButton({
    required this.label,
    required this.color,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final Color color;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: enabled ? onTap : null,
      style: FilledButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        disabledBackgroundColor: color.withValues(alpha: 0.25),
        disabledForegroundColor: Colors.white.withValues(alpha: 0.7),
        padding: const EdgeInsets.symmetric(vertical: 14),
      ),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
    );
  }
}
