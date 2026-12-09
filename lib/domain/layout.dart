/// Responsive shell layout, pure. Material 3 window size classes decide
/// whether the app shows a bottom bar (phone) or a navigation rail (tablet,
/// foldable, desktop window).
library;

enum ShellLayout { compact, medium, expanded }

/// M3 breakpoints: compact below 600, medium up to 839, expanded above.
ShellLayout shellLayoutFor(double width) {
  if (width >= 840) return ShellLayout.expanded;
  if (width >= 600) return ShellLayout.medium;
  return ShellLayout.compact;
}

/// True when the shell uses a side rail instead of the bottom bar.
bool usesNavigationRail(double width) =>
    shellLayoutFor(width) != ShellLayout.compact;

/// Columns for a card grid: one on a phone, two from medium up.
int gridColumnsFor(double width) =>
    shellLayoutFor(width) == ShellLayout.compact ? 1 : 2;
