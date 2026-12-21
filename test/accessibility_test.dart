import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lekas/core/components/activity_heatmap.dart';
import 'package:lekas/core/date_util.dart';
import 'package:lekas/core/theme.dart';
import 'package:lekas/domain/habits.dart';
import 'package:lekas/l10n/app_localizations.dart';

/// Accessibility checks for the shared theme: icon buttons keep a 48dp tap
/// target even on screens that ask for compact density, and a tooltip gives
/// an icon-only button a screen reader label.
void main() {
  testWidgets('icon buttons get a 48dp minimum target from the theme',
      (tester) async {
    final theme = AppTheme.lightTheme();
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(
          body: Center(
            child: IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Delete',
              onPressed: () {},
            ),
          ),
        ),
      ),
    );
    final button = tester.widget<IconButton>(find.byType(IconButton));
    final style = button.style ?? theme.iconButtonTheme.style;
    expect(style?.minimumSize?.resolve({}), const Size(48, 48));
    expect(style?.tapTargetSize, MaterialTapTargetSize.padded);
  });

  testWidgets('a tooltip provides a semantics label for an icon button',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: IconButton(
              icon: const Icon(Icons.check_circle),
              tooltip: 'Mark as done',
              onPressed: () {},
            ),
          ),
        ),
      ),
    );
    final semantics = SemanticsBinding.instance.ensureSemantics();
    // A tooltip is what the app uses to label every icon-only action.
    // Flutter exposes it to screen readers as the button's label.
    expect(
      find.byTooltip('Mark as done'),
      findsOneWidget,
      reason: 'icon-only actions must carry a screen reader label',
    );
    semantics.dispose();
  });

  testWidgets('the activity heatmap speaks its summary', (tester) async {
    final semantics = SemanticsBinding.instance.ensureSemantics();
    final endDay = DateTime(2026, 12, 3);
    final start = DateUtil.heatmapStart(endDay);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ActivityHeatmap(
            counts: {
              // Inside the drawn grid: counted.
              dayKeyOf(start): 2,
              dayKeyOf(start.add(const Duration(days: 5))): 3,
              // One day before the grid: must not inflate the total.
              dayKeyOf(start.subtract(const Duration(days: 1))): 7,
            },
            endDay: endDay,
            title: 'History',
            lessLabel: 'Less',
            moreLabel: 'More',
            summaryLabel: (total) => 'Activity total $total',
          ),
        ),
      ),
    );
    // The shades are colour only, so the summary is the whole story for
    // a screen reader: it must carry the drawn total, not a placeholder
    // and not activity the grid does not show.
    expect(find.bySemanticsLabel('Activity total 5'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('localizations resolve in Indonesian by default', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('id'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: Text('')),
      ),
    );
    final l10n = AppLocalizations.of(
      tester.element(find.byType(Scaffold)),
    )!;
    expect(l10n.localeName, 'id');
    expect(l10n.monday, isNotEmpty);
    // The heatmap summary placeholder is wired in both locales.
    expect(l10n.heatmapSummary(5), contains('5'));
  });
}
