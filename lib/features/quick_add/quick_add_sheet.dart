import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../data/models.dart';
import '../../data/parsed_task_extras.dart';
import '../../data/providers.dart';
import '../../core/theme.dart';
import '../../core/design_tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../parser/parser_service.dart';
import '../../reminders/reminder_service.dart';
import '../../voice/voice_input.dart';
import '../share_intake/share_intake_screen.dart';

/// Quick Add (design section 6.1): one text field, a live parse result and
/// tappable chips so nothing guessed by the parser is saved in silence.
class QuickAddSheet extends ConsumerStatefulWidget {
  const QuickAddSheet({super.key, this.initialText = '', this.startVoice = false});

  /// Text the sheet opens with, so the voice screen can hand over what it
  /// heard (design section 7.1).
  final String initialText;

  /// Starts a speech session as soon as the sheet is up.
  final bool startVoice;

  @override
  ConsumerState<QuickAddSheet> createState() => _QuickAddSheetState();
}

class _QuickAddSheetState extends ConsumerState<QuickAddSheet> {
  final TextEditingController _controller = TextEditingController();

  List<Map<String, String>> _spaces = const [];
  ParserService? _parser;

  String? _title;
  DateTime? _deadline;
  String? _spaceId;
  String? _spaceName;
  String? _type;
  int _priority = 1;
  bool _isGroup = false;

  // Keeps a manually picked value while the user keeps typing.
  bool _deadlineTouched = false;
  bool _spaceTouched = false;
  bool _typeTouched = false;
  bool _saving = false;

  /// Repeat from the last saved task (design section 7.16): the source
  /// task, the clock time it carried, and whether the "Ulangi" chip has
  /// anything at all to copy.
  Task? _latest;
  TimeOfDay? _repeatTime;
  bool _hasRepeatSource = false;

  /// History suggestion (design section 7.16): the old tasks worth
  /// copying from, the match currently offered while typing, what a tap
  /// copied into the draft, and the title the user threw away so the
  /// same offer does not come back on every keystroke.
  List<_HistoryTask> _history = const [];
  _HistoryTask? _suggestion;
  List<String>? _copiedSubtasks;
  int? _copiedEstimate;
  String? _dismissedSuggestion;

  /// The full parse result behind the extra chips of design section 7.15,
  /// and the chips the user has already dismissed for this text.
  ParsedTask? _parsed;
  final Set<String> _dismissed = <String>{};

  /// Voice input (design section 7.1): the recognizer is shared by this
  /// sheet and the voice screen, and the text typed before the session is
  /// kept in front of whatever is recognized.
  final VoiceInput _voice = VoiceInput();
  bool _listening = false;
  /// The recognized text currently inserted in the field. Replacing only
  /// this slice on the next partial leaves anything typed meanwhile alone.
  String _voiceSegment = '';

  /// Settling time between the last keystroke and the parse of the chips.
  Timer? _debounce;

  static const Duration kQuickAddParseDebounce = Duration(milliseconds: 150);

