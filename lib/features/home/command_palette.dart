import 'package:flutter/material.dart';

import '../../core/design_tokens.dart';
import '../../core/shell_intents.dart';
import '../../l10n/app_localizations.dart';
import '../calendar/week_planner_screen.dart';
import '../csv/csv_screen.dart';
import '../ics/ics_screen.dart';
import '../kebiasaan/kebiasaan_screen.dart';
import '../quick_add/quick_add_sheet.dart';
import '../search/global_search_screen.dart';
import '../settings/backup_screen.dart';
import '../study/statistik_belajar_screen.dart';
import '../tasks/batch_edit_screen.dart';
import '../tasks/search_filter_screen.dart';
import '../tasks/task_template_screen.dart';
import '../tasks/tasks_screen.dart';
import '../tasks/trash_screen.dart';

/// One entry of the palette: what it looks like, what it is called and what
/// it does after the sheet closes. The navigator is the root one, captured
/// before the sheet pops, so the action never runs on a defunct context.
class PaletteEntry {
  const PaletteEntry({
    required this.icon,
    required this.label,
    required this.run,
  });

  final IconData icon;
  final String label;
  final void Function(NavigatorState navigator) run;
}

/// Every action the command palette offers, built from the current language.
/// Tab destinations switch the shell tab; other screens are pushed.
List<PaletteEntry> paletteEntries(AppLocalizations l10n) {
  PaletteEntry open(IconData icon, String label, Widget screen) =>
      PaletteEntry(
        icon: icon,
        label: label,
        run: (navigator) => navigator.push(
          MaterialPageRoute<void>(builder: (_) => screen),
        ),
      );
  PaletteEntry tab(IconData icon, String label, ShellIntent intent) =>
      PaletteEntry(
        icon: icon,
        label: label,
        run: (_) => shellIntent.value = intent,
      );

  return [
    PaletteEntry(
      icon: Icons.add_circle_outline,
      label: l10n.quickAddMenuLabel,
      run: (navigator) => showModalBottomSheet<void>(
        context: navigator.context,
        isScrollControlled: true,
        builder: (_) => const QuickAddSheet(),
      ),
    ),
    tab(Icons.today, l10n.todayTitle, ShellIntent.today),
    tab(Icons.folder_outlined, l10n.kategoriTitle, ShellIntent.spaces),
    tab(Icons.school_outlined, l10n.semesterTitle, ShellIntent.semester),
    tab(Icons.calendar_month_outlined, l10n.calendarTitle, ShellIntent.calendar),
    tab(Icons.settings, l10n.settingsTitle, ShellIntent.settings),
    tab(Icons.style_outlined, l10n.flashcardsTitle, ShellIntent.cards),
    open(Icons.checklist, l10n.tasksMenuLabel, const TasksScreen()),
    open(Icons.travel_explore_outlined, l10n.globalSearchTitle,
        const GlobalSearchScreen()),
    open(Icons.search, l10n.searchFilterTitle, const SearchFilterScreen()),
    open(Icons.view_week_outlined, l10n.weekPlannerTitle,
        const WeekPlannerScreen()),
    open(Icons.local_fire_department_outlined, l10n.kebiasaanTitle,
        const KebiasaanScreen()),
    open(Icons.insights_outlined, l10n.studyStatsTitle,
        const StatistikBelajarScreen()),
    open(Icons.description_outlined, l10n.taskTemplatesTitle,
        const TaskTemplateScreen()),
    open(Icons.edit_note_outlined, l10n.batchEditMenu,
        const BatchEditScreen(taskIds: [])),
    open(Icons.event_note_outlined, l10n.calendarIcsTitle, const IcsScreen()),
    open(Icons.table_chart_outlined, l10n.csvTitle, const CsvScreen()),
    open(Icons.file_download_outlined, l10n.exportBackupShort,
        const BackupScreen()),
    open(Icons.delete_outline, l10n.trashTitle, const TrashScreen()),
  ];
}

/// Opens the palette: a search field over every app action, filtered as the
/// user types, run on tap.
Future<void> showCommandPalette(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _CommandPalette(),
  );
}

class _CommandPalette extends StatefulWidget {
  const _CommandPalette();

  @override
  State<_CommandPalette> createState() => _CommandPaletteState();
}

class _CommandPaletteState extends State<_CommandPalette> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final entries = paletteEntries(l10n);
    final needle = _query.trim().toLowerCase();
    final shown = needle.isEmpty
        ? entries
        : [
            for (final entry in entries)
              if (entry.label.toLowerCase().contains(needle)) entry,
          ];
    final keyboard = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.6,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: TextField(
                controller: _controller,
                autofocus: true,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: l10n.commandPaletteHint,
                  prefixIcon: Icon(Icons.search, color: colors.primary),
                  filled: true,
                  fillColor: colors.surfaceContainerHigh.withValues(alpha: 0.6),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: AppRadius.mediumGeometry,
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: AppRadius.mediumGeometry,
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: AppRadius.mediumGeometry,
                    borderSide: BorderSide(color: colors.primary, width: 1.6),
                  ),
                ),
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
            Expanded(
              child: shown.isEmpty
                  ? Center(
                      child: Text(
                        l10n.globalSearchNoResults,
                        style: TextStyle(color: colors.onSurfaceVariant),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 12),
                      itemCount: shown.length,
                      itemBuilder: (context, index) {
                        final entry = shown[index];
                        return ListTile(
                          leading: Container(
                            width: 38,
                            height: 38,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: colors.primary.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              entry.icon,
                              size: 20,
                              color: colors.primary,
                            ),
                          ),
                          title: Text(
                            entry.label,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          trailing: Icon(
                            Icons.north_east_rounded,
                            size: 16,
                            color: colors.onSurfaceVariant
                                .withValues(alpha: 0.5),
                          ),
                          onTap: () {
                            // The root navigator outlives the sheet.
                            final navigator =
                                Navigator.of(context, rootNavigator: true);
                            Navigator.pop(context);
                            entry.run(navigator);
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The search button that opens the palette from the shell app bar.
class CommandPaletteButton extends StatelessWidget {
  const CommandPaletteButton({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return IconButton(
      tooltip: l10n.commandPaletteTitle,
      icon: const Icon(Icons.search),
      onPressed: () => showCommandPalette(context),
    );
  }
}
