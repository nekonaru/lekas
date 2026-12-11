import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lekas/domain/whats_new.dart';
import 'package:lekas/features/settings/whats_new_screen.dart';
import 'package:lekas/l10n/app_localizations.dart';

void main() {
  test('only an upgrade shows the screen, once', () {
    // No key means an upgrade from before the feature.
    expect(shouldShowWhatsNew(seen: null, current: '6.0.0'), isTrue);
    expect(shouldShowWhatsNew(seen: '', current: '6.0.0'), isTrue);
    expect(shouldShowWhatsNew(seen: '6.0.0', current: '6.0.0'), isFalse);
    expect(shouldShowWhatsNew(seen: '5.3.0', current: '6.0.0'), isTrue);
  });

  testWidgets('the screen lists every highlight and closes', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(builder: (_) => const WhatsNewScreen()),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    for (final line in WhatsNewScreen.highlights(l10n)) {
      expect(find.text(line), findsOneWidget);
    }

    // The list grows with each release, so the button may start below the
    // 600px test window and outside the built slice.
    final button = find.text(l10n.whatsNewContinue);
    await tester.scrollUntilVisible(
      button,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.byType(WhatsNewScreen), findsNothing);
  });
}
