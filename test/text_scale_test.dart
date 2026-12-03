import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lekas/core/components/skeleton.dart';
import 'package:lekas/core/components/progress_ring.dart';
import 'package:lekas/core/theme.dart';
import 'package:lekas/l10n/app_localizations.dart';

/// A 2x text scale stress test plus reduced-motion safety, the two cases a
/// careful accessibility pass always checks. Layout must not overflow and
/// the screen must still build.
void main() {
  testWidgets('2x text scale and reduced motion still render', (tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          textScaler: TextScaler.linear(2.0),
          disableAnimations: true,
        ),
        child: MaterialApp(
          theme: AppTheme.lightTheme(),
          locale: const Locale('id'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ListView(
              children: const [
                Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Tugas penting hari ini', maxLines: 2),
                ),
                Center(child: ProgressRing(value: 0.5, center: '50%')),
                SkeletonList(rows: 2),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Tugas penting hari ini'), findsOneWidget);
  });
}
