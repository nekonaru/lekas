/// Pure mapping for Android app shortcuts. Shortcuts launch `lekas://`
/// links; this resolves a link to a target without touching the platform.
library;

import 'deep_link.dart';

/// What a shortcut link asks the app to show.
enum AppShortcutTarget { task, today, cards, quickAdd, none }

AppShortcutTarget appShortcutRoute(String input) {
  final taskId = taskIdFromLink(input);
  if (taskId != null) return AppShortcutTarget.task;

  final uri = Uri.tryParse(input);
  if (uri == null || uri.scheme != 'lekas') return AppShortcutTarget.none;
  switch (uri.host) {
    case 'today':
      return AppShortcutTarget.today;
    case 'cards':
      return AppShortcutTarget.cards;
    case 'quickadd':
      return AppShortcutTarget.quickAdd;
    default:
      return AppShortcutTarget.none;
  }
}
