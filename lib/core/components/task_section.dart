import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/models.dart';
import '../../domain/urgency.dart';
import '../../core/date_util.dart';
import '../theme.dart';
import 'motion.dart';
import '../../l10n/app_localizations.dart';
import '../design_tokens.dart';

enum TodaySection {
  pinned,
  focus,
  overdue,
  doing,
  today,
  thisWeek,
  upcoming,
  waiting,
  someday,
}

/// Title of one group in the Today list (design section 5.9).
String sectionTitle(TodaySection section, AppLocalizations l10n) {
  switch (section) {
    case TodaySection.pinned:
      return l10n.sectionPinned;
    case TodaySection.focus:
      return l10n.todayFocusTitle;
    case TodaySection.overdue:
      return l10n.sectionOverdue;
    case TodaySection.doing:
      return l10n.sectionDoing;
    case TodaySection.today:
      return l10n.sectionToday;
    case TodaySection.thisWeek:
      return l10n.sectionThisWeek;
    case TodaySection.upcoming:
      return l10n.sectionUpcoming;
    case TodaySection.waiting:
      return l10n.sectionWaiting;
    case TodaySection.someday:
      return l10n.sectionSomeday;
  }
}

/// Icon of one group in the Today list.
IconData sectionIcon(TodaySection section) {
  switch (section) {
    case TodaySection.pinned:
      return Icons.push_pin;
    case TodaySection.focus:
      return Icons.star_outline;
    case TodaySection.overdue:
      return Icons.warning;
    case TodaySection.doing:
      return Icons.play_circle;
    case TodaySection.today:
      return Icons.today;
    case TodaySection.thisWeek:
      return Icons.calendar_today;
    case TodaySection.upcoming:
      return Icons.schedule;
    case TodaySection.waiting:
      return Icons.hourglass_empty;
    case TodaySection.someday:
      return Icons.inbox;
  }
}

/// The icon and name row that opens a group. Kept as its own widget so the
/// Today list can build it straight from a lazy `ListView.builder`. The
/// optional count renders as a quiet pill behind the title.
class TaskSectionHeader extends StatelessWidget {
  const TaskSectionHeader({super.key, required this.section, this.count});

