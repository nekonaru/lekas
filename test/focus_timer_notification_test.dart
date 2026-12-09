import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lekas/data/database.dart';
import 'package:lekas/data/providers.dart';
import 'package:lekas/features/study/focus_timer_card.dart';
import 'package:lekas/l10n/app_localizations.dart';
import 'package:lekas/reminders/reminder_service.dart';

/// A running focus timer keeps a silent ongoing notification in step with the
/// clock, and removes it the moment the timer stops.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('the ongoing notification follows start, tick and pause',
      (tester) async {
    final calls = <MethodCall>[];
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('dexterous.com/flutter/local_notifications'),
      (call) async {
        calls.add(call);
        if (call.method == 'getNotificationAppLaunchDetails') return null;
        return true;
      },
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('lekas/platform'),
      (call) async => call.method == 'getID' ? 'Asia/Jakarta' : null,
    );
    addTearDown(() {
      messenger.setMockMethodCallHandler(
          const MethodChannel('dexterous.com/flutter/local_notifications'),
          null);
      messenger.setMockMethodCallHandler(
          const MethodChannel('lekas/platform'), null);
    });

    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: FocusTimerCard(focusTaskId: 'task-1')),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    Iterable<MethodCall> ongoing(String method) => calls.where(
          (call) =>
              call.method == method &&
              (call.arguments as Map<Object?, Object?>)['id'] ==
                  kOngoingFocusId,
        );

    await tester.tap(find.byIcon(Icons.play_arrow_rounded));
    await tester.pump();
    expect(ongoing('show'), isNotEmpty,
        reason: 'starting a timer must show the ongoing notice');

    // The display is derived from the wall clock, which the fake test clock
    // does not move, so only the start and the stop are asserted here; the
    // clock math itself is covered by the pure secondsLeft tests.
    await tester.tap(find.byIcon(Icons.pause));
    await tester.pump();
    expect(ongoing('cancel'), isNotEmpty,
        reason: 'pausing must remove the ongoing notice');

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 10));
  });
}
