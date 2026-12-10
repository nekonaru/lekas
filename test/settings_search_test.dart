import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lekas/data/database.dart';
import 'package:lekas/data/providers.dart';
import 'package:lekas/features/settings/backup_screen.dart';
import 'package:lekas/features/settings/settings_screen.dart';
import 'package:lekas/l10n/app_localizations.dart';

import 'test_surface.dart';

/// The settings search filters the same entries the tiles show and runs the
/// same handler when a result is tapped.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  setUp(() {
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final name in [
      'dexterous.com/flutter/local_notifications',
      'dexterous.com/flutter_local_notifications',
      'home_widget',
      'lekas/platform',
      'receive_sharing_intent',
    ]) {
      messenger.setMockMethodCallHandler(MethodChannel(name), (_) async => true);
    }
  });

  tearDown(() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final name in [
      'dexterous.com/flutter/local_notifications',
      'dexterous.com/flutter_local_notifications',
      'home_widget',
      'lekas/platform',
      'receive_sharing_intent',
    ]) {
      messenger.setMockMethodCallHandler(MethodChannel(name), null);
    }
  });

  testWidgets('a query filters the settings and opens the result',
      (tester) async {
    usePhoneSurface(tester);
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SettingsScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    final search = find.byType(TextField).first;
    await tester.enterText(search, 'backup');
    await tester.pump();

    // The normal sections are replaced by the matching entries.
    expect(find.text('Export Backup JSON'), findsOneWidget);
    expect(find.text('Language'), findsNothing);

    await tester.tap(find.text('Export Backup JSON'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.byType(BackupScreen), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 10));
  });
}
