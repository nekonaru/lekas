/// Markdown export of tasks and cards, pure. The result is a plain document
/// that opens in any notes app or editor, so the data is not locked in.
library;

import '../data/database.dart' show FlashCard, Task;

String _meta(List<String> parts) =>
    parts.where((part) => part.trim().isNotEmpty).join(' · ');

/// Open tasks first, then the finished ones, as a checklist with metadata
/// and notes nested underneath.
String tasksToMarkdown(
  Iterable<Task> tasks, {
  Map<String, String> spaceNames = const {},
}) {
  final open = <Task>[];
  final done = <Task>[];
  for (final task in tasks) {
    (task.status == 'done' ? done : open).add(task);
  }
  final buffer = StringBuffer('# Tasks\n\n');
  void write(List<Task> rows) {
    for (final task in rows) {
      buffer.writeln('- [${task.status == 'done' ? 'x' : ' '}] ${task.title}');
      final meta = _meta([
        if (task.spaceId != null) spaceNames[task.spaceId] ?? '',
        if (task.deadline != null)
          DateTime.fromMillisecondsSinceEpoch(task.deadline!)
              .toIso8601String()
              .split('.')
              .first,
        if (task.priority == 2) 'high priority',
        if (task.energy != null) task.energy!,
      ]);
      if (meta.isNotEmpty) buffer.writeln('  - $meta');
      final notes = task.notes?.trim();
      if (notes != null && notes.isNotEmpty) {
        buffer.writeln('  > ${notes.replaceAll('\n', '\n  > ')}');
      }
    }
  }

  write(open);
  if (done.isNotEmpty) {
    buffer.writeln('\n## Done\n');
    write(done);
  }
  return buffer.toString();
}

/// One task read back from a Markdown checklist.
typedef MarkdownTask = ({String title, bool done});

/// Reads `- [ ]` / `- [x]` checklist lines (also `*` and `+` bullets) from a
/// Markdown document. Headings, prose and nested items are flattened into
/// one list; an unchecked item is a to-do, a checked one is done.
List<MarkdownTask> parseTaskMarkdown(String content) {
  final rows = <MarkdownTask>[];
  final pattern = RegExp(r'^\s*[-*+]\s+\[( |x|X)\]\s+(.*\S)\s*$');
  for (final line in content.split(RegExp(r'\r?\n'))) {
    final match = pattern.firstMatch(line);
    if (match == null) continue;
    final title = match.group(2)!.trim();
    if (title.isEmpty) continue;
    rows.add((
      title: title.length > 500 ? title.substring(0, 500) : title,
      done: match.group(1)!.toLowerCase() == 'x',
    ));
  }
  return rows;
}

/// Every live card as a front, an indented answer and its deck.
String cardsToMarkdown(
  Iterable<FlashCard> cards, {
  Map<String, String> spaceNames = const {},
}) {
  final buffer = StringBuffer('# Flashcards\n\n');
  for (final card in cards) {
    buffer.writeln('## ${card.front}');
    buffer.writeln();
    buffer.writeln(card.back);
    final deck = card.spaceId == null ? '' : spaceNames[card.spaceId] ?? '';
    if (deck.isNotEmpty) buffer.writeln('\n_${deck}_');
    buffer.writeln();
  }
  return buffer.toString();
}
