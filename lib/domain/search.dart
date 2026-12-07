/// Token based text matching shared by the global search. Every token of
/// the query must appear somewhere in the haystack, in any order, so
/// "basis data besok" finds a task titled "Kumpul basis data besok".
library;

/// Returns true when every whitespace-separated token of [query] occurs
/// in [text], case-insensitively. An empty query never matches.
bool matchesQuery(String text, String query) =>
    matchesLower(text.toLowerCase(), query);

/// Same rule when the haystack is already lowercase, so a list searched on
/// every keystroke lowercases each item once instead of once per keystroke.
bool matchesLower(String lowerHaystack, String query) {
  final needle = query.trim().toLowerCase();
  if (needle.isEmpty) return false;
  return needle.split(RegExp(r'\s+')).every(lowerHaystack.contains);
}
