import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lekas/core/components/selection_bottom_bar.dart';
import 'package:lekas/core/components/task_section.dart';
import 'package:lekas/data/database.dart';
import 'package:lekas/data/providers.dart';
import 'package:lekas/data/settings_repository.dart';
import 'package:lekas/data/task_dep_repository.dart';
import 'package:lekas/data/task_repository.dart';
import 'package:lekas/features/tasks/task_detail_screen.dart';
import 'package:lekas/features/today/today_screen.dart';
import 'package:lekas/l10n/app_localizations.dart';

/// The Today body used to be a ListView holding every card of every section,
/// so each rebuild (a selection tap, an undo, a new row) laid the whole list
/// out again. It is now a flat entry list walked by a lazy builder: the same
/// screen, the same sections, but only the cards on screen get built. These
/// checks keep the sections, the multi select tap and the navigation to the
/// detail screen working after that split into TaskSectionHeader and
/// TaskCard.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // One in-memory database per test; the runtime warning about multiple
  // databases does not apply to this deliberate test setup.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  setUp(() {
    // The permission check of the warning card goes through the plugin
    // platform, which only the plugin registrant installs on a device.
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('dexterous.com/flutter/local_notifications'),
      (call) async => true,
    );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('dexterous.com/flutter/local_notifications'),
      null,
    );
  });

  Widget host(AppDatabase db) => ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const TodayScreen(),
        ),
      );

  /// The energy suggestion banner repeats the suggested task's title, so
  /// title lookups for a card must be scoped to the card itself.
  Finder taskTitle(String title) => find.descendant(
        of: find.byType(TaskCard),
        matching: find.text(title),
      );

  Future<AppDatabase> seededDb() async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = TaskRepository(db);
    final today = DateTime.now().add(const Duration(hours: 3));

    await repo.insertTask(Task(
      id: 'pin-1',
      title: 'Pinned task',
      priority: 1,
      status: 'todo',
      isGroup: false,
      pinned: true,
      inbox: false,
      createdAt: 1,
      updatedAt: 1,
    ));
    await repo.insertTask(Task(
      id: 'due-1',
      title: 'Due task',
      priority: 2,
      status: 'todo',
      isGroup: false,
      pinned: false,
      inbox: false,
      deadline: today.millisecondsSinceEpoch,
      createdAt: 1,
      updatedAt: 1,
    ));
    await repo.insertTask(Task(
      id: 'someday-1',
      title: 'Someday task',
      priority: 0,
      status: 'todo',
      isGroup: false,
      pinned: false,
      inbox: false,
      createdAt: 1,
      updatedAt: 1,
    ));
    return db;
  }

  /// Unmounts the tree and advances the clock, so the StreamBuilder of the
  /// screen cancels its subscription and drift's zero duration cache timer
  /// fires before the test ends. `pump()` with no duration only flushes
  /// microtasks, so the clock has to actually move.
  Future<void> unmountTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump(const Duration(milliseconds: 1));
  }

  testWidgets('sections and cards render from the lazy list', (tester) async {
    final db = await seededDb();

    await tester.pumpWidget(host(db));
    await tester.pumpAndSettle();

    // Three rows: pinned, the task due today, and the one without deadline.
    expect(find.byType(TaskCard), findsNWidgets(3));
    expect(taskTitle('Pinned task'), findsOneWidget);
    expect(taskTitle('Due task'), findsOneWidget);
    expect(taskTitle('Someday task'), findsOneWidget);

    // Their groups keep the order of design section 5.9.
    final titles = tester
        .widgetList<TaskSectionHeader>(find.byType(TaskSectionHeader))
        .map((header) => header.section)
        .toList();
    expect(titles, [TodaySection.pinned, TodaySection.today, TodaySection.someday]);

    await unmountTree(tester);
  });

  testWidgets('a long press selects a card and a tap opens the task',
      (tester) async {
    final db = await seededDb();

    await tester.pumpWidget(host(db));
    await tester.pumpAndSettle();

    await tester.longPress(taskTitle('Due task'));
    await tester.pumpAndSettle();

    // Multi select marks the card with the check icon of design 5.5.
    expect(find.byIcon(Icons.check_circle), findsOneWidget);

    // Leaving multi select first: a plain tap then opens the detail screen.
    await tester.tap(find.descendant(
      of: find.byType(SelectionBottomBar),
      matching: find.byIcon(Icons.close),
    ));
    await tester.pumpAndSettle();
    await tester.tap(taskTitle('Due task'));
    await tester.pumpAndSettle();

    expect(find.byType(TaskDetailScreen), findsOneWidget);

    await unmountTree(tester);
  });

  testWidgets('the first-run tip is dismissed for good', (tester) async {
    final db = await seededDb();

    await tester.pumpWidget(host(db));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('today-coach')), findsOneWidget);

    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('today-coach')), findsNothing);
    expect(
      await SettingsRepository(db).get('coach_today_seen'),
      '1',
    );

    // A fresh open no longer shows it.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pumpWidget(host(db));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('today-coach')), findsNothing);

    await unmountTree(tester);
  });

  testWidgets('the capacity bar adds up the estimates', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await TaskRepository(db).insertTask(Task(
      id: 'estimate-1',
      title: 'Long task',
      priority: 1,
      status: 'todo',
      isGroup: false,
      pinned: false,
      inbox: false,
      estimateMinutes: 60,
      createdAt: 1,
      updatedAt: 1,
    ));

    await tester.pumpWidget(host(db));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('today-capacity')), findsOneWidget);
    expect(find.text('60/120'), findsOneWidget);

    await unmountTree(tester);
  });

  testWidgets('a task that starts later stays off Today', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = TaskRepository(db);
    final later =
        DateTime.now().add(const Duration(days: 2)).millisecondsSinceEpoch;
    final started =
        DateTime.now().subtract(const Duration(hours: 1)).millisecondsSinceEpoch;

    await repo.insertTask(Task(
      id: 'later',
      title: 'Later task',
      priority: 1,
      status: 'todo',
      isGroup: false,
      pinned: false,
      inbox: false,
      startAt: later,
      createdAt: 1,
      updatedAt: 1,
    ));
    await repo.insertTask(Task(
      id: 'started',
      title: 'Started task',
      priority: 1,
      status: 'todo',
      isGroup: false,
      pinned: false,
      inbox: false,
      startAt: started,
      createdAt: 1,
      updatedAt: 1,
    ));

    await tester.pumpWidget(host(db));
    await tester.pumpAndSettle();

    expect(taskTitle('Later task'), findsNothing);
    expect(taskTitle('Started task'), findsOneWidget);

    await unmountTree(tester);
  });

  testWidgets('a task waiting on another sits in the waiting section',
      (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final tasks = TaskRepository(db);
    final today = DateTime.now().add(const Duration(hours: 3));

    // A task due today that cannot start yet (design section 5.27).
    await tasks.insertTask(Task(
      id: 'wait-1',
      title: 'Blocked task',
      priority: 1,
      status: 'todo',
      isGroup: false,
      pinned: false,
      inbox: false,
      deadline: today.millisecondsSinceEpoch,
      createdAt: 1,
      updatedAt: 1,
    ));
    await tasks.insertTask(Task(
      id: 'prereq-1',
      title: 'Open prerequisite',
      priority: 0,
      status: 'todo',
      isGroup: false,
      pinned: false,
      inbox: false,
      createdAt: 1,
      updatedAt: 1,
    ));
    await TaskDepRepository(db)
        .insertTaskDep(TaskDep(taskId: 'wait-1', dependsOn: 'prereq-1'));

    await tester.pumpWidget(host(db));
    await tester.pumpAndSettle();

    List<TodaySection> sections() => tester
        .widgetList<TaskSectionHeader>(find.byType(TaskSectionHeader))
        .map((header) => header.section)
        .toList();
    // The blocked task waits; its open prerequisite still shows normally.
    expect(sections(), [TodaySection.waiting, TodaySection.someday]);
    expect(taskTitle('Blocked task'), findsOneWidget);

    // Finishing the prerequisite frees the task into its date section and
    // the finished prerequisite itself leaves Today.
    await tasks.markDone('prereq-1');
    await tester.pumpAndSettle();

    expect(find.text('Waiting'), findsNothing);
    expect(sections(), [TodaySection.today]);
    expect(taskTitle('Blocked task'), findsOneWidget);

    await unmountTree(tester);
  });
}
