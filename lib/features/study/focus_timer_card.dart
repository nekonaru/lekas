import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../data/models.dart';
import '../../data/providers.dart';
import '../../domain/focus.dart';
import '../../l10n/app_localizations.dart';
import '../../reminders/reminder_service.dart';
import '../../core/design_tokens.dart';

/// The Pomodoro-style focus timer that finally records focus sessions
/// (the table has existed since schema 1, but nothing wrote to it).
/// A session ties to one focus task; ending under 30 seconds discards it.
class FocusTimerCard extends ConsumerStatefulWidget {
  const FocusTimerCard({super.key, required this.focusTaskId});

  /// Null when no focus task is picked; the timer then stays disabled.
  final String? focusTaskId;

  @override
  ConsumerState<FocusTimerCard> createState() => _FocusTimerCardState();
}

class _FocusTimerCardState extends ConsumerState<FocusTimerCard>
    with WidgetsBindingObserver {
  int _workMinutes = 25;
  int _breakMinutes = 5;
  Timer? _ticker;
  late int _remainingSeconds = _workMinutes * 60;
  bool _running = false;
  bool _onBreak = false;
  DateTime? _startedAt;

  /// Wall-clock end of the running phase. The display is derived from it, so
  /// a ticker throttled in the background never makes the timer drift.
  DateTime? _phaseEndsAt;

  /// Work and break lengths saved while the timer was running.
  int? _pendingWorkMinutes;
  int? _pendingBreakMinutes;

  /// The reminder service, kept from init so dispose can cancel the ongoing
  /// notification without touching ref.
  ReminderService? _reminders;

  /// Last minute shown in the ongoing notification, so it is refreshed once
  /// per minute instead of once per tick.
  int? _ongoingMinute;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _reminders = ref.read(reminderServiceProvider);
    _loadSettings();
  }

  /// The ongoing notification mirrors the running phase: visible while it
  /// runs, gone when it stops. Updated once a minute, silently.
  void _syncOngoingNotification() {
    final service = _reminders;
    if (service == null) return;
    if (!_running) {
      _ongoingMinute = null;
      unawaited(service.cancelOngoingFocus());
      return;
    }
    final left = _remainingFromClock();
    final minute = left ~/ 60;
    if (minute == _ongoingMinute) return;
    _ongoingMinute = minute;
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    unawaited(service.showOngoingFocus(
      // The break is not a focus session, and the shade should not say it is.
      title: _onBreak ? l10n.breakOngoingTitle : l10n.focusOngoingTitle,
      body: l10n.focusOngoingBody(_format(left)),
    ));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _running) {
      _syncFromClock();
    } else if (state == AppLifecycleState.paused) {
      _saveDraft();
    }
  }

  /// Re-reads the phase from the clock: completes it when the time already
  /// ran out while the app was away.
  void _syncFromClock() {
    final left = _remainingFromClock();
    if (left <= 0) {
      _ticker?.cancel();
      _complete();
      return;
    }
    if (mounted) setState(() => _remainingSeconds = left);
  }

  int _remainingFromClock() {
    final end = _phaseEndsAt;
    if (end == null) return _remainingSeconds;
    return secondsLeft(endsAt: end, now: DateTime.now());
  }

  /// Persists the running phase so a process kill does not lose it. Best
  /// effort: a failed write only costs the restore.
  Future<void> _saveDraft() async {
    final settings = ref.read(settingsRepositoryProvider);
    if (!_running) {
      await settings.set('focus_draft', '');
      return;
    }
    final end = _phaseEndsAt;
    if (end == null || widget.focusTaskId == null) return;
    await settings.set(
      'focus_draft',
      '${widget.focusTaskId}|${_onBreak ? 1 : 0}|'
          '${_startedAt?.millisecondsSinceEpoch ?? 0}|'
          '${end.millisecondsSinceEpoch}',
    );
  }

  Future<void> _loadSettings() async {
    final settings = ref.read(settingsRepositoryProvider);
    final work = int.tryParse(await settings.get('focus_work_minutes') ?? '');
    final rest = int.tryParse(await settings.get('focus_break_minutes') ?? '');
    final draft = await settings.get('focus_draft');
    if (!mounted) return;
    var restored = false;
    setState(() {
      _workMinutes = (work ?? 25).clamp(5, 120);
      _breakMinutes = (rest ?? 5).clamp(1, 60);
      if (!_running) _remainingSeconds = _workMinutes * 60;
      // A phase saved before a process kill resumes where it was, but only
      // for the same focus task and only while it has time left.
      final parts = draft == null ? const <String>[] : draft.split('|');
      if (parts.length == 4 && parts[0] == widget.focusTaskId) {
        final endsAt = int.tryParse(parts[3]);
        final startedAt = int.tryParse(parts[2]);
        if (endsAt != null &&
            endsAt > DateTime.now().millisecondsSinceEpoch) {
          _onBreak = parts[1] == '1';
          _startedAt = startedAt == null || startedAt == 0
              ? null
              : DateTime.fromMillisecondsSinceEpoch(startedAt);
          _phaseEndsAt = DateTime.fromMillisecondsSinceEpoch(endsAt);
          _remainingSeconds =
              secondsLeft(endsAt: _phaseEndsAt!, now: DateTime.now());
          _running = true;
          restored = true;
        }
      }
    });
    if (restored) _startTicker();
  }

  Future<void> _editSettings() async {
    final l10n = AppLocalizations.of(context)!;
    final workController = TextEditingController(text: '$_workMinutes');
    final breakController = TextEditingController(text: '$_breakMinutes');
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.timerSettings),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: workController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: l10n.workMinutes,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: breakController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: l10n.breakMinutes,
                border: const OutlineInputBorder(),
              ),
            ),
          ],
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
    final work = int.tryParse(workController.text.trim());
    final rest = int.tryParse(breakController.text.trim());
    workController.dispose();
    breakController.dispose();
    if (saved != true || !mounted) return;
    final nextWork = (work ?? _workMinutes).clamp(5, 120);
    final nextBreak = (rest ?? _breakMinutes).clamp(1, 60);
    final settings = ref.read(settingsRepositoryProvider);
    await settings.set('focus_work_minutes', '$nextWork');
    await settings.set('focus_break_minutes', '$nextBreak');
    if (!mounted) return;
    // Changing the length while a timer is running would desync progress
    // and elapsed time, so the values are kept and applied when the phase
    // ends (reset, completion or the end of the break).
    if (!_running) {
      setState(() {
        _workMinutes = nextWork;
        _breakMinutes = nextBreak;
        _remainingSeconds = _workMinutes * 60;
      });
    } else {
      setState(() {
        _pendingWorkMinutes = nextWork;
        _pendingBreakMinutes = nextBreak;
      });
    }
  }

  /// Applies a length saved while the timer was running.
  void _applyPendingLengths() {
    final work = _pendingWorkMinutes;
    final rest = _pendingBreakMinutes;
    if (work == null && rest == null) return;
    _workMinutes = work ?? _workMinutes;
    _breakMinutes = rest ?? _breakMinutes;
    _pendingWorkMinutes = null;
    _pendingBreakMinutes = null;
  }

  @override
  void dispose() {
    _ticker?.cancel();
    // No ref here: the service was kept from init, and a timer that leaves
    // the screen must not leave its ongoing notification behind.
    unawaited(_reminders?.cancelOngoingFocus() ?? Future<void>.value());
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  int get _selectedSeconds => _workMinutes * 60;
  int get _breakSeconds => _breakMinutes * 60;
  int get _durationSeconds => _onBreak ? _breakSeconds : _selectedSeconds;
  int get _elapsedSeconds => _durationSeconds - _remainingSeconds;

  String _format(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  void _pickPreset(int minutes) {
    if (_running || _onBreak) return;
    setState(() {
      _workMinutes = minutes;
      _remainingSeconds = minutes * 60;
      _startedAt = null;
    });
  }

  /// The shared one-second ticker for both focus and break phases. It only
  /// wakes the UI; the remaining time always comes from [_phaseEndsAt].
  void _startTicker() {
    _ticker?.cancel();
    _phaseEndsAt ??= DateTime.now().add(Duration(seconds: _remainingSeconds));
    _ticker = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final left = _remainingFromClock();
      if (left <= 0) {
        timer.cancel();
        _complete();
        return;
      }
      setState(() => _remainingSeconds = left);
      _syncOngoingNotification();
    });
  }

  void _start() {
    final l10n = AppLocalizations.of(context)!;
    if (widget.focusTaskId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.focusNeedsTask)),
      );
      return;
    }
    setState(() {
      _running = true;
      _startedAt ??= DateTime.now();
      _phaseEndsAt = DateTime.now().add(Duration(seconds: _remainingSeconds));
    });
    HapticFeedback.selectionClick();
    _startTicker();
    _syncOngoingNotification();
  }

  void _resume() {
    setState(() {
      _running = true;
      _phaseEndsAt = DateTime.now().add(Duration(seconds: _remainingSeconds));
    });
    HapticFeedback.selectionClick();
    _startTicker();
    _syncOngoingNotification();
  }

  void _pause() {
    _ticker?.cancel();
    final left = _remainingFromClock();
    setState(() {
      _remainingSeconds = left;
      _running = false;
      _phaseEndsAt = null;
    });
    HapticFeedback.selectionClick();
    _saveDraft();
    _syncOngoingNotification();
  }

  void _reset() {
    _ticker?.cancel();
    setState(() {
      _applyPendingLengths();
      _running = false;
      _onBreak = false;
      _remainingSeconds = _selectedSeconds;
      _startedAt = null;
      _phaseEndsAt = null;
    });
    _saveDraft();
    _syncOngoingNotification();
  }

  /// When the break ends, simply return to a fresh focus timer.
  Future<void> _complete() async {
    if (_onBreak) {
      HapticFeedback.heavyImpact();
      if (!mounted) return;
      setState(() {
        // The break is over: a length saved during it applies now.
        _applyPendingLengths();
        _onBreak = false;
        _running = false;
        _remainingSeconds = _selectedSeconds;
        _startedAt = null;
        _phaseEndsAt = null;
      });
      _saveDraft();
      _syncOngoingNotification();
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    HapticFeedback.heavyImpact();
    final taskId = widget.focusTaskId;
    final startedAt = _startedAt?.millisecondsSinceEpoch ??
        DateTime.now().subtract(Duration(seconds: _selectedSeconds)).millisecondsSinceEpoch;
    if (taskId != null) {
      try {
        await ref.read(focusSessionRepositoryProvider).insertFocusSession(
              FocusSession(
                id: const Uuid().v4(),
                taskId: taskId,
                startedAt: startedAt,
                durationSec: _selectedSeconds,
              ),
            );
      } catch (error) {
        // The timer still moves on to its break; only the log row is lost.
        debugPrint('focus session save failed: $error');
      }
    }
    if (!mounted) return;
    // Reward a finished session with an automatic five-minute break.
    setState(() {
      _onBreak = true;
      _running = true;
      _remainingSeconds = _breakSeconds;
      _startedAt = null;
      _phaseEndsAt = DateTime.now().add(Duration(seconds: _breakSeconds));
    });
    _startTicker();
    _syncOngoingNotification();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.focusSessionSaved)),
    );
  }

  Future<void> _endEarly() async {
    final l10n = AppLocalizations.of(context)!;
    final elapsed = _elapsedSeconds;
    _ticker?.cancel();
    setState(() {
      _running = false;
      _phaseEndsAt = null;
    });
    _syncOngoingNotification();
    if (elapsed >= 30) {
      final taskId = widget.focusTaskId;
      var saved = true;
      if (taskId != null) {
        try {
          await ref.read(focusSessionRepositoryProvider).insertFocusSession(
                FocusSession(
                  id: const Uuid().v4(),
                  taskId: taskId,
                  startedAt: _startedAt?.millisecondsSinceEpoch ??
                      DateTime.now().millisecondsSinceEpoch,
                  durationSec: elapsed,
                ),
              );
        } catch (error) {
          saved = false;
          debugPrint('focus session save failed: $error');
        }
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(saved ? l10n.focusSessionSaved : l10n.saveFailed),
          ),
        );
      }
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.focusSessionTooShort)),
      );
    }
    if (!mounted) return;
    setState(() {
      _remainingSeconds = _selectedSeconds;
      _startedAt = null;
    });
    _saveDraft();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final canInteract = widget.focusTaskId != null;
    final progress = 1 - (_remainingSeconds / _durationSeconds);
    final accent = _onBreak ? AppColors.accentAmber : colors.primary;

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Material(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(
                    _onBreak ? Icons.local_cafe_outlined : Icons.timer_outlined,
                    size: 18,
                    color: accent,
                  ),
                  const SizedBox(width: 8),
                  // The title shrinks and the presets scroll: four chips plus
                  // the tune button overflowed a 360dp phone.
                  Expanded(
                    child: Text(
                      (_onBreak ? l10n.breakTimerTitle : l10n.focusTimerTitle)
                          .toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.3,
                        color: accent,
                      ),
                    ),
                  ),
                  if (!_onBreak)
                    Flexible(
                      flex: 2,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (final minutes in <int>{
                              15,
                              25,
                              45,
                              _workMinutes,
                            }.toList()
                              ..sort())
                              Padding(
                                padding: const EdgeInsets.only(left: 6),
                                child: ChoiceChip(
                                  label: Text('$minutes'),
                                  selected: _workMinutes == minutes,
                                  onSelected: _running
                                      ? null
                                      : (_) => _pickPreset(minutes),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  IconButton(
                    icon: const Icon(Icons.tune_outlined, size: 18),
                    tooltip: l10n.timerSettings,
                    onPressed: _editSettings,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.center,
                child: Text(
                  _format(_remainingSeconds),
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                ),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _onBreak
                          ? (_running ? _pause : _resume)
                          : (canInteract ? (_running ? _pause : _start) : _start),
                      icon: Icon(
                        _running ? Icons.pause : Icons.play_arrow_rounded,
                      ),
                      label: Text(
                        _running
                            ? l10n.pauseFocus
                            : (_remainingSeconds != _selectedSeconds &&
                                    _remainingSeconds != 0
                                ? l10n.resumeFocus
                                : l10n.startFocus),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Icon actions instead of labelled ones: the primary
                  // button was squeezed below its own content at 360dp.
                  IconButton.filledTonal(
                    onPressed: _reset,
                    tooltip: l10n.resetFocus,
                    icon: const Icon(Icons.refresh),
                  ),
                  if (_onBreak) ...[
                    const SizedBox(width: 4),
                    IconButton(
                      onPressed: _complete,
                      tooltip: l10n.skipBreak,
                      icon: const Icon(Icons.skip_next),
                    ),
                  ] else if (_elapsedSeconds > 0) ...[
                    const SizedBox(width: 4),
                    IconButton(
                      onPressed: _endEarly,
                      tooltip: l10n.endFocusEarly,
                      icon: const Icon(Icons.stop_circle_outlined),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
