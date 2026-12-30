import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/date_util.dart';
import '../../domain/capacity.dart';
import '../../domain/energy.dart';
import '../../domain/start_date.dart';
import '../../domain/focus.dart';
import '../../domain/urgency.dart';
import '../../core/components/task_section.dart';
import '../../core/components/empty_state.dart';
import '../../core/components/gradient_fab.dart';
import '../../core/components/bulk_action_bar.dart';
import '../../core/components/bulk_actions.dart';
import '../../core/components/selection_bottom_bar.dart';
import '../../core/components/motion.dart';
import '../../core/components/undo_snackbar.dart';
import '../../core/theme.dart';
import '../../data/providers.dart';
import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../../reminders/reminder_service.dart';
import '../tasks/task_detail_screen.dart';
import '../tasks/task_form_sheet.dart';
import '../tasks/search_filter_screen.dart';
import '../inbox/inbox_screen.dart';
import '../study/flashcards_screen.dart';
import '../../core/design_tokens.dart';

/// One row of the Today list, so the body can be a lazy ListView.builder:
/// the warning card, a section title, or a single task.
sealed class _Entry {
  const _Entry();
}

class _WarningEntry extends _Entry {
  const _WarningEntry(this.warning);

  final Widget warning;
}

class _TitleEntry extends _Entry {
  const _TitleEntry(this.section, this.count);

  final TodaySection section;
  final int count;
}

class _TaskEntry extends _Entry {
  const _TaskEntry(this.task, this.score);

  final Task task;
  final double score;
}

class _StudyEntry extends _Entry {
  const _StudyEntry();
}

class _SuggestionEntry extends _Entry {
  const _SuggestionEntry(this.task);

  final Task task;
}

class _CapacityEntry extends _Entry {
  const _CapacityEntry(this.bar);

  final Widget bar;
}

class _CoachEntry extends _Entry {
  const _CoachEntry();
}

class _HeroEntry extends _Entry {
  const _HeroEntry();
}