  @override
  void initState() {
    super.initState();
    _controller.addListener(_reparse);
    if (widget.initialText.isNotEmpty) _controller.text = widget.initialText;
    _load();
    if (widget.startVoice) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _toggleVoice());
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _voice.cancel();
    _controller.removeListener(_reparse);
    _controller.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    // Repositories are captured before the first await: touching ref after
    // an await can run after the sheet was closed (StateError in Riverpod).
    final repository = ref.read(spaceRepositoryProvider);
    final taskRepository = ref.read(taskRepositoryProvider);
    final subtaskRepository = ref.read(subtaskRepositoryProvider);
    final spaces = await repository.getSpaces();
    final aliasesBySpace = await repository.getAllAliases();
    final loaded = <Map<String, String>>[
      for (final space in spaces)
        {
          'id': space.id,
          'name': space.name,
          'code': space.code ?? '',
          'aliases': (aliasesBySpace[space.id] ?? const <String>[]).join(','),
        },
    ];
    // Design section 7.16: the chip is only offered when the newest task
    // actually carries a space, a type or a deadline time to copy.
    final latest = await taskRepository.getLatestTask();
    // Design section 7.16: old tasks that carry subtasks or an estimate,
    // the raw material of the "saran dari riwayat" chip, read once here
    // instead of on every keystroke.
    final historyTasks = await taskRepository.getTasks(includeInbox: true);
    final subtaskTitles = await subtaskRepository.getSubtaskTitlesByTask();
    final history = <_HistoryTask>[];
    for (final task in historyTasks) {
      final subtasks = subtaskTitles[task.id] ?? const <String>[];
      final estimate = task.estimateMinutes;
      if (subtasks.isEmpty && (estimate == null || estimate <= 0)) continue;
      history.add(_HistoryTask(
        title: task.title,
        tokens: _tokenize(task.title),
        subtasks: subtasks,
        estimate: estimate,
      ));
    }
    if (!mounted) return;
    setState(() {
      _spaces = loaded;
      _parser = ParserService.forSpaces(loaded);
      _latest = latest;
      _hasRepeatSource = latest != null &&
          (latest.spaceId != null ||
              latest.type != null ||
              latest.deadline != null);
      _history = history;
    });
    _reparse();
  }

  void _reparse() {
    // The chips follow the text, but a keystroke used to run the whole
    // parse and rebuild on every character. The parse now waits for a
    // short pause; the save button always parses what is in the field.
    _debounce?.cancel();
    _debounce = Timer(kQuickAddParseDebounce, () {
      if (!mounted) return;
      _reparseNow();
    });
  }

  void _reparseNow() {
    final parser = _parser;
    if (parser == null) return;
    final text = _controller.text;
    if (text.trim().isEmpty) {
      setState(() {
        _title = null;
        _parsed = null;
        _dismissed.clear();
        _suggestion = null;
        if (!_deadlineTouched) _deadline = _repeatDeadline(null);
        if (!_spaceTouched) {
          _spaceId = null;
          _spaceName = null;
        }
        if (!_typeTouched) _type = null;
      });
      return;
    }
    // The active language decides which dictionary leads (design section
    // 8.5); until the setting is loaded the parser falls back to Indonesian.
    final language =
        ref.read(localeProvider).value?.languageCode ?? 'id';
    final parsed = parser.parse(text, locale: language);
    // Design section 7.16: while the typed title resembles an old one,
    // offer that task's subtasks and estimate. Nothing is offered once
    // something was copied or the same offer was thrown away.
    var suggestion = _copiedSubtasks == null && _copiedEstimate == null
        ? _findSuggestion(text)
        : null;
    if (suggestion?.title == _dismissedSuggestion) suggestion = null;
    setState(() {
      _parsed = parsed;
      _title = parsed.title;
      _suggestion = suggestion;
      if (!_deadlineTouched) _deadline = _repeatDeadline(parsed.deadline);
      if (!_spaceTouched) {
        _spaceId = parsed.spaceId;
        _spaceName = _nameOf(parsed.spaceId);
      }
      if (!_typeTouched) _type = parsed.type;
      _priority = parsed.priority;
      _isGroup = parsed.isGroup;
    });
  }

  /// Toggles the microphone of design section 7.1: the recognized sentence
  /// lands in the text field, so the parser turns it into chips right away.
  Future<void> _toggleVoice() async {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) return;
    if (_listening) {
      await _voice.stop();
      if (mounted) setState(() => _listening = false);
      return;
    }

    final language =
        ref.read(localeProvider).value?.languageCode ?? 'id';
    _voiceSegment = '';
    final started = await _voice.start(
      localeId: language == 'id' ? 'id_ID' : 'en_US',
      onText: _onVoiceText,
      onError: _onVoiceError,
    );
    if (!mounted) return;
    if (started) {
      setState(() => _listening = true);
    } else {
      _showMessage(l10n.micUnavailable);
    }
  }

  /// Writes the recognized sentence behind the text already there, so the
  /// user can keep typing while the session runs. Only the previous voice
  /// slice is replaced on each partial result.
  void _onVoiceText(String text, bool isFinal) {
    if (!mounted) return;
    final heard = text.trim();
    final current = _controller.text;
    final prefix = _voiceSegment.isEmpty
        ? current
        : current.endsWith(_voiceSegment)
            ? current.substring(0, current.length - _voiceSegment.length)
            : current;
    final next =
        heard.isEmpty ? prefix : (prefix.isEmpty ? heard : '$prefix $heard');
    _voiceSegment = heard;
    if (current != next) {
      _controller.text = next;
      _controller.selection =
          TextSelection.collapsed(offset: _controller.text.length);
    }
    if (isFinal) setState(() => _listening = false);
  }

  void _onVoiceError(String errorCode, bool permanent) {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    if (l10n == null) return;
    setState(() => _listening = false);
    _showMessage(errorCode == 'error_permission'
        ? l10n.micPermissionDenied
        : l10n.micUnavailable);
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// Design section 7.16: the Tempel (Paste) button reads the clipboard
  /// only after this tap, turns every non-empty line into one candidate
  /// and opens the checklist screen of design section 6.2. The sheet never
  /// touches the clipboard by itself.
  Future<void> _paste() async {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) return;
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final lines = (data?.text ?? '')
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .take(kMaxShareCandidates)
        .toList();
    if (lines.isEmpty) {
      _showMessage(l10n.clipboardEmpty);
      return;
    }
    if (!mounted) return;
    final saved = await Navigator.push<int>(
      context,
      MaterialPageRoute(
        builder: (_) => ShareIntakeScreen(
          message: lines.join('\n'),
          lines: lines,
        ),
      ),
    );
    // Candidates were saved from the checklist screen: close the sheet too,
    // the text field still holds whatever was typed before the paste.
    if (saved == null || saved == 0 || !mounted) return;
    Navigator.pop(context, true);
  }

  String? _nameOf(String? id) {
    if (id == null) return null;
    for (final space in _spaces) {
      if (space['id'] == id) return space['name'];
    }
    return null;
  }

  /// True while the chip behind [id] has not been dismissed, so a value
  /// the user threw away never reaches the saved task.
  bool _stillWanted(String id) => !_dismissed.contains(id);

  void _dismiss(String id) => setState(() => _dismissed.add(id));

  /// The chips of design section 7.15: every guess the advanced parser
  /// makes is shown and can be corrected before saving.
  List<Widget> _extraChips(AppLocalizations l10n) {
    final parsed = _parsed;
    if (parsed == null) return const [];
    final chips = <Widget>[];

    final estimate = parsed.estimateMinutes;
    if (estimate != null && estimate > 0 && _stillWanted('estimate')) {
      chips.add(InputChip(
        avatar: const Icon(Icons.timer_outlined, size: 18),
        label: Text(estimate >= 60 && estimate % 60 == 0
            ? l10n.chipEstimateHours(estimate ~/ 60)
            : l10n.estimateMinutesLabel(estimate)),
        onDeleted: () => _dismiss('estimate'),
      ));
    }

    final submit = parsed.submitMethod;
    if (submit != null && _stillWanted('submit')) {
      final label = switch (submit) {
        'lms' => l10n.chipSubmitLms,
        'email' => l10n.chipSubmitEmail,
        'paper' => l10n.chipSubmitPaper,
        _ => submit,
      };
      chips.add(InputChip(
        avatar: const Icon(Icons.upload_file, size: 18),
        label: Text(label),
        onDeleted: () => _dismiss('submit'),
      ));
    }

    final pattern = parsed.filenamePattern;
    if (pattern != null && _stillWanted('filename')) {
      chips.add(InputChip(
        avatar: const Icon(Icons.badge_outlined, size: 18),
        label: Text(l10n.chipFilename(pattern)),
        onDeleted: () => _dismiss('filename'),
      ));
    }

    final tag = parsed.tag;
    if (tag != null && _stillWanted('tag')) {
      chips.add(InputChip(
        avatar: const Icon(Icons.label_outline, size: 18),
        label: Text('#$tag'),
        onDeleted: () => _dismiss('tag'),
      ));
    }

    if (parsed.subtasks.isNotEmpty && _stillWanted('subtasks')) {
      chips.add(InputChip(
        avatar: const Icon(Icons.checklist, size: 18),
        label: Text(l10n.chipSubtasks(parsed.subtasks.length)),
        onDeleted: () => _dismiss('subtasks'),
      ));
    }

    if (parsed.links.isNotEmpty && _stillWanted('links')) {
      chips.add(InputChip(
        avatar: const Icon(Icons.link, size: 18),
        label: Text(l10n.chipLinks(parsed.links.length)),
        onDeleted: () => _dismiss('links'),
      ));
    }

    final note = parsed.inlineNote;
    if (note != null && _stillWanted('note')) {
      chips.add(InputChip(
        avatar: const Icon(Icons.notes, size: 18),
        label: Text(l10n.chipNote(note)),
        onDeleted: () => _dismiss('note'),
      ));
    }

    if (parsed.priorityConflict && _stillWanted('conflict')) {
      chips.add(InputChip(
        avatar: const Icon(Icons.priority_high, size: 18),
        label: Text(l10n.chipPriorityConflict),
        onDeleted: () => _dismiss('conflict'),
      ));
    }

    return chips;
  }

  /// The clock time copied from the last task (design section 7.16)
  /// applied to [deadline]: the date still comes from the parser, only
  /// the hour and minute come from the previous task. Without a parsed
  /// date there is nothing to attach the time to yet, so the deadline
  /// stays empty until the user types one.
  DateTime? _repeatDeadline(DateTime? deadline) {
    final time = _repeatTime;
    if (time == null) return deadline;
    if (deadline == null) return null;
    return DateTime(deadline.year, deadline.month, deadline.day, time.hour,
        time.minute);
  }

  /// Copies the space, type and deadline time of the last saved task
  /// (design section 7.16), useful when recording several tasks of the
  /// same course. The values are marked as touched so the parser does not
  /// overwrite them while the user keeps typing.
  void _repeatLast() {
    final latest = _latest;
    if (latest == null || !mounted) return;
    setState(() {
      final name = _nameOf(latest.spaceId);
      if (latest.spaceId != null && name != null) {
        _spaceTouched = true;
        _spaceId = latest.spaceId;
        _spaceName = name;
      }
      if (latest.type != null) {
        _typeTouched = true;
        _type = latest.type;
      }
      if (latest.deadline != null) {
        final previous =
            DateTime.fromMillisecondsSinceEpoch(latest.deadline!);
        _repeatTime = TimeOfDay(hour: previous.hour, minute: previous.minute);
        _deadline = _repeatDeadline(_deadline ?? _parsed?.deadline);
      }
    });
    _reparseNow();
  }

  /// The old task whose title looks most like [text] (design section
  /// 7.16): at least half of the shorter side's words in common, so one
  /// shared word between two short titles is not enough. Candidates
  /// already carry a subtask list or an estimate, otherwise a tap would
  /// copy nothing.
  _HistoryTask? _findSuggestion(String text) {
    if (text.trim().length < 6) return null;
    final typed = _tokenize(text);
    if (typed.isEmpty) return null;
    _HistoryTask? best;
    var bestScore = 0.0;
    for (final entry in _history) {
      var shared = 0;
      for (final word in typed) {
        if (entry.tokens.contains(word)) shared++;
      }
      if (shared == 0) continue;
      final shorter =
          typed.length < entry.tokens.length ? typed.length : entry.tokens.length;
      final score = shared / shorter;
      if (score > bestScore) {
        bestScore = score;
        best = entry;
      }
    }
    return bestScore >= 0.5 ? best : null;
  }

  /// Copies the subtasks and the estimate of the suggested old task into
  /// the draft (design section 7.16). Both become chips of their own
  /// that can be thrown away before saving, and the same title is not
  /// offered again.
  void _applySuggestion() {
    final suggestion = _suggestion;
    if (suggestion == null) return;
    setState(() {
      if (suggestion.subtasks.isNotEmpty) _copiedSubtasks = suggestion.subtasks;
      if (suggestion.estimate != null && suggestion.estimate! > 0) {
        _copiedEstimate = suggestion.estimate;
      }
      _suggestion = null;
      _dismissedSuggestion = suggestion.title;
    });
  }

  /// The suggestion chip of design section 7.16, or nothing: the offer
  /// only exists while a similar old task exists and nothing has been
  /// copied yet.
  List<Widget> _suggestionChip(AppLocalizations l10n) {
    final suggestion = _suggestion;
    if (suggestion == null) return const [];
    final title = suggestion.title.length > 28
        ? '${suggestion.title.substring(0, 28)}…'
        : suggestion.title;
    return [
      InputChip(
        avatar: const Icon(Icons.history, size: 18),
        label: Text(l10n.historySuggestion(title)),
        onPressed: _applySuggestion,
        onDeleted: () => setState(() {
          _dismissedSuggestion = suggestion.title;
          _suggestion = null;
        }),
      ),
    ];
  }

  /// What a tapped suggestion copied into the draft (design section
  /// 7.16): one chip per copied value, each removable on its own.
  List<Widget> _copiedChips(AppLocalizations l10n) {
    final chips = <Widget>[];
    final subtasks = _copiedSubtasks;
    if (subtasks != null) {
      chips.add(InputChip(
        avatar: const Icon(Icons.checklist, size: 18),
        label: Text(l10n.chipSubtasks(subtasks.length)),
        onDeleted: () => setState(() => _copiedSubtasks = null),
      ));
    }
    final estimate = _copiedEstimate;
    if (estimate != null) {
      chips.add(InputChip(
        avatar: const Icon(Icons.timer_outlined, size: 18),
        label: Text(estimate >= 60 && estimate % 60 == 0
            ? l10n.chipEstimateHours(estimate ~/ 60)
            : l10n.estimateMinutesLabel(estimate)),
        onDeleted: () => setState(() => _copiedEstimate = null),
      ));
    }
    return chips;
  }

  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _deadline ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: now.add(const Duration(days: 365 * 2)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: _deadline == null
          ? const TimeOfDay(hour: 23, minute: 59)
          : TimeOfDay.fromDateTime(_deadline!),
    );
    if (time == null || !mounted) return;
    setState(() {
      _deadlineTouched = true;
      _deadline =
          DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _pickSpace() async {
    final spaces = await ref.read(spaceRepositoryProvider).getSpaces();
    if (!mounted) return;
    final selected = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          children: [
            ListTile(
              leading: const Icon(Icons.block),
              title: Text(AppLocalizations.of(sheetContext)!.inboxTitle),
              onTap: () => Navigator.pop(sheetContext, ''),
            ),
            for (final space in spaces)
              ListTile(
                leading: const Icon(Icons.folder_outlined),
                title: Text(space.name),
                onTap: () => Navigator.pop(sheetContext, space.id),
              ),
          ],
        ),
      ),
    );
    if (!mounted || selected == null) return;
    setState(() {
      _spaceTouched = true;
      _spaceId = selected.isEmpty ? null : selected;
      _spaceName = _nameOf(_spaceId);
    });
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final text = _controller.text.trim();
    if (l10n == null || text.isEmpty || _saving) return;
    // The chips may still be waiting on the debounce; save what is in the
    // field right now, not what was typed a moment ago.
    _debounce?.cancel();
    _reparseNow();
    setState(() => _saving = true);

    final now = DateTime.now();
    final parsed = _parsed;
    final taskId = const Uuid().v4();
    // Everything from ref is captured before the first await: the sheet can
    // be dismissed while the write is in flight, and ref would then throw
    // and silently drop the extras.
    final db = ref.read(appDatabaseProvider);
    final taskRepo = ref.read(taskRepositoryProvider);
    final tagRepo = ref.read(tagRepositoryProvider);
    final subtaskRepo = ref.read(subtaskRepositoryProvider);
    final attachmentRepo = ref.read(attachmentRepositoryProvider);
    final reminders = ref.read(reminderServiceProvider);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      // The task row and its extras are one write: a failure must not leave
      // a task without its subtasks, or a retry would duplicate it.
      await db.transaction(() async {
      await taskRepo.insertTask(Task(
          id: taskId,
          spaceId: _spaceId,
          title: (_title ?? text).trim(),
          notes: text,
          type: _type,
          deadline: _deadline?.millisecondsSinceEpoch,
          priority: _priority,
          status: 'todo',
          isGroup: _isGroup,
          pinned: false,
          inbox: _spaceId == null,
          sourceText: text,
          // Design section 7.16: a copied estimate wins over the parsed
          // one, both disappear when their chip is thrown away.
          estimateMinutes: _copiedEstimate ??
              (_stillWanted('estimate') ? parsed?.estimateMinutes : null),
          submitMethod: _stillWanted('submit') ? parsed?.submitMethod : null,
          submitTarget: _stillWanted('submit') && parsed?.submitMethod == 'email'
              ? parsed?.submitTarget
              : null,
          filenamePattern:
              _stillWanted('filename') ? parsed?.filenamePattern : null,
          createdAt: now.millisecondsSinceEpoch,
          updatedAt: now.millisecondsSinceEpoch,
        ));

    // Design section 7.15: tag, subtasks and links live beside the row.
    await saveParsedExtras(
      taskId: taskId,
      tags: tagRepo,
      subtasks: subtaskRepo,
      attachments: attachmentRepo,
      tag: _stillWanted('tag') ? parsed?.tag : null,
      // Design section 7.16: subtasks copied from an old task replace
      // whatever the parser found for this text.
      subtaskTitles: _copiedSubtasks ??
          (_stillWanted('subtasks') ? parsed?.subtasks ?? const [] : const []),
      links: _stillWanted('links') ? parsed?.links ?? const [] : const [],
    );
      });

    if (_deadline != null) {
      // Design 4.1: notification permission is asked the first time a task
      // with a deadline is saved.
      if (await reminders.notificationsEnabled() == false) {
        await reminders.requestNotificationPermission();
      }
      await reminders.syncAll();
    }

    if (!mounted) return;
    HapticFeedback.lightImpact();
    navigator.pop(true);
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.savedTasksCount(1))),
    );
  } catch (_) {
    // A failed write must leave the sheet usable instead of stuck on a
    // disabled button; the user can retry without losing the typed text.
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.saveFailed)),
    );
  }
}

  String _deadlineLabel(AppLocalizations l10n) {
    final deadline = _deadline;
    if (deadline == null) return l10n.taskDeadline;
    final two = deadline.minute.toString().padLeft(2, '0');
    return '${deadline.day}/${deadline.month} ${deadline.hour.toString().padLeft(2, '0')}.$two';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final canSave = _controller.text.trim().isNotEmpty && !_saving;

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // The sheet opens with its own small header: the bolt in the
          // brand gradient, then the name of the action. The field below
          // stays the only input, so the header never competes with it.
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  gradient: AppTheme.brandGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.bolt, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Text(
                l10n.quickAddMenuLabel,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _controller,
            autofocus: true,
            minLines: 1,
            maxLines: 3,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              hintText: l10n.quickAddHint,
              helperText: _listening ? l10n.voiceListening : null,
              border: const OutlineInputBorder(),
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: l10n.pasteAction,
                    icon: const Icon(Icons.content_paste),
                    onPressed: _paste,
                  ),
                  IconButton(
                    tooltip: l10n.voiceQuickAddTitle,
                    icon: Icon(
                      _listening ? Icons.mic : Icons.mic_none,
                      color:
                          _listening ? Theme.of(context).colorScheme.error : null,
                    ),
                    onPressed: _toggleVoice,
                  ),
                ],
              ),
            ),
            onSubmitted: (_) {
              if (canSave) _save();
            },
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ActionChip(
                avatar: const Icon(Icons.event, size: 18),
                label: Text(_deadlineLabel(l10n)),
                onPressed: _pickDeadline,
              ),
              ActionChip(
                avatar: const Icon(Icons.folder_outlined, size: 18),
                label: Text(_spaceName ?? l10n.taskContainer),
                onPressed: _pickSpace,
              ),
              if (_type != null)
                InputChip(
                  label: Text(_type!),
                  onDeleted: () => setState(() {
                    _typeTouched = true;
                    _type = null;
                  }),
                ),
              FilterChip(
                label: Text(switch (_priority) {
                  2 => l10n.priorityHigh,
                  0 => l10n.priorityLow,
                  _ => l10n.priorityMedium,
                }),
                selected: _priority != 1,
                onSelected: (_) => setState(() {
                  _priority = _priority == 2 ? 1 : _priority + 1;
                }),
              ),
              FilterChip(
                label: Text(l10n.taskModeGroup),
                selected: _isGroup,
                onSelected: (value) => setState(() => _isGroup = value),
              ),
              // Design section 7.16: only offered when the last task has
              // a space, type or deadline time worth copying.
              if (_hasRepeatSource)
                ActionChip(
                  avatar: const Icon(Icons.repeat, size: 18),
                  label: Text(l10n.repeatLastTask),
                  onPressed: _repeatLast,
                ),
              // Design section 7.16: the similar old task and whatever
              // tapping it copied into this draft.
              ..._suggestionChip(l10n),
              ..._copiedChips(l10n),
              ..._extraChips(l10n),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: canSave ? AppTheme.brandGradient : null,
                color: canSave
                    ? null
                    : Theme.of(context).colorScheme.surfaceContainerHigh,
                borderRadius: AppRadius.mediumGeometry,
                boxShadow: canSave
                    ? AppShadows.floating(Theme.of(context).brightness)
                    : null,
              ),
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  disabledBackgroundColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  disabledForegroundColor:
                      Theme.of(context).colorScheme.onSurfaceVariant,
                  shadowColor: Colors.transparent,
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: AppRadius.mediumGeometry,
                  ),
                ),
                onPressed: canSave ? _save : null,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.add_rounded, size: 20),
                    const SizedBox(width: 8),
                    Text(l10n.addTask),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The comparable words of a title: lowercased, split on anything that
/// is not a letter or a digit, and short filler words dropped so "di"
/// and "ke" never make two unrelated titles look alike.
Set<String> _tokenize(String text) => text
    .toLowerCase()
    .split(RegExp('[^a-z0-9]+'))
    .where((word) => word.length >= 4)
    .toSet();

/// One old task behind the suggestion chip of design section 7.16: its
/// title as words to compare against, plus the values a tap copies.
class _HistoryTask {
  const _HistoryTask({
    required this.title,
    required this.tokens,
    required this.subtasks,
    required this.estimate,
  });

  final String title;
  final Set<String> tokens;
  final List<String> subtasks;
  final int? estimate;
}
