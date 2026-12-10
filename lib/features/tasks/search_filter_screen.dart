import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/components/bulk_action_bar.dart';
import '../../core/components/bulk_actions.dart';
import '../../core/components/empty_state.dart';
import '../../core/components/task_filter_sheet.dart';
import '../../core/task_filter.dart';
import '../../data/providers.dart';
import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import 'task_detail_screen.dart';

/// How long typing pauses before the search filter runs.
const Duration kSearchDebounce = Duration(milliseconds: 250);

class SearchFilterScreen extends ConsumerStatefulWidget {
  const SearchFilterScreen({
    super.key,
    this.initialSpaceId,
    this.initialTypeFilter,
    this.initialTagFilter,
    this.initialStatus,
    this.initialSort,
    this.initialQuery,
  });

  /// Pre-filled filter state, used when opening a saved view.
  final String? initialSpaceId;
  final String? initialTypeFilter;
  final String? initialTagFilter;
  final TaskStatusFilter? initialStatus;
  final TaskSort? initialSort;
  final String? initialQuery;

  @override
  ConsumerState<SearchFilterScreen> createState() => _SearchFilterScreenState();
}

class _SearchFilterScreenState extends ConsumerState<SearchFilterScreen> {
  final _searchController = TextEditingController();
  String? _spaceFilter;
  String? _typeFilter;
  String? _tagFilter;
  TaskStatusFilter _statusFilter = TaskStatusFilter.all;
  TaskSort _sort = TaskSort.deadlineAsc;

  @override
  void initState() {
    super.initState();
    _spaceFilter = widget.initialSpaceId;
    _typeFilter = widget.initialTypeFilter;
    _tagFilter = widget.initialTagFilter;
    _statusFilter = widget.initialStatus ?? TaskStatusFilter.all;
    _sort = widget.initialSort ?? TaskSort.deadlineAsc;
    _query = widget.initialQuery ?? '';
    if (widget.initialQuery != null && widget.initialQuery!.isNotEmpty) {
      _searchController.text = widget.initialQuery!;
    }
  }

  /// The current search + filter combo, used by the save-view action and
  /// round-trips through the saved views list.
  Map<String, dynamic> currentView() => {
        'spaceId': _spaceFilter,
        'type': _typeFilter,
        'tag': _tagFilter,
        'status': _statusFilter.name,
        'sort': _sort.name,
        'query': _query,
      };

  String encodeView() => jsonEncode(currentView());

  /// Long press selection, like every other list (design section 5.5).
  final Set<String> _selection = {};
  List<Task> _shown = const [];

  void _toggleSelection(String id) {
    setState(() {
      if (!_selection.remove(id)) _selection.add(id);
    });
  }

  List<Task> get _picked =>
      _shown.where((t) => _selection.contains(t.id)).toList();

  /// The cached queries are only valid until a bulk action writes, so drop
  /// them before refreshing: reusing them would re-render the pre action
  /// list.
  void _refresh() {
    // The bulk action can outlive the screen (a picker, a slow write), so
    // the setState is guarded here for every caller.
    if (!mounted) return;
    _cachedTasks = null;
    _cachedTags = null;
    setState(() {});
  }

  Future<void> _complete() async {
    final picked = _picked;
    setState(_selection.clear);
    await BulkActions.complete(context, ref, picked);
    _refresh();
  }

  Future<void> _delete() async {
    final picked = _picked;
    setState(_selection.clear);
    await BulkActions.softDelete(context, ref, picked);
    _refresh();
  }

  /// The settled search text. Every keystroke used to rebuild the whole
  /// list, so the filter now waits until typing pauses (design section 5.9).
  String _query = '';
  Timer? _debounce;