  final TodaySection section;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final tint = _sectionTint(section, colors);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        children: [
          // The glyph sits in its own tinted squircle, so a section reads
          // the same as a row at a glance.
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: tint.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(sectionIcon(section), size: 17, color: tint),
          ),
          const SizedBox(width: 10),
          Text(
            sectionTitle(section, l10n),
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.1,
                ),
          ),
          if (count != null) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
              decoration: BoxDecoration(
                color: tint.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: tint,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
          const SizedBox(width: 12),
          // A hairline closes the row so the group reads as a band, not a
          // floating title.
          Expanded(
            child: Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    colors.outlineVariant.withValues(alpha: 0.6),
                    colors.outlineVariant.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// One hue per group, so the list has colour landmarks without every row
  /// shouting: overdue is the error red, focus the warm amber, and so on.
  Color _sectionTint(TodaySection section, ColorScheme colors) {
    switch (section) {
      case TodaySection.pinned:
        return AppColors.accentPink;
      case TodaySection.focus:
        return AppColors.accentAmber;
      case TodaySection.overdue:
        return colors.error;
      case TodaySection.doing:
        return AppColors.accentEmerald;
      case TodaySection.today:
        return colors.primary;
      case TodaySection.thisWeek:
        return AppColors.accentBlue;
      case TodaySection.upcoming:
        return AppColors.accentCyan;
      case TodaySection.waiting:
        return AppColors.accentSlate;
      case TodaySection.someday:
        return colors.onSurfaceVariant;
    }
  }
}

/// One task row: the card with its urgency score, the swipe actions and the
/// long press of design section 5.5.
///
/// It exists on its own (next to [TaskSection]) because the Today list no
/// longer builds a Column with every card in it: it asks a lazy
/// `ListView.builder` for one card at a time, so a long list only lays out
/// the rows actually on screen.
class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.now,
    required this.locale,
    this.score,
    this.selected = false,
    this.enableHero = false,
    this.spaceLabel,
    this.onTaskTap,
    this.onTaskDone,
    this.onTaskSnooze,
    this.onTaskLongPress,
  });

  final Task task;
  final DateTime now;
  final String locale;

  /// Precomputed urgency score from the list owner, so a visible card never
  /// runs the score twice. Null falls back to computing it here.
  final double? score;

  final bool selected;

  /// Opts the title into a hero flight to the detail screen. Only the owner
  /// of the screen the task list lives on may turn it on: two visible cards
  /// with the same tag would collide during a shared transition.
  final bool enableHero;

  /// The category or course the task belongs to, when the caller knows it,
  /// shown as the first part of the subtitle (design section 4.4).
  final String? spaceLabel;

  /// Tap: open the task, or toggle it while multi select is on.
  final void Function(Task)? onTaskTap;

  /// Swipe right: mark the task done (design section 5.5).
  final Future<void> Function(Task)? onTaskDone;

  /// Swipe left: open the smart snooze choices for the task.
  final Future<void> Function(Task)? onTaskSnooze;

  /// Long press: enter or leave multi select for bulk actions.
  final void Function(Task)? onTaskLongPress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final score = this.score ??
        urgencyScore(
          now: now,
          deadline: task.deadline != null
              ? DateTime.fromMillisecondsSinceEpoch(task.deadline!)
              : null,
          priority: task.priority,
          weightPercent: task.weightPercent,
          estimateMinutes: task.estimateMinutes,
        );
    final accent = _scoreColor(colors, score);
    final overdue = task.deadline != null &&
        DateTime.fromMillisecondsSinceEpoch(task.deadline!).isBefore(now);
    final titleStyle = Theme.of(context).textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w700,
          fontSize: 14.5,
          letterSpacing: -0.1,
        );
    final title = Text(
      task.title,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: titleStyle,
    );

    final card = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppComponent.cardMarginHorizontal,
        vertical: 3,
      ),
      child: PressScale(
        child: Semantics(
          selected: selected,
          child: Material(
            // Selected rows lift onto the primary tint; unselected rows keep
            // the calm low surface so a long list stays quiet.
            color: selected
                ? colors.primaryContainer.withValues(alpha: 0.45)
                : colors.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: AppRadius.cardGeometry,
              side: BorderSide(
                color: selected
                    ? colors.primary
                    : colors.outlineVariant
                        .withValues(alpha: dark ? 0.45 : 0.7),
                width: selected ? 1.5 : 1,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTaskTap != null ? () => onTaskTap!(task) : null,
              onLongPress: onTaskLongPress != null
                  ? () => onTaskLongPress!(task)
                  : null,
              child: Padding(
                padding: AppComponent.taskCardPadding,
                child: Row(
                  children: [
                    // The selection check crossfades in over the priority
                    // mark instead of popping, so entering multi select
                    // reads as one motion.
                    AnimatedSwitcher(
                      duration: motionDuration(context, AppMotion.fast),
                      switchInCurve: Curves.easeOutBack,
                      transitionBuilder: (child, animation) => ScaleTransition(
                        scale: animation,
                        child: FadeTransition(opacity: animation, child: child),
                      ),
                      child: selected
                          ? Icon(
                              Icons.check_circle,
                              key: const ValueKey('selected'),
                              color: colors.primary,
                              size: 26,
                            )
                          : KeyedSubtree(
                              key: ValueKey('priority-${task.priority}'),
                              child: _priorityIcon(task.priority),
                            ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          enableHero
                              ? Hero(
                                  tag: 'task-title:${task.id}',
                                  child: title,
                                )
                              : title,
                          const SizedBox(height: 3),
                          Text(
                            _subtitleText(l10n),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.3,
                              fontWeight: overdue
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: overdue
                                  ? colors.error
                                  : colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    _scoreBadge(score, accent),
                    const SizedBox(width: 2),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: colors.onSurfaceVariant.withValues(alpha: 0.55),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    Widget row;
    if (onTaskDone == null && onTaskSnooze == null) {
      row = card;
    } else {
      // Swipe right to finish, swipe left to snooze (design section 5.5).
      row = Dismissible(
        key: ValueKey('task:${task.id}'),
        direction: DismissDirection.horizontal,
        background: _swipeBackground(context, right: true),
        secondaryBackground: _swipeBackground(context, right: false),
        confirmDismiss: (direction) async {
          if (direction == DismissDirection.startToEnd) {
            HapticFeedback.lightImpact();
            await onTaskDone?.call(task);
          } else if (direction == DismissDirection.endToStart) {
            HapticFeedback.selectionClick();
            await onTaskSnooze?.call(task);
          }
          // The card snaps back and the list reloads with the new state.
          return false;
        },
        child: card,
      );
    }
    // Swipes that end without a dismiss animate the card back from an
    // offset; a RepaintBoundary keeps that motion off the rest of the list.
    return RepaintBoundary(child: row);
  }

  /// The urgency number as a tinted capsule: the list's one glanceable
  /// signal, so it gets the colour ramp (calm indigo, warm amber, alarm red).
  Widget _scoreBadge(double score, Color accent) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Text(
        score.toStringAsFixed(0),
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
          color: accent,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }

  Color _scoreColor(ColorScheme colors, double score) {
    if (score >= 70) return colors.error;
    if (score >= 40) return AppColors.accentOrange;
    return colors.primary;
  }

  /// The short reason why this card sits here, followed by the deadline
  /// (design section 4.4: "deadline 6 hours left, weight 30%").
  String _subtitleText(AppLocalizations l10n) {
    final deadline = task.deadline == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(task.deadline!);
    final reason = urgencyReason(
      now: now,
      deadline: deadline,
      priority: task.priority,
      weightPercent: task.weightPercent,
      estimateMinutes: task.estimateMinutes,
    );

    final hours =
        deadline == null ? 0 : deadline.difference(now).inMinutes / 60.0;
    final String text;
    switch (reason) {
      case UrgencyReason.overdue:
        text = l10n.reasonOverdue;
      case UrgencyReason.dueSoon:
        text = l10n.reasonDueInHours(hours.ceil() < 1 ? 1 : hours.ceil());
      case UrgencyReason.highPriority:
        text = l10n.reasonHighPriority;
      case UrgencyReason.heavyWeight:
        text = l10n.reasonWeight(task.weightPercent!.toStringAsFixed(0));
      case UrgencyReason.tightEstimate:
        text = l10n.reasonTightEstimate;
      case UrgencyReason.noDeadline:
        text = l10n.reasonNoDeadline;
      case UrgencyReason.timeLeft:
        text = l10n.reasonTimeLeft(hours.floor());
    }

    final parts = <String>[text];
    if (spaceLabel != null && spaceLabel!.isNotEmpty) {
      // The owning category or course, so a mixed list reads apart.
      parts.insert(0, spaceLabel!);
    }
    if (task.weightPercent != null &&
        task.weightPercent! > 0 &&
        reason != UrgencyReason.heavyWeight) {
      parts.add(l10n.reasonWeight(task.weightPercent!.toStringAsFixed(0)));
    }
    if (deadline != null) {
      parts.add(DateUtil.formatDateTime(deadline, locale));
    }
    return parts.join(' · ');
  }

  /// Coloured strip revealed while a card is dragged (design section 5.5).
  Widget _swipeBackground(BuildContext context, {required bool right}) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: right ? Alignment.centerLeft : Alignment.centerRight,
          end: right ? Alignment.centerRight : Alignment.centerLeft,
          colors: right
              ? [colors.primary, AppColors.brandViolet]
              : [colors.tertiary, AppColors.brandCoral],
        ),
        borderRadius: AppRadius.cardGeometry,
      ),
      alignment: right ? Alignment.centerLeft : Alignment.centerRight,
      child: Icon(
        right ? Icons.check_rounded : Icons.snooze_rounded,
        color: right ? colors.onPrimary : colors.onTertiary,
      ),
    );
  }

  Widget _priorityIcon(int priority) {
    // A small ringed dot on a tinted squircle: the hue stays readable on
    // both card surfaces, and the shape matches the selection check it
    // crossfades with.
    final Color dot;
    switch (priority) {
      case 0:
        dot = AppColors.accentEmerald;
      case 1:
        dot = AppColors.accentOrange;
      case 2:
        dot = AppColors.accentRed;
      default:
        dot = AppColors.accentSlate;
    }
    return Container(
      width: 34,
      height: 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: dot.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Container(
        width: 11,
        height: 11,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: dot, width: 2.4),
        ),
      ),
    );
  }
}

/// A whole group at once: the title row followed by every card. Screens that
/// build their list lazily use [TaskSectionHeader] and [TaskCard] directly.