class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen>
    with WidgetsBindingObserver {
  bool? _notificationsOn;

  /// The FAB slides away while the list scrolls down and comes back on the
  /// first upward scroll, so it never covers the card being read. A notifier
  /// instead of state: flipping it never rebuilds the list, only the FAB.
  final ValueNotifier<bool> _fabVisible = ValueNotifier<bool>(true);

  /// Tasks picked by a long press, for the bulk actions of design 5.5.
  final Set<String> _selection = {};

  /// Last list loaded by the builder, so the action bar can reach it.
  List<Task> _tasks = const [];

  /// Key of the warning the user closed this session. At most one card
  /// is ever shown (design section 4.4).
  String? _dismissedWarning;

  /// At most one nudge per session about flashcards waiting for review.
  bool _dismissedStudy = false;

  /// The energy suggestion the user closed this session.
  String? _dismissedSuggestionId;

  /// Due flashcard count, loaded once on entry and refreshed after the
  /// review screen pops.
  int _dueCards = 0;

  /// Memoized derivation of the grouped, scored task list. The task stream
  /// hands a new list instance on every write, so identity is a safe key;
  /// a selection tap reuses the result instead of regrouping and resorting
  /// every task again.
  List<Task>? _derivedFrom;
  String? _derivedBlocked;
  int? _derivedMinute;
  Map<TodaySection, List<Task>>? _derivedSections;
  Map<String, double>? _derivedScores;

  void _toggleSelection(String id) {
    HapticFeedback.selectionClick();
    setState(() {
      if (!_selection.remove(id)) _selection.add(id);
    });
  }

  /// Tap on a card: open the task, or toggle it while multi select is on.
  /// Hoisted so a rebuild of the list does not allocate a closure per row.
  void _onTaskTap(Task task) {
    if (_selection.isEmpty) {
      _navigateToDetail(context, task.id);
    } else {
      _toggleSelection(task.id);
    }
  }

  void _onTaskLongPress(Task task) => _toggleSelection(task.id);

  bool _isSelected(Task task) => _selection.contains(task.id);

  void _clearSelection() {
    setState(_selection.clear);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadWarnings();
    _loadDueCards();
    _loadCapacity();
    _loadCoach();
  }

  /// The user's daily minute budget, editable from the capacity bar.
  int _capacityMinutes = 120;

  /// The first-run tip stays until it is dismissed once.
  bool _coachSeen = true;

  Future<void> _loadCoach() async {
    final seen = await ref
        .read(settingsRepositoryProvider)
        .get('coach_today_seen');
    if (!mounted) return;
    setState(() => _coachSeen = seen == '1');
  }

  Future<void> _dismissCoach() async {
    await ref.read(settingsRepositoryProvider).set('coach_today_seen', '1');
    if (mounted) setState(() => _coachSeen = true);
  }

  Future<void> _loadCapacity() async {
    final raw = await ref
        .read(settingsRepositoryProvider)
        .get('daily_capacity_minutes');
    final parsed = int.tryParse(raw ?? '');
    if (!mounted) return;
    setState(
      () => _capacityMinutes = parsed == null ? 120 : parsed.clamp(30, 960),
    );
  }

  Future<void> _editCapacity() async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController(text: '$_capacityMinutes');
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.dailyCapacityTitle),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: l10n.dailyCapacityMinutes),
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
    final parsed = int.tryParse(controller.text.trim());
    controller.dispose();
    if (saved != true || parsed == null || !mounted) return;
    await ref
        .read(settingsRepositoryProvider)
        .set('daily_capacity_minutes', '${parsed.clamp(30, 960)}');
    if (mounted) _loadCapacity();
  }

  /// The opening band of Today: a time aware greeting, the full date and
  /// the size of the open workload on the aurora gradient. It is the first
  /// thing a student sees, so it carries the brand warmth while the list
  /// below stays quiet.
  Widget _hero(
    AppLocalizations l10n,
    List<Task> tasks,
    Map<TodaySection, List<Task>> sections,
  ) {
    final now = DateTime.now();
    final locale = Localizations.localeOf(context).languageCode;
    final greeting = now.hour < 11
        ? l10n.greetingMorning
        : now.hour < 15
        ? l10n.greetingAfternoon
        : now.hour < 19
        ? l10n.greetingEvening
        : l10n.greetingNight;
    final open = tasks.where((task) => task.status != 'done').length;
    final overdue = sections[TodaySection.overdue]?.length ?? 0;
    final dueToday = sections[TodaySection.today]?.length ?? 0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 2),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: AppGradients.aurora,
          borderRadius: AppRadius.heroGeometry,
          boxShadow: AppShadows.floating(Theme.of(context).brightness),
        ),
        child: Stack(
          children: [
            // A check watermark: brand texture without a second image.
            Positioned(
              right: -22,
              top: -26,
              child: Icon(
                Icons.check_rounded,
                size: 112,
                color: Colors.white.withValues(alpha: 0.10),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          greeting,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          DateUtil.formatFullDate(now, locale),
                          style: const TextStyle(
                            fontSize: 19.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            if (dueToday > 0)
                              _heroPill(
                                Icons.today,
                                '${sectionTitle(TodaySection.today, l10n)} · $dueToday',
                              ),
                            if (overdue > 0)
                              _heroPill(
                                Icons.warning_amber_rounded,
                                '${sectionTitle(TodaySection.overdue, l10n)} · $overdue',
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  // The ticket perforation: a dashed seam splits the band
                  // from its stub, so the hero reads as one sprint ticket
                  // instead of a plain gradient card.
                  SizedBox(
                    height: 92,
                    child: CustomPaint(
                      painter: _DashedSeamPainter(),
                      size: Size(1, 92),
                    ),
                  ),
                  const SizedBox(width: 14),
                  // The stub: the open workload as one big tabular number.
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$open',
                        style: const TextStyle(
                          fontSize: 34,
                          height: 1,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -1,
                          color: Colors.white,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.openTasksCount(open),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// One translucent capsule of the hero band. The glass is dark, not
  /// white: white text on a white wash over the gradient would drop below
  /// the AA contrast threshold on the warm end.
  Widget _heroPill(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: Colors.white.withValues(alpha: 0.20)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.white),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  /// A thin bar showing how much of today's budget the open tasks use, or
  /// null when no open task carries an estimate.
  Widget? _capacityBar(List<Task> tasks, DateTime now) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final state = capacityState(
      capacity: _capacityMinutes,
      estimates: [
        for (final task in tasks)
          if (task.status != 'done' && hasStarted(task.startAt, now))
            task.estimateMinutes,
      ],
    );
    if (state.planned == 0) return null;
    final accent = state.over ? colors.error : colors.primary;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Material(
        color: colors.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.mediumGeometry,
          side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.5)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: _editCapacity,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.speed_rounded, size: 16, color: accent),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        state.over
                            ? l10n.dailyCapacityOver(-state.remaining)
                            : l10n.dailyCapacityRemaining(state.remaining),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: state.over ? colors.error : null,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Text(
                        '${state.planned}/${state.capacity}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: accent,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  child: LinearProgressIndicator(
                    value: state.ratio,
                    minHeight: 6,
                    color: state.over ? colors.error : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _loadWarnings();
  }

  /// Loads how many flashcards wait for a review; the banner hides itself
  /// when the count is zero.
  Future<void> _loadDueCards() async {
    final cards = await ref.read(flashcardRepositoryProvider).dueCardsAny();
    if (!mounted) return;
    setState(() => _dueCards = cards.length);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _fabVisible.dispose();
    super.dispose();
  }

  /// The inbox count comes from the live task stream instead of a cached
  /// value, so quick adds on another screen cannot leave it stale.
  Future<void> _loadWarnings() async {
    final on = await ref.read(reminderServiceProvider).notificationsEnabled();
    if (!mounted) return;
    setState(() => _notificationsOn = on);
  }

  Future<void> _openNotificationSettings() async {
    try {
      await const MethodChannel('lekas/platform')
          .invokeMethod<void>('openNotificationSettings');
    } catch (_) {
      // The channel only exists on Android.
    }
    await _loadWarnings();
  }

  /// The one warning card of this screen, or null when there is nothing to
  /// warn about (design section 4.4: permission revoked, busy week, inbox
  /// pile-up; at most one card, and the user can close it).
  Widget? _warningCard(AppLocalizations l10n, List<Task> tasks, DateTime now) {
    if (_notificationsOn == false && _dismissedWarning != 'permission') {
      return _buildWarning(
        key: 'permission',
        icon: Icons.notifications_off,
        message: l10n.warningPermissionRevoked,
        onOpen: _openNotificationSettings,
      );
    }

    // The list itself excludes inbox tasks, so the count comes from its own
    // SQL stream instead of a filter that could never match.
    final inbox = ref.watch(inboxOpenCountProvider).value ?? 0;
    if (inbox >= 5 && _dismissedWarning != 'inbox') {
      return _buildWarning(
        key: 'inbox',
        icon: Icons.inbox,
        message: l10n.warningInboxPile(inbox),
        onOpen: () => Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => const InboxScreen()),
        ),
      );
    }

    final week = tasks.where((task) {
      if (task.status == 'done' || task.deadline == null) return false;
      final deadline = DateTime.fromMillisecondsSinceEpoch(task.deadline!);
      if (deadline.isBefore(DateUtil.startOfDay(now))) return false;
      return deadline.difference(now).inDays <= 7;
    }).length;
    if (week >= 10 && _dismissedWarning != 'week') {
      return _buildWarning(
        key: 'week',
        icon: Icons.calendar_month,
        message: l10n.warningBusyWeek(week),
        onOpen: () => Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => const SearchFilterScreen()),
        ),
      );
    }

    return null;
  }

  Widget _buildWarning({
    required String key,
    required IconData icon,
    required String message,
    required VoidCallback onOpen,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      color: colors.surfaceContainerHigh,
      child: ListTile(
        leading: _bannerIcon(icon, AppColors.accentAmber),
        title: Text(
          l10n.warningTitle,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: colors.onSurface,
          ),
        ),
        subtitle: Text(
          message,
          style: TextStyle(color: colors.onSurfaceVariant),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.close),
          tooltip: l10n.closeLabel,
          onPressed: () => setState(() => _dismissedWarning = key),
        ),
        onTap: onOpen,
      ),
    );
  }

  /// The leading squircle every banner shares: one glyph, one tint, so the
  /// warning, the flashcard nudge and the energy tip read as one family.
  Widget _bannerIcon(IconData icon, Color color) {
    return Container(
      width: 38,
      height: 38,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, size: 20, color: color),
    );
  }

  List<Task> _picked(List<Task> tasks) =>
      tasks.where((task) => _selection.contains(task.id)).toList();

  /// The one-tap bridge into the flashcards: shown only while cards are
  /// due, dismissible for the rest of the session.
  Widget _suggestionBanner(Task task) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      color: colors.secondaryContainer.withValues(alpha: 0.6),
      child: ListTile(
        leading: _bannerIcon(Icons.bolt_outlined, colors.secondary),
        title: Text(
          l10n.energySuggestion,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: colors.onSecondaryContainer,
          ),
        ),
        subtitle: Text(
          task.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: IconButton(
          icon: Icon(Icons.close, color: colors.onSecondaryContainer),
          tooltip: l10n.closeLabel,
          onPressed: () => setState(() => _dismissedSuggestionId = task.id),
        ),
        onTap: () => _navigateToDetail(context, task.id),
      ),
    );
  }

  /// The one-time tip: swipe gestures and multi select, dismissed for good.
  Widget _coachCard(AppLocalizations l10n) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Card(
        color: colors.tertiaryContainer,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 6, 8),
          child: Row(
            children: [
              Icon(
                Icons.swipe_rounded,
                size: 20,
                color: colors.onTertiaryContainer,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.coachToday,
                  style: TextStyle(
                    color: colors.onTertiaryContainer,
                    fontSize: 12.5,
                    height: 1.3,
                  ),
                ),
              ),
              TextButton(
                onPressed: _dismissCoach,
                child: Text(
                  l10n.gotIt,
                  style: TextStyle(
                    color: colors.onTertiaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _studyBanner(AppLocalizations l10n) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      color: colors.primaryContainer.withValues(alpha: 0.7),
      child: ListTile(
        leading: _bannerIcon(Icons.style_outlined, colors.primary),
        title: Text(
          l10n.dueCardsBanner(_dueCards),
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: colors.onPrimaryContainer,
          ),
        ),
        trailing: IconButton(
          icon: Icon(Icons.close, color: colors.onPrimaryContainer),
          tooltip: l10n.closeLabel,
          onPressed: () => setState(() => _dismissedStudy = true),
        ),
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const FlashcardsScreen()),
          );
          await _loadDueCards();
        },
      ),
    );
  }

  /// Swipe right: finish one task and offer undo (design section 5.5).
  Future<void> _completeOne(Task task) async {
    final l10n = AppLocalizations.of(context)!;
    final repository = ref.read(taskRepositoryProvider);
    await repository.markDone(task.id);
    // The schedule follows the task stream (reminderSyncProvider), so it
    // reconciles once the writes settle instead of once per swipe.
    if (!mounted) return;
    setState(() {});
    UndoSnackbar.show(context, l10n.taskCompletedUndo, () async {
      await repository.updateTask(
        task.copyWith(
          status: 'todo',
          completedAt: const Value(null),
          updatedAt: DateTime.now().millisecondsSinceEpoch,
        ),
      );
      if (mounted) setState(() {});
    });
  }

  /// Bulk complete with an undo, as required by design section 5.5. The
  /// shared helper runs the same transaction and banner every other list
  /// uses; clearing first dismisses the action bar at once.
  Future<void> _completeSelected(List<Task> tasks) async {
    final picked = _picked(tasks);
    _clearSelection();
    await BulkActions.complete(context, ref, picked);
  }

  Future<void> _deleteSelected(List<Task> tasks) async {
    final picked = _picked(tasks);
    _clearSelection();
    await BulkActions.softDelete(context, ref, picked);
  }

  Future<void> _pickPriority(List<Task> tasks) async {
    final picked = _picked(tasks);
    await BulkActions.pickPriority(context, ref, picked);
    if (mounted) setState(() {});
  }

  Future<void> _pickSpace(List<Task> tasks) async {
    final picked = _picked(tasks);
    await BulkActions.pickSpace(context, ref, picked);
    if (mounted) setState(() {});
  }

  /// The selection bar shown under the list while rows are picked: it keeps
  /// the shell app bar untouched and puts every action one thumb away.
  Widget _selectionBar(List<Task> tasks) {
    return SelectionBottomBar(
      count: _selection.length,
      child: BulkSelectionBar(
        count: _selection.length,
        onSelectAll: () =>
            setState(() => _selection.addAll(tasks.map((task) => task.id))),
        onComplete: () => _completeSelected(tasks),
        onPriority: () => _pickPriority(tasks),
        onSpace: () => _pickSpace(tasks),
        onDelete: () => _deleteSelected(tasks),
        onClose: _clearSelection,
      ),
    );
  }

  /// Smart snooze choices offered by the left swipe (design section 5.5).
  Future<void> _openSnooze(Task task) async {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final now = DateTime.now();
    final tomorrow7 = now.add(const Duration(days: 1));
    final options = <MapEntry<String, DateTime>>[
      MapEntry(l10n.oneHourLabel, now.add(const Duration(hours: 1))),
      MapEntry(
        l10n.tonight7pmLabel,
        now.hour < 19
            ? DateTime(now.year, now.month, now.day, 19)
            : DateTime(
                now.year,
                now.month,
                now.day,
                19,
              ).add(const Duration(days: 1)),
      ),
      MapEntry(
        l10n.tomorrow7amLabel,
        DateTime(tomorrow7.year, tomorrow7.month, tomorrow7.day, 7),
      ),
      MapEntry(l10n.weekendLabel, _nextSaturdayAt(now, 9)),
    ];

    final chosen = await showModalBottomSheet<DateTime>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                task.title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            for (final option in options)
              ListTile(
                leading: const Icon(Icons.snooze),
                title: Text(option.key),
                subtitle: Text(DateUtil.formatDateTime(option.value, locale)),
                onTap: () => Navigator.pop(sheetContext, option.value),
              ),
            ListTile(
              leading: const Icon(Icons.edit_calendar),
              title: Text(l10n.pickTimeLabel),
              onTap: () async {
                final date = await showDatePicker(
                  context: sheetContext,
                  initialDate: now,
                  firstDate: now,
                  lastDate: now.add(const Duration(days: 365)),
                );
                if (date == null || !sheetContext.mounted) return;
                final time = await showTimePicker(
                  context: sheetContext,
                  initialTime: TimeOfDay.fromDateTime(now),
                );
                if (time == null) return;
                if (!sheetContext.mounted) return;
                Navigator.pop(
                  sheetContext,
                  DateTime(
                    date.year,
                    date.month,
                    date.day,
                    time.hour,
                    time.minute,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
    if (chosen == null || !mounted) return;
    // Tunda moves the reminder only, never the deadline (design 5.5).
    await ref.read(reminderServiceProvider).snoozeTaskAt(task.id, chosen);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.snoozeSet(DateUtil.formatTime(chosen, locale))),
      ),
    );
  }

  /// The next Saturday at [hour], never today (design section 5.5).
  DateTime _nextSaturdayAt(DateTime from, int hour) {
    final ahead = (DateTime.saturday - from.weekday + 7) % 7;
    final day = from.add(Duration(days: ahead == 0 ? 7 : ahead));
    return DateTime(day.year, day.month, day.day, hour);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final repo = ref.watch(taskRepositoryProvider);
    final blocked = ref.watch(blockedTaskIdsProvider);

    final selecting = _selection.isNotEmpty;

    // The shell app bar carries the tab title and the drawer; the list
    // only provides its body, its FAB and, while rows are picked, the
    // selection bar along the bottom.
    return Scaffold(
      body: StreamBuilder<List<Space>>(
        stream: ref
            .watch(spaceRepositoryProvider)
            .watchSpaces(includeArchived: true),
        builder: (context, spaceSnapshot) {
          final spaceNames = <String, String>{
            for (final space in spaceSnapshot.data ?? const <Space>[])
              space.id: space.name,
          };
          return StreamBuilder<List<Task>>(
            stream: repo.watchTasks(includeInbox: false),
            builder: (context, snapshot) {
              // The waiting set arrives on its own stream: without it the
              // first frames would group blocked tasks by their date instead
              // of under Waiting (design section 5.27).
              if (snapshot.connectionState == ConnectionState.waiting ||
                  !blocked.hasValue) {
                return const Center(child: CircularProgressIndicator());
              }
              final blockedIds = blocked.value?.toSet() ?? const <String>{};
              final allTasks = snapshot.data ?? [];
              _tasks = allTasks;
              final now = DateTime.now();

              final blockedKey = (blockedIds.toList()..sort()).join(',');
              final minute = now.millisecondsSinceEpoch ~/ 60000;
              final Map<TodaySection, List<Task>> sections;
              final Map<String, double> scoresById;
              if (identical(allTasks, _derivedFrom) &&
                  blockedKey == _derivedBlocked &&
                  minute == _derivedMinute) {
                sections = _derivedSections!;
                scoresById = _derivedScores!;
              } else {
                sections = {};
                scoresById = {};
                for (final task in allTasks) {
                  // A finished task leaves Today entirely; it lives in the task
                  // list and the completed log, not in the open workload.
                  if (task.status == 'done') continue;
                  // Work that has not started yet waits for its start date.
                  if (!hasStarted(task.startAt, now)) continue;
                  // Design section 5.24: today's focus gets its own group, 5.9
                  // pins come next, and everything else follows the score.
                  final section = isFocusOnDay(task.focusDate, now)
                      ? TodaySection.focus
                      : task.pinned
                      ? TodaySection.pinned
                      : _classifyTask(task, now, blockedIds);
                  sections.putIfAbsent(section, () => []).add(task);
                }

                sections.forEach((section, tasks) {
                  // The score only depends on the task and the current minute,
                  // so it is computed once per task, kept for the row widget,
                  // and never recomputed while the card is on screen;
                  // recomputing it inside the comparison ran it twice per pair
                  // the sort compares.
                  final scores = <String, double>{
                    for (final task in tasks)
                      task.id: urgencyScore(
                        now: now,
                        deadline: task.deadline != null
                            ? DateTime.fromMillisecondsSinceEpoch(
                                task.deadline!,
                              )
                            : null,
                        priority: task.priority,
                        weightPercent: task.weightPercent,
                        estimateMinutes: task.estimateMinutes,
                      ),
                  };
                  scoresById.addAll(scores);
                  tasks.sort((a, b) => scores[b.id]!.compareTo(scores[a.id]!));
                });
                _derivedFrom = allTasks;
                _derivedBlocked = blockedKey;
                _derivedMinute = minute;
                _derivedSections = sections;
                _derivedScores = scoresById;
              }

              if (allTasks.isEmpty) {
                final warning = _warningCard(l10n, allTasks, now);
                final study = _dueCards > 0 && !_dismissedStudy;
                return ListView(
                  children: [
                    FadeSlideIn(
                      index: 0,
                      offset: 14,
                      child: _hero(l10n, allTasks, sections),
                    ),
                    ?warning,
                    if (study) _studyBanner(l10n),
                    if (warning == null && !study)
                      const SizedBox(height: 320, child: _EmptyToday())
                    else
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Center(child: Text(l10n.emptyToday)),
                      ),
                  ],
                );
              }

              final warning = _warningCard(l10n, allTasks, now);

              // One flat row list: the warning, then a title and one entry per
              // task of every non empty section. A lazy ListView.builder walks
              // this, so a long list only lays out the cards on screen instead
              // of building every one of them on each rebuild.
              final suggestion = suggestByEnergy(
                allTasks.where((task) => hasStarted(task.startAt, now)),
                now,
              );
              final capacity = _capacityBar(allTasks, now);
              final entries = <_Entry>[
                const _HeroEntry(),
                if (!_coachSeen) const _CoachEntry(),
                if (warning != null) _WarningEntry(warning),
                if (capacity != null) _CapacityEntry(capacity),
                if (_dueCards > 0 && !_dismissedStudy) const _StudyEntry(),
                if (suggestion != null &&
                    _dismissedSuggestionId != suggestion.id)
                  _SuggestionEntry(suggestion),
                for (final section in const [
                  TodaySection.pinned,
                  TodaySection.focus,
                  TodaySection.overdue,
                  TodaySection.doing,
                  TodaySection.today,
                  TodaySection.thisWeek,
                  TodaySection.upcoming,
                  TodaySection.waiting,
                  TodaySection.someday,
                ])
                  if (sections[section]?.isNotEmpty ?? false) ...[
                    _TitleEntry(section, sections[section]!.length),
                    for (final task in sections[section]!)
                      _TaskEntry(task, scoresById[task.id]!),
                  ],
              ];

              return NotificationListener<UserScrollNotification>(
                onNotification: (notification) {
                  final visible =
                      notification.direction != ScrollDirection.reverse;
                  if (visible != _fabVisible.value) {
                    _fabVisible.value = visible;
                  }
                  return false;
                },
                child: ListView.builder(
                  // Bottom padding keeps the last card clear of the FAB instead
                  // of hiding behind it while scrolling to the end.
                  padding: const EdgeInsets.only(bottom: 88),
                  addAutomaticKeepAlives: false,
                  itemCount: entries.length,
                  itemBuilder: (context, index) {
                    final entry = entries[index];
                    return switch (entry) {
                      _HeroEntry() => KeyedSubtree(
                        key: const ValueKey('today-hero'),
                        child: FadeSlideIn(
                          index: 0,
                          offset: 14,
                          child: _hero(l10n, allTasks, sections),
                        ),
                      ),
                      _WarningEntry(:final warning) => KeyedSubtree(
                        key: const ValueKey('today-warning'),
                        child: warning,
                      ),
                      _StudyEntry() => KeyedSubtree(
                        key: const ValueKey('today-study'),
                        child: _studyBanner(l10n),
                      ),
                      _SuggestionEntry(:final task) => KeyedSubtree(
                        key: ValueKey('today-suggestion:${task.id}'),
                        child: _suggestionBanner(task),
                      ),
                      _CapacityEntry(:final bar) => KeyedSubtree(
                        key: const ValueKey('today-capacity'),
                        child: bar,
                      ),
                      _CoachEntry() => KeyedSubtree(
                        key: const ValueKey('today-coach'),
                        child: _coachCard(l10n),
                      ),
                      _TitleEntry(:final section, :final count) =>
                        TaskSectionHeader(
                          key: ValueKey('today-title:$section'),
                          section: section,
                          count: count,
                        ),
                      _TaskEntry(:final task, :final score) => FadeSlideIn(
                        index: index,
                        child: TaskCard(
                          key: ValueKey('today-task:${task.id}'),
                          task: task,
                          now: now,
                          locale: locale,
                          score: score,
                          selected: _isSelected(task),
                          enableHero: true,
                          spaceLabel: task.spaceId == null
                              ? null
                              : spaceNames[task.spaceId],
                          onTaskTap: _onTaskTap,
                          onTaskDone: _completeOne,
                          onTaskSnooze: _openSnooze,
                          onTaskLongPress: _onTaskLongPress,
                        ),
                      ),
                    };
                  },
                ),
              );
            },
          );
        },
      ),
      bottomNavigationBar: selecting ? _selectionBar(_tasks) : null,
      floatingActionButton: selecting
          ? null
          : AnimatedBuilder(
              animation: _fabVisible,
              builder: (context, child) {
                final visible = _fabVisible.value;
                return IgnorePointer(
                  ignoring: !visible,
                  child: AnimatedSlide(
                    duration: motionDuration(context, AppMotion.normal),
                    curve: AppMotion.ease,
                    offset: visible ? Offset.zero : const Offset(0, 1.4),
                    child: AnimatedScale(
                      duration: motionDuration(context, AppMotion.fast),
                      scale: visible ? 1 : 0.6,
                      child: GradientFabExtended(
                        onPressed: () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            builder: (_) => const TaskFormSheet(),
                          );
                        },
                        icon: const Icon(Icons.add),
                        label: Text(l10n.addTask),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _navigateToDetail(BuildContext context, String taskId) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TaskDetailScreen(taskId: taskId)),
    );
  }

  TodaySection _classifyTask(Task task, DateTime now, Set<String> blocked) {
    if (task.status == 'doing') return TodaySection.doing;
    if (task.status == 'done') return TodaySection.someday;

    // Design section 5.27: a task with an unfinished prerequisite waits in
    // its own section whatever its date says, because it cannot be acted
    // on yet.
    if (blocked.contains(task.id)) return TodaySection.waiting;

    if (task.deadline == null) return TodaySection.someday;

    final deadline = DateTime.fromMillisecondsSinceEpoch(task.deadline!);
    final daysLeft = deadline.difference(now).inDays;

    if (deadline.isBefore(DateUtil.startOfDay(now))) {
      return TodaySection.overdue;
    }
    if (daysLeft <= 1) {
      return TodaySection.today;
    }
    if (daysLeft <= 7) {
      return TodaySection.thisWeek;
    }
    return TodaySection.upcoming;
  }
}

/// The empty Today screen: the shared empty state, so Today reads the same
/// as every other empty list in the app.
class _EmptyToday extends StatelessWidget {
  const _EmptyToday();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EmptyState(message: l10n.emptyToday, icon: Icons.task_alt_rounded);
  }
}

/// Draws the dashed seam of the Today hero ticket: short vertical dashes
/// stacked along the seam, so the band reads as one ticket cut in two.
class _DashedSeamPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: 0.7);
    var y = 1.0;
    while (y < size.height - 1) {
      canvas.drawLine(Offset(0.5, y), Offset(0.5, y + 2), paint);
      y += 7;
    }
  }

  @override
  bool shouldRepaint(_DashedSeamPainter oldDelegate) => false;
}
