/// Dynamic placeholders for task templates. Pure.
///
/// A template title, note or subtask may contain `{title}`, `{date}`,
/// `{time}`, `{category}` or `{weekday}`. When a template is applied, every
/// placeholder is replaced with a value from the moment and space the user
/// chose. Unknown placeholders are left untouched so a typo is visible
/// instead of silently erased.
library;

class TemplateContext {
  const TemplateContext({
    required this.title,
    required this.date,
    required this.time,
    required this.category,
    required this.weekday,
  });

  final String title;
  final String date;
  final String time;
  final String category;
  final String weekday;

  static TemplateContext from({
    required String title,
    required DateTime at,
    String category = '',
    List<String> weekdayNames = const [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ],
  }) {
    return TemplateContext(
      title: title,
      date: _date(at),
      time: _time(at),
      category: category,
      weekday: weekdayNames[at.weekday - 1],
    );
  }

  static String _date(DateTime value) =>
      '${value.year}-${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')}';

  static String _time(DateTime value) =>
      '${value.hour.toString().padLeft(2, '0')}:'
      '${value.minute.toString().padLeft(2, '0')}';
}

const List<String> kTemplatePlaceholders = [
  'title',
  'date',
  'time',
  'category',
  'weekday',
];

/// Substitutes every known placeholder in [text].
String resolvePlaceholders(String text, TemplateContext context) {
  var result = text;
  for (final key in kTemplatePlaceholders) {
    final value = switch (key) {
      'title' => context.title,
      'date' => context.date,
      'time' => context.time,
      'category' => context.category,
      'weekday' => context.weekday,
      _ => '',
    };
    result = result.replaceAll('{$key}', value);
  }
  return result;
}

List<String> resolvePlaceholderList(
  Iterable<String> values,
  TemplateContext context,
) =>
    [for (final value in values) resolvePlaceholders(value, context)];

/// True when [text] contains at least one known placeholder.
bool hasPlaceholders(String text) =>
    kTemplatePlaceholders.any((key) => text.contains('{$key}'));