  void _onQueryChanged(String text) {
    _debounce?.cancel();
    _debounce = Timer(kSearchDebounce, () {
      if (!mounted) return;
      setState(() => _query = text.trim().toLowerCase());
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  String _typeName(AppLocalizations l10n, String type) {
    switch (type) {
      case 'quiz':
        return l10n.quizLabel;
      case 'lab_report':
        return l10n.typeLabReport;
      case 'paper':
        return l10n.typePaper;
      case 'presentation':
        return l10n.typePresentation;
      case 'midterm':
        return l10n.midtermLabel;
      case 'final':
        return l10n.finalExamLabel;
      default:
        return l10n.othersLabel;
    }
  }

  /// Bottom sheet with the space, type and tag filters (design sections
  /// 5.1 and 5.9: the three combine).
  Future<void> _openFilter() async {
    final l10n = AppLocalizations.of(context)!;
    final spaces = await ref.read(spaceRepositoryProvider).getSpaces();
    final allTags = await ref.read(tagRepositoryProvider).getTags();
    if (!mounted) return;
    final types = const [
      'quiz',
      'lab_report',
      'paper',
      'presentation',
      'midterm',
      'final',
    ];

    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: StatefulBuilder(
          builder: (sheetContext, setSheetState) => ListView(
            shrinkWrap: true,
            children: [
              ListTile(
                title: Text(l10n.taskContainer),
                subtitle: Text(
                  _spaceFilter == null
                      ? l10n.allLabel
                      : spaces
                                .where((s) => s.id == _spaceFilter)
                                .map((s) => s.name)
                                .firstOrNull ??
                            l10n.allLabel,
                ),
              ),
              ListTile(
                leading: const Icon(Icons.folder_outlined),
                title: Text(l10n.allLabel),
                selected: _spaceFilter == null,
                onTap: () {
                  setSheetState(() => _spaceFilter = null);
                  setState(() {});
                },
              ),
              for (final space in spaces)
                ListTile(
                  leading: const Icon(Icons.folder_outlined),
                  title: Text(space.name),
                  selected: _spaceFilter == space.id,
                  onTap: () {
                    setSheetState(() => _spaceFilter = space.id);
                    setState(() {});
                  },
                ),
              const Divider(),
              ListTile(
                title: Text(l10n.statusLabel),
                subtitle: Text(
                  switch (_statusFilter) {
                    TaskStatusFilter.all => l10n.allLabel,
                    TaskStatusFilter.pending => l10n.pendingLabel,
                    TaskStatusFilter.done => l10n.doneLabel,
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: TaskStatusChips(
                  status: _statusFilter,
                  onChanged: (next) {
                    setSheetState(() => _statusFilter = next);
                    setState(() {});
                  },
                ),
              ),
              const Divider(),
              ListTile(title: Text(l10n.sortLabel)),
              for (final option in taskSortOptions(l10n))
                ListTile(
                  leading: Icon(
                    option.icon,
                    color: _sort == option.sort
                        ? Theme.of(context).colorScheme.primary
                        : null,
                  ),
                  title: Text(option.label),
                  selected: _sort == option.sort,
                  trailing: _sort == option.sort
                      ? Icon(
                          Icons.check,
                          color: Theme.of(context).colorScheme.primary,
                        )
                      : null,
                  onTap: () {
                    setSheetState(() => _sort = option.sort);
                    setState(() {});
                  },
                ),
              const Divider(),
              ListTile(
                title: Text(l10n.typeLabel),
                subtitle: Text(
                  _typeFilter == null
                      ? l10n.allLabel
                      : _typeName(l10n, _typeFilter!),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.category_outlined),
                title: Text(l10n.allLabel),
                selected: _typeFilter == null,
                onTap: () {
                  setSheetState(() => _typeFilter = null);
                  setState(() {});
                },
              ),
              for (final type in types)
                ListTile(
                  leading: const Icon(Icons.category_outlined),
                  title: Text(_typeName(l10n, type)),
                  selected: _typeFilter == type,
                  onTap: () {
                    setSheetState(() => _typeFilter = type);
                    setState(() {});
                  },
                ),
              const Divider(),
              ListTile(
                title: Text(l10n.tagsLabel),
                subtitle: Text(
                  _tagFilter == null ? l10n.allLabel : '#$_tagFilter',
                ),
              ),
              ListTile(
                leading: const Icon(Icons.label_outline),
                title: Text(l10n.allLabel),
                selected: _tagFilter == null,
                onTap: () {
                  setSheetState(() => _tagFilter = null);
                  setState(() {});
                },
              ),
              for (final tag in allTags)
                ListTile(
                  leading: const Icon(Icons.label_outline),
                  title: Text('#${tag.name}'),
                  selected: _tagFilter == tag.name,
                  onTap: () {
                    setSheetState(() => _tagFilter = tag.name);
                    setState(() {});
                  },
                ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.close),
                title: Text(l10n.cancel),
                onTap: () => Navigator.pop(sheetContext),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Saves the current query + filter combo as a named view.
  Future<void> _saveView(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.saveViewTitle),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(labelText: l10n.viewNameLabel),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () {
              final text = controller.text.trim();
              if (text.isEmpty) return;
              Navigator.pop(dialogContext, text);
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    final trimmed = name?.trim() ?? '';
    controller.dispose();
    if (trimmed.isEmpty || !mounted) return;
    final repository = ref.read(savedFilterRepositoryProvider);
    await repository.insertSavedFilter(
          SavedFilter(
            id: const Uuid().v4(),
            name: trimmed,
            queryJson: encodeView(),
            sortOrder: 0,
            updatedAt: DateTime.now().millisecondsSinceEpoch,
          ),
        );
    if (!mounted) return;
    _snackSaved();
  }

  void _snackSaved() {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.viewSaved)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final selecting = _selection.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          selecting
              ? l10n.selectedCount(_selection.length)
              : l10n.searchFilterTitle,
        ),
        actions: [
          if (!selecting)
            IconButton(
              icon: const Icon(Icons.bookmark_border),
              tooltip: l10n.saveViewTitle,
              onPressed: () => _saveView(context),
            ),
          if (selecting)
            BulkSelectionBar(
              count: _selection.length,
              onSelectAll: () => setState(
                () => _selection.addAll(_shown.map((task) => task.id)),
              ),
              onComplete: _complete,
              onPriority: () async {
                await BulkActions.pickPriority(context, ref, _picked);
                _refresh();
              },
              onSpace: () async {
                await BulkActions.pickSpace(context, ref, _picked);
                _refresh();
              },
              onDelete: _delete,
              onClose: () => setState(_selection.clear),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: _onQueryChanged,
              decoration: InputDecoration(
                labelText: l10n.searchTitleOrNotesLabel,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.search),
              ),
            ),
          ),
          const Divider(),
          ListTile(
            title: Text(l10n.filterLabel),
            subtitle: Text(l10n.filterSubtitle),
            selected:
                _spaceFilter != null ||
                _typeFilter != null ||
                _tagFilter != null,
            trailing: const Icon(Icons.chevron_right),
            onTap: _openFilter,
          ),
          Expanded(
            child: FutureBuilder<List<Task>>(
              // The query is built once per filter change instead of on
              // every keystroke, which used to restart the database read
              // and flash the spinner while typing.
              future: _tasksFuture(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final tasks = TaskFilter(status: _statusFilter, sort: _sort)
                    .apply(
                  (snapshot.data ?? []).where(
                    (t) =>
                        (_typeFilter == null || t.type == _typeFilter) &&
                        (_query.isEmpty ||
                            t.title.toLowerCase().contains(_query) ||
                            (t.notes ?? '').toLowerCase().contains(_query)),
                  ),
                );
                if (_tagFilter == null) return _taskList(tasks, l10n);
                // Design section 5.9: the tag filter combines with the
                // space and type filters applied above.
                return FutureBuilder<Map<String, List<String>>>(
                  future: _tagsFuture(tasks),
                  builder: (context, tagSnapshot) {
                    final tagsByTask = tagSnapshot.data;
                    if (tagsByTask == null) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final tagged = tasks
                        .where(
                          (t) => (tagsByTask[t.id] ?? []).contains(_tagFilter),
                        )
                        .toList();
                    return _taskList(tagged, l10n);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// The tag lookup for [tasks], kept while the matching tasks stay the
  /// same, for the same reason as [_tasksFuture].
  Future<Map<String, List<String>>>? _cachedTags;
  String? _cachedTagsKey;

  Future<Map<String, List<String>>> _tagsFuture(List<Task> tasks) {
    final key = [for (final t in tasks) t.id].join(',');
    final cached = _cachedTags;
    if (cached != null && _cachedTagsKey == key) return cached;
    final future = ref.read(tagRepositoryProvider).tagsForTasks([
      for (final t in tasks) t.id,
    ]);
    _cachedTags = future;
    _cachedTagsKey = key;
    return future;
  }

  /// The task query, kept until the space filter changes.
  ///
  /// FutureBuilder rebuilds on every keystroke and state change, and an
  /// inline `future:` argument kicked off a fresh database read each time.
  /// The result is memoized here so only a real filter change reads again.
  Future<List<Task>>? _cachedTasks;
  String? _cachedSpaceKey;

  Future<List<Task>> _tasksFuture() {
    final key = _spaceFilter ?? '';
    final cached = _cachedTasks;
    if (cached != null && _cachedSpaceKey == key) return cached;
    // The inbox is searchable too: a task captured there is still a task,
    // and the old query silently hid it from every search result.
    final future = ref
        .read(taskRepositoryProvider)
        .getTasks(spaceId: _spaceFilter, includeInbox: true);
    _cachedTasks = future;
    _cachedSpaceKey = key;
    return future;
  }

  Widget _taskList(List<Task> tasks, AppLocalizations l10n) {
    _shown = tasks;
    if (tasks.isEmpty) {
      return EmptyState(message: l10n.emptyTaskList, icon: Icons.search);
    }
    final selecting = _selection.isNotEmpty;
    return ListView.builder(
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        final selected = _selection.contains(task.id);
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: ListTile(
            selected: selected,
            leading: selected
                ? Icon(
                    Icons.check_circle,
                    color: Theme.of(context).colorScheme.primary,
                  )
                : null,
            title: Text(task.title),
            subtitle: Text(task.notes ?? ''),
            trailing: selected ? null : const Icon(Icons.chevron_right),
            onTap: selecting
                ? () => _toggleSelection(task.id)
                // The detail screen can edit or finish the task; the cached
                // query is dropped when it returns so the row is not stale.
                : () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => TaskDetailScreen(taskId: task.id),
                      ),
                    );
                    _refresh();
                  },
            onLongPress: () => _toggleSelection(task.id),
          ),
        );
      },
    );
  }
}
