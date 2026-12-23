// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get todayTitle => 'Today';

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String get greetingNight => 'Good night';

  @override
  String todayDoneOf(int done, int total) {
    return '$done of $total done';
  }

  @override
  String tasksCount(int count) {
    return '$count tasks';
  }

  @override
  String get inboxTitle => 'Inbox';

  @override
  String get spacesTitle => 'Categories';

  @override
  String get calendarTitle => 'Calendar';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get quickAddHint => 'Add task quickly...';

  @override
  String get pasteAction => 'Paste';

  @override
  String get clipboardEmpty => 'Clipboard is empty. Copy some text first.';

  @override
  String get repeatLastTask => 'Repeat last task';

  @override
  String historySuggestion(String title) {
    return 'Similar to: $title';
  }

  @override
  String get emptyToday =>
      'No tasks today. Enjoy your time, or plan for tomorrow?';

  @override
  String get undo => 'Undo';

  @override
  String get done => 'Done';

  @override
  String get snooze1h => 'Snooze 1 hour';

  @override
  String morningSummary(int classes, int tasks) {
    return 'Today: $classes classes, $tasks tasks.';
  }

  @override
  String get addSpace => 'Add Category';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get spaceName => 'Category name';

  @override
  String get spaceCode => 'Code (optional)';

  @override
  String get taskTitle => 'Task Title';

  @override
  String get taskNotes => 'Notes';

  @override
  String get taskContainer => 'Category';

  @override
  String get taskDeadline => 'Deadline';

  @override
  String get taskPriority => 'Priority';

  @override
  String get priorityLow => 'Low';

  @override
  String get priorityMedium => 'Medium';

  @override
  String get priorityHigh => 'High';

  @override
  String get pickDate => 'Pick date';

  @override
  String get addTask => 'Add Task';

  @override
  String get editTask => 'Edit Task';

  @override
  String get taskDetail => 'Task Detail';

  @override
  String get language => 'Language';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get exportBackup => 'Export Backup JSON';

  @override
  String get importBackup => 'Import Backup JSON';

  @override
  String get checkReminder => 'Check Reminder';

  @override
  String get welcome => 'Welcome';

  @override
  String get addFirstSpace => 'Add Your First Category';

  @override
  String get start => 'Start';

  @override
  String get back => 'Back';

  @override
  String get saveContinue => 'Save & Continue';

  @override
  String get finish => 'Finish';

  @override
  String get chooseLanguage => 'Choose Language';

  @override
  String get indonesian => 'Indonesian';

  @override
  String get english => 'English';

  @override
  String get chooseLevel => 'Choose Level';

  @override
  String get college => 'College';

  @override
  String get school => 'School';

  @override
  String get spaceNameLabel => 'Category Name';

  @override
  String inboxCount(int count) {
    return '$count notes not yet organized.';
  }

  @override
  String get reminderIn7Days => 'Deadline in 7 days';

  @override
  String get reminderIn3Days => 'Deadline in 3 days';

  @override
  String get reminderIn1Day => 'Deadline tomorrow';

  @override
  String get reminderIn3Hours => 'Deadline in 3 hours';

  @override
  String get reminderIn30Minutes => 'Deadline in 30 minutes';

  @override
  String get reminderSnoozed => 'Reminder snoozed for 1 hour';

  @override
  String get testNotificationTitle => 'Reminder test';

  @override
  String get testNotificationBody => 'If you can read this, reminders work.';

  @override
  String get testNotification => 'Test notification in 1 minute';

  @override
  String get notifPermission => 'Notification permission';

  @override
  String get exactAlarmPermission => 'Exact alarm permission';

  @override
  String get batteryOptimization => 'Battery optimization';

  @override
  String get statusGranted => 'Granted';

  @override
  String get statusDenied => 'Denied';

  @override
  String get statusUnknown => 'Unknown';

  @override
  String get openSystemSettings => 'Open system settings';

  @override
  String get testHistory => 'Test history';

  @override
  String get batteryGuide =>
      'Some brands such as Xiaomi, Oppo, Realme and Samsung hold back background notifications. Turn battery optimization off for Lekas so reminders always arrive.';

  @override
  String get reminderCheckHint =>
      'Run the test below and check whether the notification arrives within a minute.';

  @override
  String get permissionExplain =>
      'Lekas needs notification permission so deadline reminders reach your phone.';

  @override
  String get allow => 'Allow';

  @override
  String get notNow => 'Not now';

  @override
  String get backupTitle => 'Backup Data';

  @override
  String exportedTo(String path) {
    return 'Exported to: $path';
  }

  @override
  String importedTasks(int count) {
    return 'Imported: $count tasks';
  }

  @override
  String get exportFailed => 'Export failed. Try again.';

  @override
  String get importFailed =>
      'Import failed. Your existing data was left untouched.';

  @override
  String get recordNotFound => 'Record not found.';

  @override
  String attachmentTooBig(int limit) {
    return 'That file is too large. The limit is $limit MB.';
  }

  @override
  String get autoBackupFolder => 'Pick Auto Backup Folder';

  @override
  String get autoBackupFolderHint => 'For automatic weekly backups';

  @override
  String folderPicked(String path) {
    return 'Folder: $path';
  }

  @override
  String get shareAsTextTitle => 'Share as Text';

  @override
  String get taskDependenciesTitle => 'Task Dependencies';

  @override
  String get taskDependenciesBody => 'Tasks waiting for other tasks to finish.';

  @override
  String get noDependenciesYet => 'No prerequisites yet.';

  @override
  String get addPrerequisiteLabel => 'Add prerequisite';

  @override
  String get searchTaskLabel => 'Search tasks';

  @override
  String get noOtherTasks => 'No other tasks yet.';

  @override
  String get dependencyCycleError =>
      'That would create a loop. Pick a different task.';

  @override
  String get taskUnblockedTitle => 'Ready to start';

  @override
  String get importScheduleOcrTitle => 'Import Schedule from Screenshot';

  @override
  String get weeklyLoadMapTitle => 'Weekly Load Map';

  @override
  String get projectMilestoneTitle => 'Projects and Milestones';

  @override
  String get freeTimeSuggestionTitle => 'Free Time Suggestions';

  @override
  String get gradeSimulatorTitle => 'Grade Simulator';

  @override
  String get examStudyPlanTitle => 'Exam Study Plan';

  @override
  String get taskListTitle => 'Task List';

  @override
  String get taskListBody => 'Task list.';

  @override
  String get encryptedBackupTitle => 'Encrypted Backup';

  @override
  String get enableBackupEncryption => 'Enable Backup Encryption';

  @override
  String get backupEncryptionMethod => 'AES-GCM with a password';

  @override
  String get passwordWarning => 'Warning';

  @override
  String get passwordLostWarning =>
      'A lost password means the backup cannot be opened.';

  @override
  String get voiceQuickAddTitle => 'Voice Quick Add';

  @override
  String get voiceQuickAddHint => 'Tap the microphone to speak a task';

  @override
  String get startRecording => 'Start Recording';

  @override
  String get defaultChecklistTitle => 'Default Checklist per Course';

  @override
  String get checklistLaptop => 'Laptop';

  @override
  String get checklistLanCable => 'LAN Cable';

  @override
  String get checklistPrintReport => 'Printed Lab Report';

  @override
  String get demoModeTitle => 'Demo Mode';

  @override
  String get trySampleData => 'Try with Sample Data';

  @override
  String get trySampleDataSubtitle => 'Creates one demo course with 3 tasks';

  @override
  String get schoolSampleDataSubtitle =>
      'Creates one demo subject with 3 tasks';

  @override
  String get schoolSampleSubjectName => 'Mathematics (Demo)';

  @override
  String get schoolDemoTask1 => 'Practice exercises, chapter 3';

  @override
  String get schoolDemoTask2 => 'Essay about the water cycle';

  @override
  String get schoolDemoTask3 => 'Science presentation slides';

  @override
  String get schoolDemoScore1Label => 'Daily 1';

  @override
  String get schoolDemoScore2Label => 'Daily 2';

  @override
  String get schoolDemoScore3Label => 'Midterm';

  @override
  String get deleteSampleData => 'Delete Sample Data';

  @override
  String get deleteSampleDataSubtitle => 'Delete all sample data';

  @override
  String get appLockTitle => 'App Lock';

  @override
  String get appLockOn => 'On';

  @override
  String get appLockOff => 'Off';

  @override
  String get changePinLabel => 'Change PIN';

  @override
  String get pinLabel => 'PIN';

  @override
  String get pinConfirmLabel => 'Confirm PIN';

  @override
  String get pinMismatch => 'PINs do not match';

  @override
  String get pinTooShort => 'Use 4 to 6 digits';

  @override
  String get wrongPin => 'Wrong PIN';

  @override
  String get unlockLabel => 'Unlock';

  @override
  String get unlockTitle => 'Unlock Lekas';

  @override
  String get levelLabel => 'Level';

  @override
  String get enableAppLock => 'Enable App Lock';

  @override
  String get appLockMethod => 'Fingerprint or PIN';

  @override
  String get schoolModeTheme => 'High School Mode Theme';

  @override
  String get schoolModeThemeSubtitle => 'Switch the wording to high school';

  @override
  String get iconShortcutsTitle => 'Notification Settings';

  @override
  String get notificationChannelsTitle => 'Notification Settings';

  @override
  String get notificationChannelsHint =>
      'Lekas asks Android to handle notifications. Android owns the final say: you can mute, block or uninstall any channel from this screen.';

  @override
  String get appIconShortcut => 'App Icon Shortcut';

  @override
  String get appIconShortcutSubtitle =>
      'Long press the launcher icon: Add Task, Today, Inbox';

  @override
  String get quickSettingsTile => 'Quick Settings Tile';

  @override
  String get quickSettingsTileSubtitle =>
      'One tap from the notification shade opens Quick Add';

  @override
  String get optionalPersistentNotification =>
      'Optional Persistent Notification';

  @override
  String get optionalPersistentNotificationSubtitle =>
      'Quick typing column (off by default)';

  @override
  String get globalQuickLinksTitle => 'Global Quick Links';

  @override
  String get quickLinkSiakad => 'SIAKAD';

  @override
  String get addQuickLink => 'Add quick link';

  @override
  String get linkTitleLabel => 'Name';

  @override
  String get deleteQuickLink => 'Delete link?';

  @override
  String get emptyQuickLinks =>
      'No quick links yet. Tap the plus button to add the sites you open every day.';

  @override
  String get quickLinkELearning => 'Campus E-Learning';

  @override
  String get quickLinkLibrary => 'Library';

  @override
  String get simpleRecurringTasksTitle => 'Simple Recurring Tasks';

  @override
  String get recurringTasksExplainer =>
      'Pick a rhythm and a name. Every time you check the task off in Today, the next one is created automatically.';

  @override
  String get repeatDaily => 'Daily';

  @override
  String get repeatDailySubtitle => 'Every day';

  @override
  String get repeatWeekly => 'Weekly';

  @override
  String get repeatWeeklySubtitle => 'A specific day every week';

  @override
  String get repeatMonthly => 'Monthly';

  @override
  String get repeatMonthlySubtitle => 'A specific date every month';

  @override
  String get duplicateDetectionTitle => 'Duplicate Detection';

  @override
  String get duplicateDetectionItemSubtitle => 'Duplicate check for this task';

  @override
  String get semesterStatsTitle => 'Semester Statistics and Recap';

  @override
  String get onTimePercentage => 'On-Time Percentage';

  @override
  String get busiestCourse => 'Busiest Course';

  @override
  String get attendanceRecap => 'Attendance Recap';

  @override
  String get weeklyTrend => 'Weekly Trend';

  @override
  String get exportImagePdfTitle => 'Share Reports';

  @override
  String get exportWeekSchedule => 'Export Week Schedule';

  @override
  String get exportWeekScheduleSubtitle =>
      'Share this week\'s schedule as text';

  @override
  String get exportTaskList => 'Export Task List';

  @override
  String get exportTaskListSubtitle => 'Share the task list as text';

  @override
  String get exportGradeRecap => 'Export Grade Recap';

  @override
  String get exportGradeRecapSubtitle =>
      'Share grade weights per course as text';

  @override
  String get exportDeadlineHistory => 'Export Deadline History';

  @override
  String get exportDeadlineHistorySubtitle =>
      'Share deadline change history as text';

  @override
  String get shortcutsTitle => 'Shortcuts';

  @override
  String get toolsTitle => 'Tools';

  @override
  String get widgetTaskListSubtitle => '3-6 rows with checkboxes';

  @override
  String get widgetTodayClasses => 'Today\'s Classes';

  @override
  String get widgetTodayClassesSubtitle => 'Short schedule';

  @override
  String get widgetExamCountdown => 'Exam Countdown';

  @override
  String get widgetExamCountdownSubtitle => 'Countdown to the next exam';

  @override
  String get widgetTodayFocus => 'Today\'s Focus';

  @override
  String get widgetTodayFocusSubtitle => 'Three focus tasks with checkboxes';

  @override
  String get todayFocusTitle => 'Today\'s Focus';

  @override
  String get ocrScreenshotTitle => 'Screenshot OCR';

  @override
  String get chooseScreenshot => 'Choose Screenshot';

  @override
  String get chooseScreenshotSubtitle => 'Pick an image to extract its text';

  @override
  String extractedFile(String path) {
    return 'Extracted: $path';
  }

  @override
  String get ocrLimitations => 'OCR Limitations';

  @override
  String get ocrLimitationsSubtitle =>
      'OCR results on handwriting or tilted photos will be poor.';

  @override
  String get gradePredictionTitle => 'Grade Prediction';

  @override
  String get noGradeComponents => 'No grade components yet.';

  @override
  String weightPercentLabel(String percent) {
    return 'Weight: $percent%';
  }

  @override
  String get autoBackupTitle => 'Automatic Backup';

  @override
  String get weeklyBackup => 'Weekly Backup';

  @override
  String get weeklyBackupSubtitle => 'Automatic backup to the chosen folder';

  @override
  String backupFolderPicked(String path) {
    return 'Backup folder: $path';
  }

  @override
  String get keepLast4Backups => 'Keep the Last 4 Backups';

  @override
  String get keepLast4BackupsSubtitle =>
      'Older backups are deleted automatically';

  @override
  String get warnOlderThan14Days => 'Warn When Older Than 14 Days';

  @override
  String get warnOlderThan14DaysSubtitle =>
      'Warn when the last backup is older than 14 days';

  @override
  String get deadlineHistoryTitle => 'Deadline History';

  @override
  String get emptyDeadlineHistory => 'No deadline changes yet.';

  @override
  String deadlineChangeLabel(String oldValue, String newValue) {
    return '$oldValue → $newValue';
  }

  @override
  String get mergeImportTitle => 'Import and Merge';

  @override
  String get importAndMergeBackup => 'Import and Merge Backup';

  @override
  String get importAndMergeBackupSubtitle =>
      'Merge data from a backup with the current data';

  @override
  String mergedTasks(int count) {
    return 'Merged: $count tasks';
  }

  @override
  String actionFailed(String error) {
    return 'Failed: $error';
  }

  @override
  String get multiLineQuickAddTitle => 'Multi-Line Quick Add';

  @override
  String get pasteMultipleLinesLabel =>
      'Paste several lines (one line = one task)';

  @override
  String tasksWillBeCreated(int count) {
    return '$count tasks will be created';
  }

  @override
  String get createTasks => 'Create Tasks';

  @override
  String get trashTitle => 'Trash';

  @override
  String get emptyTrash => 'Trash is empty.';

  @override
  String deletedAtLabel(String date) {
    return 'Deleted: $date';
  }

  @override
  String get restoreLabel => 'Restore';

  @override
  String get deletePermanentlyLabel => 'Delete permanently';

  @override
  String get deletePermanentlyBody =>
      'This task is gone for good and cannot be undone.';

  @override
  String get attachmentsTitle => 'Attachments';

  @override
  String get classContactsLinksTitle => 'Class Contacts and Links';

  @override
  String get lecturerLabel => 'Lecturer / Teacher';

  @override
  String get roomLabel => 'Room';

  @override
  String get classLinkLabel => 'Class Link';

  @override
  String get openLecturerWhatsApp => 'Open Lecturer WhatsApp';

  @override
  String get copyRoomNumber => 'Copy Room Number';

  @override
  String get examStudyMaterialsTitle => 'Exams and Study Materials';

  @override
  String get noExamsYet => 'No exams yet.';

  @override
  String daysRemaining(int days) {
    return '$days days left';
  }

  @override
  String get examNoDeadline => 'Someday';

  @override
  String get quizLabel => 'Quiz';

  @override
  String get midtermLabel => 'Midterm';

  @override
  String get finalExamLabel => 'Final';

  @override
  String get morningNightSummaryTitle => 'Morning and Night Summary';

  @override
  String get todaySummary => 'Today\'s Summary';

  @override
  String get todayTasksLabel => 'Today\'s tasks';

  @override
  String get tomorrowTasksLabel => 'Tomorrow\'s tasks';

  @override
  String get overdueTasksLabel => 'Overdue tasks';

  @override
  String get doneTodayLabel => 'Done today';

  @override
  String get summaryScheduleNote =>
      'Morning summary sent at 07:00\nNight wrap-up sent at 20:30';

  @override
  String get searchFilterTitle => 'Search and Filter';

  @override
  String get searchTitleOrNotesLabel => 'Search title or notes';

  @override
  String get filterLabel => 'Filter';

  @override
  String get filterSubtitle => 'Category, status, sort';

  @override
  String get newSemester => 'New Semester';

  @override
  String get semesterPeriodExample => 'Example: Even 2026/2027';

  @override
  String get deleteLabel => 'Delete';

  @override
  String get createNewSemester => 'Create New Semester';

  @override
  String get snoozeReminderTitle => 'Snooze Reminder';

  @override
  String get pickSnoozeTimeLabel => 'Pick a snooze time:';

  @override
  String get oneHourLabel => '1 hour';

  @override
  String get tonight7pmLabel => 'Tonight 19:00';

  @override
  String get tomorrow7amLabel => 'Tomorrow 07:00';

  @override
  String get weekendLabel => 'Weekend';

  @override
  String get pickTimeLabel => 'Pick time';

  @override
  String get meetingNotesTitle => 'Meeting Notes';

  @override
  String get noteTitleLabel => 'Note title';

  @override
  String get noteBodyLabel => 'Note body';

  @override
  String get noMeetingNotesYet => 'No meeting notes yet.';

  @override
  String get untitledNote => 'Untitled';

  @override
  String get submissionMethodTitle => 'Submission Method';

  @override
  String get submissionMethodLabel => 'Submission method';

  @override
  String get submitMethodPaper => 'Paper / Hard Copy';

  @override
  String get othersLabel => 'Others';

  @override
  String get submitTargetLabel => 'Destination (email, LMS class, room)';

  @override
  String get filenamePatternLabel => 'File Name Pattern';

  @override
  String componentWeightTitle(String spaceName) {
    return 'Component Weight - $spaceName';
  }

  @override
  String get weightPercentFieldLabel => 'Weight (%)';

  @override
  String weightTotalMustBe100(String total) {
    return 'Weight total: $total%, must be 100%';
  }

  @override
  String get assignmentLabel => 'Assignment';

  @override
  String get attendanceLabel => 'Attendance';

  @override
  String get subtasksTitle => 'Subtasks';

  @override
  String get noSubtasksYet => 'No subtasks yet.';

  @override
  String get editSubtaskTitle => 'Edit Subtask';

  @override
  String get personalTargetTitle => 'Personal Target';

  @override
  String get targetCompletionDate => 'Target Completion';

  @override
  String get notSetYet => 'Not set yet';

  @override
  String get attendanceTitle => 'Attendance';

  @override
  String get presentLabel => 'Present';

  @override
  String get remainingAbsenceQuota => 'Remaining Absence Quota';

  @override
  String get markLabel => 'Mark';

  @override
  String get absentLabel => 'Absent';

  @override
  String get excusedLabel => 'Excused';

  @override
  String get sickLabel => 'Sick';

  @override
  String get shareIntakeTitle => 'Tasks from Sharing';

  @override
  String get shareIntakeHint =>
      'Check the sentences you want as tasks, then correct them with the chips.';

  @override
  String get shareNoCandidates =>
      'No matching sentence. Save as a single task.';

  @override
  String get saveSelected => 'Save Checked';

  @override
  String savedTasksCount(int count) {
    return 'Saved: $count tasks';
  }

  @override
  String get savedViewsTitle => 'Saved Views';

  @override
  String get saveViewTitle => 'Save View';

  @override
  String get viewNameLabel => 'View name';

  @override
  String get overdueTaskReminderTitle => 'Overdue Task Reminder';

  @override
  String get noOverdueTasks => 'No overdue tasks.';

  @override
  String overdueDaysLabel(int days, String deadline) {
    return '$days days late. Deadline: $deadline';
  }

  @override
  String get resetDeadlineLabel => 'Reset';

  @override
  String priorityBadgeLabel(String value) {
    return 'Priority $value';
  }

  @override
  String deadlineAtLabel(String value) {
    return 'Deadline: $value';
  }

  @override
  String estimateMinutesLabel(int minutes) {
    return 'Estimate: $minutes minutes';
  }

  @override
  String subtaskProgressLabel(int done, int total) {
    return 'Subtasks ($done/$total)';
  }

  @override
  String get addLabel => 'Add';

  @override
  String get reopenTooltip => 'Reopen';

  @override
  String get markDoneTooltip => 'Mark as done';

  @override
  String get addSubtaskTitle => 'Add Subtask';

  @override
  String get subtaskTitleHint => 'Subtask title';

  @override
  String get statusTodo => 'To do';

  @override
  String get statusDoing => 'In progress';

  @override
  String get statusRevision => 'Revision';

  @override
  String get taskModeGroup => 'Group';

  @override
  String get emptyInboxNote => 'No notes yet.';

  @override
  String get noNotesLabel => 'No notes';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get quickAddMenuLabel => 'Quick Add Task';

  @override
  String get smartSnoozeLabel => 'Smart Snooze';

  @override
  String get morningNightSummaryShort => 'Morning/Night Summary';

  @override
  String get overdueTasksMenuLabel => 'Overdue Tasks';

  @override
  String get exportBackupShort => 'Export Backup';

  @override
  String get importBackupShort => 'Import Backup';

  @override
  String get emptySpaces => 'No categories yet.';

  @override
  String spaceCodeValue(String value) {
    return 'Code: $value';
  }

  @override
  String spaceLevelValue(String value) {
    return 'Level: $value';
  }

  @override
  String spacePeriodValue(String value) {
    return 'Semester: $value';
  }

  @override
  String spaceSksValue(String value) {
    return 'Credits: $value';
  }

  @override
  String spaceTargetGradeValue(String value) {
    return 'Target grade: $value';
  }

  @override
  String get classScheduleTitle => 'Class Schedule';

  @override
  String get tasksMenuLabel => 'Tasks';

  @override
  String get componentWeightLabel => 'Component Weight';

  @override
  String get defaultChecklistShort => 'Default Checklist';

  @override
  String get startTimeLabel => 'Start time (HH:MM)';

  @override
  String get endTimeLabel => 'End time (HH:MM)';

  @override
  String get emptyClassSchedule => 'No class schedule yet.';

  @override
  String get monday => 'Monday';

  @override
  String get tuesday => 'Tuesday';

  @override
  String get wednesday => 'Wednesday';

  @override
  String get thursday => 'Thursday';

  @override
  String get friday => 'Friday';

  @override
  String get saturday => 'Saturday';

  @override
  String get sunday => 'Sunday';

  @override
  String get welcomeSubtitle =>
      'Lekas helps you record tasks and course deadlines.';

  @override
  String get enterFirstCourseSubtitle => 'Enter your first course name.';

  @override
  String get firstCourseFallback => 'First Course';

  @override
  String get allLabel => 'All';

  @override
  String get typeLabReport => 'Lab report';

  @override
  String get typePaper => 'Paper';

  @override
  String get typePresentation => 'Presentation';

  @override
  String get emptyTaskList => 'No tasks yet.';

  @override
  String get typeLabel => 'Type';

  @override
  String get attachmentFileMissing => 'The file is no longer on this device.';

  @override
  String get viewSaved => 'View saved';

  @override
  String get deleteSavedView => 'Delete view?';

  @override
  String get emptySavedViews =>
      'No saved views yet. Use the bookmark icon on Search & Filter to save one.';

  @override
  String get tapToOpenView => 'Tap to open';

  @override
  String get openLabel => 'Open';

  @override
  String get noDuplicateFound => 'No duplicate found for this task.';

  @override
  String get saved => 'Saved';

  @override
  String get copiedToClipboard => 'Copied to clipboard';

  @override
  String get noStatsDataYet => 'No data for this statistic yet.';

  @override
  String attendanceSavedToday(String status) {
    return 'Attendance recorded for today: $status';
  }

  @override
  String get featureNotAvailable => 'This feature is not available yet.';

  @override
  String get enabledLabel => 'Enabled';

  @override
  String get disabledLabel => 'Disabled';

  @override
  String spaceCreated(String name) {
    return 'Category created: $name';
  }

  @override
  String get deleted => 'Deleted';

  @override
  String get sampleDataRemoved => 'Sample data removed';

  @override
  String get sectionOverdue => 'Overdue';

  @override
  String get sectionDoing => 'In progress';

  @override
  String get sectionToday => 'Today and tomorrow';

  @override
  String get sectionThisWeek => 'This week';

  @override
  String get sectionUpcoming => 'Upcoming';

  @override
  String get sectionWaiting => 'Waiting';

  @override
  String get sectionSomeday => 'Someday';

  @override
  String get reasonOverdue => 'Past deadline';

  @override
  String reasonDueInHours(int hours) {
    return '$hours hours left';
  }

  @override
  String get reasonHighPriority => 'High priority';

  @override
  String get reasonTightEstimate => 'Estimate is tight';

  @override
  String reasonTimeLeft(int hours) {
    return '$hours hours to go';
  }

  @override
  String get reasonNoDeadline => 'No deadline';

  @override
  String reasonWeight(String percent) {
    return 'weight $percent%';
  }

  @override
  String get warningTitle => 'Warning';

  @override
  String get warningPermissionRevoked =>
      'Reminder permission was revoked. Tap to open settings.';

  @override
  String warningInboxPile(int count) {
    return 'Inbox is piling up: $count tasks without a course. Tap to clear it.';
  }

  @override
  String warningBusyWeek(int count) {
    return 'Busy week: $count tasks due. Tap to review.';
  }

  @override
  String get closeLabel => 'Close';

  @override
  String selectedCount(int count) {
    return '$count selected';
  }

  @override
  String get selectAllLabel => 'Select all';

  @override
  String get reorderLabel => 'Reorder';

  @override
  String get archiveLabel => 'Archive';

  @override
  String get archiveActive => 'Active';

  @override
  String get archiveArchive => 'Archive';

  @override
  String get archiveEmptyText =>
      'No archived categories here. When you archive a category it waits here, and you can restore it or delete it for good.';

  @override
  String get deleteSpaceTitle => 'Delete category';

  @override
  String get deleteSpaceBody =>
      'This removes the category with its schedule, attendance, notes, grade components and checklists. Its tasks move to the Inbox. This cannot be undone.';

  @override
  String get spaceRestored => 'Category restored';

  @override
  String get drawerSectionTasks => 'Tasks';

  @override
  String get drawerSectionData => 'Data';

  @override
  String get drawerSectionSystem => 'System';

  @override
  String get editSpaceTitle => 'Edit category';

  @override
  String get taskDeletedUndo => 'Task deleted';

  @override
  String tasksRestored(int count) {
    return '$count tasks restored';
  }

  @override
  String spacesArchivedUndo(int count) {
    return '$count categories archived';
  }

  @override
  String get taskCompletedUndo => 'Task completed';

  @override
  String tasksDeletedUndo(int count) {
    return '$count tasks deleted';
  }

  @override
  String bulkUpdated(int count) {
    return '$count tasks updated';
  }

  @override
  String snoozeSet(String time) {
    return 'Reminder snoozed to $time';
  }

  @override
  String get reminderIn6Hours => 'Deadline in 6 hours';

  @override
  String get reminderIn12Hours => 'Deadline in 12 hours';

  @override
  String get reminderIn18Hours => 'Deadline in 18 hours';

  @override
  String groupedReminderTitle(int count) {
    return '$count tasks due soon';
  }

  @override
  String get summaryReminderTitle => 'Reminder digest';

  @override
  String summaryReminderBody(int count) {
    return '$count reminders folded into this digest';
  }

  @override
  String get reminderIntensity => 'Reminder intensity';

  @override
  String get intensityCalm => 'Calm: 1 day and 3 hours';

  @override
  String get intensityNormal => 'Normal: 3 days, 1 day, 3 hours, 30 minutes';

  @override
  String get intensityEager => 'Eager: plus every 6 hours on the deadline day';

  @override
  String get notificationBudget => 'Daily notification budget';

  @override
  String budgetPerDay(int count) {
    return '$count notifications per day';
  }

  @override
  String overdueDigestBody(int count) {
    return '$count tasks passed their deadline. Tap to review the list.';
  }

  @override
  String get overdueReminderToggle => 'One notification a day at 09:00';

  @override
  String get morningSummaryNotificationTitle => 'Morning summary';

  @override
  String morningSummaryMostUrgent(String title, String time) {
    return 'Most urgent: $title (due $time)';
  }

  @override
  String get summaryMorningToggle => 'Sent at 07:00';

  @override
  String get eveningSummaryTitle => 'Evening wrap-up';

  @override
  String eveningSummaryBody(int count) {
    return '$count tasks are due tomorrow. Check now?';
  }

  @override
  String get summaryEveningToggle =>
      'Sent at 20:30 when tasks are due tomorrow';

  @override
  String get weeklySummaryTitle => 'Weekly summary';

  @override
  String weeklySummaryOnTime(int count) {
    return '$count tasks finished on time this week.';
  }

  @override
  String weeklySummaryBusiest(String name, int count) {
    return 'Busiest course next week: $name ($count tasks).';
  }

  @override
  String weeklySummaryBackup(int days) {
    return 'Last backup $days days ago.';
  }

  @override
  String get summaryWeeklyToggle => 'Sunday night at 20:30';

  @override
  String get tagsLabel => 'Tags';

  @override
  String get tagsHint => 'Comma separated, for example revision, group';

  @override
  String get editTagsTitle => 'Edit tags';

  @override
  String get sectionPinned => 'Pinned';

  @override
  String get pinTaskLabel => 'Pin to the top of Today';

  @override
  String get duplicateTask => 'Duplicate task';

  @override
  String get duplicatedToast => 'Task copy created';

  @override
  String get taskTemplatesTitle => 'Task Templates';

  @override
  String get emptyTemplates =>
      'No templates yet. Open a task detail and choose Save as template.';

  @override
  String templateSummary(int subtasks, int minutes) {
    return '$subtasks subtasks, $minutes minutes estimated';
  }

  @override
  String templateSubtaskCount(int count) {
    return '$count subtasks';
  }

  @override
  String get saveAsTemplate => 'Save as template';

  @override
  String get templateNameLabel => 'Template name';

  @override
  String get templateUsedToast => 'New task created from the template';

  @override
  String get templateSavedToast => 'Template saved';

  @override
  String attendanceProgress(int attended, int planned) {
    return 'Attended $attended of $planned meetings';
  }

  @override
  String attendanceLimitNote(int percent, int limit) {
    return 'Absence limit $percent percent, $limit used';
  }

  @override
  String attendanceRemaining(int count) {
    return '$count absences left';
  }

  @override
  String get attendanceLastOne => 'Only one absence left. Careful.';

  @override
  String get attendanceExhausted =>
      'Absences used up, you are at the campus minimum.';

  @override
  String get totalMeetingsLabel => 'Planned meetings';

  @override
  String get absentLimitLabel => 'Maximum absences (percent)';

  @override
  String get excusedCountsLabel => 'Excused and sick count as absent';

  @override
  String morningSummaryQuotaLast(String name) {
    return 'Absence quota for $name has 1 left, careful today.';
  }

  @override
  String morningSummaryQuotaOut(String name) {
    return 'Absence quota for $name is used up.';
  }

  @override
  String get chooseFocusAction => 'Choose today\'s focus';

  @override
  String get pickFocusLabel => 'Pick tasks';

  @override
  String get focusLimitToast => 'Today\'s focus is full, three tasks at most';

  @override
  String get focusAllDoneMsg => 'All focus tasks of today are done.';

  @override
  String get focusEmpty => 'No focus yet today. Pick up to 3 tasks.';

  @override
  String get focusRemoveTooltip => 'Remove from focus';

  @override
  String get attendPromptTitle => 'Mark attendance';

  @override
  String attendPromptBody(String name) {
    return '$name class ended 10 minutes ago.';
  }

  @override
  String get attendPromptAction => 'Mark now';

  @override
  String get attendPromptToggle => 'Mark attendance reminder';

  @override
  String get attendPromptToggleHint => 'Appears 10 minutes after class ends';

  @override
  String continueFocusQuestion(int count) {
    return 'Carry over $count focus tasks from yesterday?';
  }

  @override
  String get continueFocusAction => 'Carry over';

  @override
  String eveningBringLine(String items) {
    return 'Bring tomorrow: $items';
  }

  @override
  String eveningBringMore(Object count) {
    return '(+$count more)';
  }

  @override
  String chipEstimateHours(int hours) {
    return 'Estimate: $hours hours';
  }

  @override
  String get chipSubmitLms => 'Submit via LMS';

  @override
  String get chipSubmitEmail => 'Submit via email';

  @override
  String get chipSubmitPaper => 'Submit printed';

  @override
  String chipFilename(String pattern) {
    return 'Check pattern: $pattern';
  }

  @override
  String chipSubtasks(int count) {
    return '$count subtasks';
  }

  @override
  String chipLinks(int count) {
    return '$count links';
  }

  @override
  String chipNote(String note) {
    return 'Note: $note';
  }

  @override
  String get chipPriorityConflict => 'Mixed priority';

  @override
  String get micUnavailable =>
      'Speech recognition is not available on this device.';

  @override
  String get micPermissionDenied =>
      'Microphone permission is needed for Voice Quick Add.';

  @override
  String get voiceListening => 'Listening...';

  @override
  String get appVersionLabel => 'App version';

  @override
  String get accentColor => 'Accent color';

  @override
  String get fontSize => 'Font size';

  @override
  String get fontSmall => 'Small';

  @override
  String get fontNormal => 'Normal';

  @override
  String get fontLarge => 'Large';

  @override
  String get fontXlarge => 'Extra large';

  @override
  String get colorDefault => 'Default';

  @override
  String get previewLight => 'Light';

  @override
  String get previewDark => 'Dark';

  @override
  String get presetMidnight => 'Midnight';

  @override
  String get presetSunset => 'Sunset';

  @override
  String get presetForest => 'Forest';

  @override
  String get semesterTitle => 'Semester';

  @override
  String get semesterActiveLabel => 'Active Semester';

  @override
  String get semesterOtherLabel => 'Other Semesters';

  @override
  String courseCount(int count) {
    return '$count courses';
  }

  @override
  String subjectCount(int count) {
    return '$count subjects';
  }

  @override
  String openTasksCount(int count) {
    return '$count open';
  }

  @override
  String tasksDoneOf(int done, int total) {
    return '$done of $total tasks done';
  }

  @override
  String semesterOverdue(int count) {
    return '$count overdue';
  }

  @override
  String get manageCoursesLabel => 'Manage Courses';

  @override
  String get courseListTitle => 'Courses This Semester';

  @override
  String get makeActiveLabel => 'Activate';

  @override
  String get noSemesterTitle => 'No semester yet';

  @override
  String get noSemesterBody =>
      'Create your first semester to group your courses.';

  @override
  String get semesterCreated => 'Semester created';

  @override
  String get semesterDeleted => 'Semester deleted';

  @override
  String get semesterDeleteTitle => 'Delete Semester?';

  @override
  String get semesterDeleteBody =>
      'Every category in this semester is deleted with its schedule, notes, grades and attendance. Its tasks move to the Inbox. This cannot be undone.';

  @override
  String get editSemesterLabel => 'Rename semester';

  @override
  String get clearDeadline => 'Clear';

  @override
  String get resetLabel => 'Reset';

  @override
  String get statusLabel => 'Status';

  @override
  String get pendingLabel => 'Not done';

  @override
  String get doneLabel => 'Done';

  @override
  String get sortLabel => 'Sort by';

  @override
  String get sortDeadlineAsc => 'Nearest deadline first';

  @override
  String get sortDeadlineDesc => 'Farthest deadline first';

  @override
  String get sortCreatedDesc => 'Recently created first';

  @override
  String get sortPriorityHighFirst => 'Highest priority first';

  @override
  String get groupByCategory => 'Group by category';

  @override
  String get listViewLabel => 'List';

  @override
  String get noFilterMatch => 'No tasks match this filter.';

  @override
  String get noCategoryFallback => 'Uncategorized';

  @override
  String get tapToCheckUpdates => 'Tap to check for the latest version';

  @override
  String get autoUpdateCheckTitle => 'Automatic update check';

  @override
  String get autoUpdateCheckSubtitle =>
      'Once a day on launch; sends nothing to us';

  @override
  String get updateAvailableTitle => 'Update available';

  @override
  String updateAvailableBody(String version) {
    return 'Lekas $version is available. Download and install the new APK to stay current.';
  }

  @override
  String updateAvailableShort(String version) {
    return 'Update available: $version';
  }

  @override
  String get updateDownload => 'Download';

  @override
  String get updateLater => 'Later';

  @override
  String appUpToDate(String version) {
    return 'You are on the latest version ($version)';
  }

  @override
  String get updateCheckFailed =>
      'Could not check for updates. Check your connection.';

  @override
  String get kategoriTitle => 'Categories';

  @override
  String get addCategory => 'New Category';

  @override
  String get categoryNameLabel => 'Category name';

  @override
  String get kategoriEmpty =>
      'No categories yet. Create one for organizations, committees or communities.';

  @override
  String get uncategorizedInfo => 'Tasks without a category land here';

  @override
  String get mataKuliahTitle => 'Courses';

  @override
  String get addCourse => 'New Course';

  @override
  String get bringItemLabel => 'What to bring';

  @override
  String get addBringItem => 'Add item';

  @override
  String get editBringItem => 'Edit item';

  @override
  String get bringItemDeleted => 'Item deleted';

  @override
  String emptyBringList(String name) {
    return 'Nothing to bring for $name yet.';
  }

  @override
  String get broughtLabel => 'Brought';

  @override
  String get attendanceHistory => 'History';

  @override
  String get attendanceHistoryEmpty => 'No attendance records yet.';

  @override
  String get editAttendanceRecord => 'Edit record';

  @override
  String get deleteAttendanceRecord => 'Delete record?';

  @override
  String get deleteAttendanceRecordBody =>
      'This attendance record will be deleted.';

  @override
  String get attendanceRecordDeleted => 'Record deleted';

  @override
  String get attendanceNoteLabel => 'Note (optional)';

  @override
  String get dateLabel => 'Date';

  @override
  String get editLabel => 'Edit';

  @override
  String get weekdayLabel => 'Day';

  @override
  String get classKindLabel => 'Kind';

  @override
  String get kindLecture => 'Lecture';

  @override
  String get kindLab => 'Lab';

  @override
  String get classScheduleHint => 'Lectures and labs with times and rooms';

  @override
  String get addClassSlot => 'Add class';

  @override
  String get editClassSlot => 'Edit class';

  @override
  String get deleteClassSlot => 'Delete class?';

  @override
  String get deleteClassSlotBody => 'This slot will be removed.';

  @override
  String get classTimeOrderError => 'End must be after start.';

  @override
  String get monShort => 'Mon';

  @override
  String get tueShort => 'Tue';

  @override
  String get wedShort => 'Wed';

  @override
  String get thuShort => 'Thu';

  @override
  String get friShort => 'Fri';

  @override
  String get satShort => 'Sat';

  @override
  String get sunShort => 'Sun';

  @override
  String get agendaTitle => 'Agenda';

  @override
  String get agendaEmpty => 'No classes or tasks on this day.';

  @override
  String get seeAllTasks => 'See all';

  @override
  String get filesLabel => 'Files';

  @override
  String get filesSetupTitle => 'Store files in phone storage';

  @override
  String get filesSetupBody =>
      'Lekas keeps your modules, notes, papers and archives in a folder on your phone, not in the app. Pick a folder to store them in.';

  @override
  String get pickFilesFolder => 'Pick folder';

  @override
  String get filesImportFailed =>
      'The file could not be imported. Pick the folder again or try another file.';

  @override
  String get newFolderLabel => 'New folder';

  @override
  String get folderNameLabel => 'Folder name';

  @override
  String get folderAlreadyExists => 'A folder with that name already exists.';

  @override
  String get deleteFolder => 'Delete folder?';

  @override
  String get deleteFile => 'Delete file?';

  @override
  String get deleteFolderBody =>
      'Everything inside the folder will be deleted.';

  @override
  String get filesOpenFailed => 'No app on this phone can open this file.';

  @override
  String get renameFolder => 'Rename folder';

  @override
  String get renameFile => 'Rename file';

  @override
  String get importFileLabel => 'Import file';

  @override
  String get filesOpenInFileManager =>
      'Files live in your phone\'s storage; manage them freely with any file manager.';

  @override
  String get folderEmpty => 'This folder is empty.';

  @override
  String get folderLabel => 'Folder';

  @override
  String get fileImported => 'File imported';

  @override
  String get filesSurviveDeletion =>
      'Files stay in storage and survive course deletion';

  @override
  String get unableToCreateFolder => 'The folder could not be created';

  @override
  String get permissionLostFolder =>
      'Access to the picked folder is lost; pick it again';

  @override
  String get filesOpFailed => 'That did not work';

  @override
  String get colorLabel => 'Color';

  @override
  String get targetGradeFieldLabel => 'Target grade';

  @override
  String get splashTagline => 'Task done.';

  @override
  String get sponsorTitle => 'Support Lekas';

  @override
  String get sponsorCaption =>
      'Lekas is free forever. If it helps you, buying a coffee keeps the project going.';

  @override
  String get aboutTitle => 'About';

  @override
  String get aboutLekas => 'About Lekas';

  @override
  String get aboutBody =>
      'Lekas is a free and open source task tracker for students. It works offline, keeps your data on your phone, shows no ads, runs no telemetry, and has no paid features.';

  @override
  String get licenseTitle => 'License';

  @override
  String get sourceCodeTitle => 'Source code';

  @override
  String get viewOnGithub => 'View on GitHub';

  @override
  String get sectionAppearance => 'Appearance';

  @override
  String get sectionReminders => 'Reminders';

  @override
  String get sectionBackup => 'Backup';

  @override
  String get sectionSchool => 'School';

  @override
  String get themeModeSystem => 'Match system';

  @override
  String get dark => 'Dark';

  @override
  String get light => 'Light';

  @override
  String get subjectsTitle => 'Subjects';

  @override
  String get addSubject => 'New Subject';

  @override
  String get manageSubjectsLabel => 'Manage Subjects';

  @override
  String get subjectListTitle => 'Subjects This Semester';

  @override
  String get classYearLabel => 'Class year';

  @override
  String classYearValue(String value) {
    return 'Class: $value';
  }

  @override
  String get flashcardsTitle => 'Flashcards';

  @override
  String get generalDeckLabel => 'General deck';

  @override
  String deckDueSummary(int due, int total) {
    return '$due due of $total cards';
  }

  @override
  String get addFlashcard => 'New Card';

  @override
  String get editFlashcard => 'Edit Card';

  @override
  String get flashcardFront => 'Front';

  @override
  String get flashcardBack => 'Back';

  @override
  String get flashcardSave => 'Save Card';

  @override
  String get deleteCardTitle => 'Delete this card?';

  @override
  String get deleteCardBody =>
      'The card and its review progress are removed. This cannot be undone.';

  @override
  String get tapToFlip => 'Tap the card to see the answer';

  @override
  String get gradeForgot => 'Again';

  @override
  String get gradeHard => 'Hard';

  @override
  String get gradeEasy => 'Easy';

  @override
  String get reviewDoneTitle => 'Review done';

  @override
  String reviewDoneBody(int count) {
    return '$count cards reviewed.';
  }

  @override
  String reviewProgress(int current, int total) {
    return '$current of $total';
  }

  @override
  String get studyStatsTitle => 'Study Stats';

  @override
  String get focusToday => 'Focus today';

  @override
  String get focusThisWeek => 'Focus, 7 days';

  @override
  String get minutesUnit => 'min';

  @override
  String get tasksDoneThisWeek => 'Tasks done, 7 days';

  @override
  String get completionStreakLabel => 'Days in a row with a completed task';

  @override
  String get last14Days => 'Focus, last 14 days';

  @override
  String get noStudyData =>
      'No focus sessions yet. Start one from the Focus mode on the Today tab.';

  @override
  String get focusTimerTitle => 'Focus Session';

  @override
  String get startFocus => 'Start Focus';

  @override
  String get pauseFocus => 'Pause';

  @override
  String get resumeFocus => 'Resume';

  @override
  String get resetFocus => 'Reset';

  @override
  String get endFocusEarly => 'End Early';

  @override
  String get focusSessionSaved => 'Focus session saved.';

  @override
  String get focusNeedsTask => 'Pick a focus task first, then start the timer.';

  @override
  String get focusSessionTooShort =>
      'Sessions shorter than 30 seconds are not recorded.';

  @override
  String get drawerSectionStudy => 'Study';

  @override
  String get reviewDeckAction => 'Review Now';

  @override
  String get emptyDeckTitle => 'This deck is empty';

  @override
  String get emptyDeckBody => 'Add a card with the plus button below.';

  @override
  String get emptyDecksTitle => 'No flashcards yet';

  @override
  String get emptyDecksBody =>
      'Create cards for your subjects and review them with spaced repetition.';

  @override
  String get reviewDeck => 'Review deck';

  @override
  String deckCardCount(int count) {
    return '$count cards';
  }

  @override
  String get gradeBookTitle => 'Grade Book';

  @override
  String get raportTitle => 'Report Card';

  @override
  String get averageLabel => 'Average';

  @override
  String get kkmLabel => 'KKM';

  @override
  String get kkmPassed => 'Passed';

  @override
  String get kkmFailed => 'Below KKM';

  @override
  String get addScore => 'New Score';

  @override
  String get scoreLabel => 'Label (e.g. Daily 1, Midterm)';

  @override
  String get scoreValue => 'Score (0-100)';

  @override
  String get scoreNote => 'Note (optional)';

  @override
  String get takenAtLabel => 'Date';

  @override
  String get kkmEditTitle => 'Set KKM';

  @override
  String get kkmInvalid => 'KKM must be 0-100.';

  @override
  String get valueInvalid => 'Score must be 0-100.';

  @override
  String get deleteScoreTitle => 'Delete this score?';

  @override
  String get deleteScoreBody =>
      'The score is removed from the grade book. This cannot be undone.';

  @override
  String get noScoresYet => 'No scores yet. Add one with the plus button.';

  @override
  String get raportShare => 'Share report card';

  @override
  String get raportAverage => 'Semester average';

  @override
  String get raportSubjectEmpty => 'No subjects in the active semester yet.';

  @override
  String scoresCount(int count) {
    return '$count scores';
  }

  @override
  String get calendarIcsTitle => 'Calendar (.ics)';

  @override
  String get icsExportTitle => 'Export to .ics';

  @override
  String get icsExportBody =>
      'Share every class and deadline as a calendar file any calendar app can read.';

  @override
  String get icsImportTitle => 'Import from .ics';

  @override
  String get icsImportBody =>
      'Turn every event in a .ics file into an inbox task.';

  @override
  String icsImportConfirm(int count) {
    return '$count events will become inbox tasks. Continue?';
  }

  @override
  String icsImported(int count) {
    return '$count tasks imported.';
  }

  @override
  String get icsImportInvalid =>
      'That file is not a calendar (.ics) file, or it holds no events.';

  @override
  String get icsImportTooLarge => 'Only the first 500 events were imported.';

  @override
  String get icsImportSourceHint => 'Imported events land in the inbox.';

  @override
  String get icsExportFailed => 'The calendar file could not be built.';

  @override
  String dueCardsBanner(int count) {
    return '$count flashcards due. Review them now?';
  }

  @override
  String get kebiasaanTitle => 'Habits';

  @override
  String get habitAdd => 'New Habit';

  @override
  String get habitName => 'Habit name';

  @override
  String get habitDeleteTitle => 'Delete habit?';

  @override
  String get habitDeleteBody =>
      'The habit and its check-ins are removed. This cannot be undone.';

  @override
  String get noHabitsYet =>
      'No habits yet. Start one small promise to yourself.';

  @override
  String get habitStreakLabel => 'day streak';

  @override
  String habitThisWeek(int checked, int total) {
    return '$checked/$total this week';
  }

  @override
  String habitWeekSummary(int checked, int total) {
    return 'This week: $checked of $total check-ins';
  }

  @override
  String get heatmapTitle => '90 days of completing tasks';

  @override
  String get heatmapLess => 'Less';

  @override
  String get heatmapMore => 'More';

  @override
  String heatmapSummary(int count) {
    return 'Activity in the last 12 weeks: $count';
  }

  @override
  String get exportCsv => 'Share CSV';

  @override
  String get focusPerSubject => 'Focus per subject';

  @override
  String get thisWeekVsLastWeek => 'This week vs last week';

  @override
  String get habitHistoryTitle => 'Habit check-ins, last 90 days';

  @override
  String get csvTitle => 'Spreadsheet (.csv)';

  @override
  String get csvExportTitle => 'Export tasks to CSV';

  @override
  String get csvExportBody =>
      'Every task as a spreadsheet: title, deadline, priority, status, space, weight and tags.';

  @override
  String get csvImportTitle => 'Import tasks from CSV';

  @override
  String get csvImportBody =>
      'Import a CSV file with a title column; tags are split by semicolons.';

  @override
  String csvImportConfirm(int count, int skipped) {
    return '$count tasks will be created ($skipped rows skipped). Continue?';
  }

  @override
  String csvImported(int count) {
    return '$count tasks imported.';
  }

  @override
  String get csvImportInvalid =>
      'That file is not a CSV file, or it has no title column.';

  @override
  String get csvImportTooLarge => 'Only the first 1000 rows were imported.';

  @override
  String get csvExportFailed => 'The CSV file could not be built.';

  @override
  String get flashcardsExport => 'Share cards as CSV';

  @override
  String get flashcardsImport => 'Import cards from CSV';

  @override
  String flashcardsImportConfirm(int count) {
    return '$count cards will be added to this deck. Continue?';
  }

  @override
  String flashcardsImported(int count) {
    return '$count cards imported.';
  }

  @override
  String get flashcardsImportInvalid =>
      'That file is not a CSV with front and back columns.';

  @override
  String get flashcardsImportCap => 'Only the first 500 cards were imported.';

  @override
  String get saveFailed => 'The task could not be saved. Try again.';

  @override
  String get habitReminderTitle => 'Daily check-in reminder';

  @override
  String get habitReminderBody => 'Remember to check off your habits today.';

  @override
  String get habitReminderFailed =>
      'The daily reminder could not be scheduled.';

  @override
  String get weeklyGoalsTitle => 'Weekly goals';

  @override
  String get weeklyTaskGoalLabel => 'Tasks completed';

  @override
  String get weeklyFocusGoalLabel => 'Focus minutes';

  @override
  String get editWeeklyGoals => 'Edit weekly goals';

  @override
  String get weeklyGoalHint =>
      'Set a target you can keep. Zero turns the goal off.';

  @override
  String get globalSearchTitle => 'Search everything';

  @override
  String get globalSearchHint => 'Tasks, flashcards, habits, subjects';

  @override
  String get globalSearchNoResults => 'Nothing matches that search.';

  @override
  String get globalSearchSectionTasks => 'Tasks';

  @override
  String get globalSearchSectionCards => 'Flashcards';

  @override
  String get globalSearchSectionHabits => 'Habits';

  @override
  String get globalSearchSectionSpaces => 'Subjects';

  @override
  String get dailyReviewTitle => 'Daily review';

  @override
  String dailyReviewCompleted(int count) {
    return '$count tasks completed today';
  }

  @override
  String dailyReviewOverdue(int count) {
    return '$count still overdue';
  }

  @override
  String dailyReviewFocus(int count) {
    return '$count minutes of focus';
  }

  @override
  String dailyReviewHabits(int checked, int total) {
    return '$checked of $total habits checked';
  }

  @override
  String get dailyReviewShare => 'Share today\'s review';

  @override
  String get dailyReviewEmpty => 'Nothing logged today yet.';

  @override
  String get estimateLabel => 'Estimate vs focus';

  @override
  String estimateDetail(int planned, int actual) {
    return '$planned min planned, $actual min actual';
  }

  @override
  String estimateDiff(int percent) {
    return '$percent% over estimate';
  }

  @override
  String get studyStreakLabel => 'Study days in a row';

  @override
  String get breakTimerTitle => 'Short break';

  @override
  String get skipBreak => 'Skip break';

  @override
  String raportAttendance(Object attended, Object planned) {
    return '$attended/$planned attended';
  }

  @override
  String get habitRestDay => 'Rest day (long press)';

  @override
  String get flashcardReminderTitle => 'Time to review cards';

  @override
  String get flashcardReminderBody =>
      'Open Flashcards and clear what\'s due today.';

  @override
  String get flashcardReminderFailed =>
      'The card reminder could not be scheduled.';

  @override
  String get timerSettings => 'Timer settings';

  @override
  String get workMinutes => 'Focus minutes';

  @override
  String get breakMinutes => 'Break minutes';

  @override
  String get sessionLogTitle => 'Focus sessions';

  @override
  String get sessionLogEmpty => 'No focus sessions recorded yet.';

  @override
  String sessionLogTotal(int minutes) {
    return '$minutes minutes total';
  }

  @override
  String get cardTypeLabel => 'Card type';

  @override
  String get typeQuestionAnswer => 'Question and answer';

  @override
  String get typeCloze => 'Fill in the blank';

  @override
  String get typeChoice => 'Multiple choice';

  @override
  String get optionsLabel => 'Options, separated by semicolons';

  @override
  String get clozeHint => 'Write ____ in the front for the blank.';

  @override
  String get choicePickPrompt => 'Pick the right answer';

  @override
  String get finalGradeValue => 'Final grade (0-100)';

  @override
  String get transcriptTitle => 'Transcript';

  @override
  String get repeatWeekdays => 'On specific days';

  @override
  String get repeatWeekdaysSubtitle => 'Pick the weekdays a task repeats on';

  @override
  String get examPlanAction => 'Make a study plan';

  @override
  String examPlanCreated(int count) {
    return '$count study tasks created';
  }

  @override
  String examPlanTask(String title) {
    return 'Review for $title';
  }

  @override
  String batchEditTitle(int count) {
    return 'Edit $count tasks';
  }

  @override
  String get batchEditHint =>
      'Pick only what should change. Other fields stay as they are.';

  @override
  String get batchMoveToCategory => 'Move to category';

  @override
  String get batchSetPriority => 'Set priority';

  @override
  String get batchSetStatus => 'Set status';

  @override
  String get batchAddTags => 'Add tags';

  @override
  String get batchKeepValue => 'Keep current';

  @override
  String get batchEditMenu => 'Edit many tasks';

  @override
  String get batchPickTasks => 'Pick tasks first';

  @override
  String get batchNoTasks => 'No tasks to edit yet.';

  @override
  String get typeOrder => 'Ordering';

  @override
  String get typePair => 'Matching pairs';

  @override
  String get orderHint => 'Write one step per line in the front field.';

  @override
  String get pairHint => 'Write prompt|answer per line in the front field.';

  @override
  String get examSimulationTitle => 'Exam simulation';

  @override
  String examSimulationScore(int correct, int total) {
    return 'Score: $correct of $total';
  }

  @override
  String get retryLabel => 'Try again';

  @override
  String get onboardHabitTitle => 'One small habit';

  @override
  String get onboardHabitSubtitle =>
      'Optional. Build a streak from something you do every day.';

  @override
  String get onboardHabitName => 'Habit name (optional)';

  @override
  String get weekPlannerTitle => 'Weekly plan';

  @override
  String get weekPlannerPrevious => 'Previous week';

  @override
  String get weekPlannerNext => 'Next week';

  @override
  String get energyLabel => 'Energy';

  @override
  String get energyLight => 'Light';

  @override
  String get energyMedium => 'Medium';

  @override
  String get energyHeavy => 'Heavy';

  @override
  String get energySuggestion => 'Good fit right now';

  @override
  String get scheduleConflictTitle => 'Class schedule conflict';

  @override
  String scheduleConflictBody(int count) {
    return '$count overlapping class period(s) with another course';
  }

  @override
  String examCoverage(int percent) {
    return 'Study coverage $percent%';
  }

  @override
  String taskRescheduled(String date) {
    return 'Moved to $date';
  }

  @override
  String get cardTagsLabel => 'Tags';

  @override
  String get cardTagsHint => 'uts, bab 1';

  @override
  String get addCardImage => 'Add image';

  @override
  String get cardImageNone => 'No image';

  @override
  String get cardImageReady => 'Image attached';

  @override
  String get removeCardImage => 'Remove image';

  @override
  String get filterAll => 'All';

  @override
  String get filterDue => 'Due';

  @override
  String get filterForgotten => 'Often forgotten';

  @override
  String get filterNotMastered => 'Not mastered';

  @override
  String get filterReady => 'Ready to test';

  @override
  String get filterAllTags => 'Any tag';

  @override
  String get filterByTag => 'Filter by tag';

  @override
  String get simulationHistoryTitle => 'Simulation history';

  @override
  String get simulationHistoryEmpty => 'No finished simulations yet';

  @override
  String simulationEntry(int correct, int total) {
    return '$correct of $total correct';
  }

  @override
  String get masteryReportTitle => 'Card mastery';

  @override
  String get masteryMastered => 'Mastered';

  @override
  String get masteryLearning => 'Learning';

  @override
  String get masteryReview => 'Needs review';

  @override
  String get masteryNextReview =>
      'Next session: focus on cards that need review';

  @override
  String get masteryNextLearning =>
      'Next session: strengthen cards still learning';

  @override
  String get masteryNextMaintain =>
      'Next session: maintain your mastered cards';

  @override
  String get gpaTargetTitle => 'GPA target';

  @override
  String get gpaTargetLabel => 'Target GPA (0.0 - 4.0)';

  @override
  String get gpaProjectionTitle => 'GPA projection';

  @override
  String gpaProjectionValue(String current, String target) {
    return '$current of $target';
  }

  @override
  String get gpaTargetReached => 'Target reached';

  @override
  String get gpaTargetPending => 'Keep working towards the target';

  @override
  String get promoteSemesterAction => 'Promote to next year';

  @override
  String get promoteNextYear => 'Next year';

  @override
  String promoteSemesterBody(String name) {
    return 'Copies the courses of $name into a new semester. Old grades and tasks stay where they are.';
  }

  @override
  String promoteSemesterCreated(int count) {
    return '$count courses copied';
  }

  @override
  String get confirmLabel => 'Confirm';

  @override
  String batchEditApplied(int count) {
    return 'Updated $count tasks';
  }

  @override
  String get studyPackageExport => 'Export study package';

  @override
  String get studyPackageHint =>
      'Share tasks, cards, grades and review history as one file';

  @override
  String get healthTitle => 'System health';

  @override
  String get healthRefresh => 'Refresh';

  @override
  String get healthSchema => 'Database schema';

  @override
  String get healthIndexes => 'Secondary indexes';

  @override
  String get healthBackup => 'Last backup';

  @override
  String get healthNever => 'Never';

  @override
  String healthDaysAgo(int count) {
    return '$count days ago';
  }

  @override
  String get healthNotifications => 'Notifications';

  @override
  String get healthExactAlarm => 'Exact alarms';

  @override
  String get healthPendingRoute => 'Pending notification route';

  @override
  String get healthNone => 'None';

  @override
  String get healthYes => 'On';

  @override
  String get healthNo => 'Off';

  @override
  String get healthOfflineNote =>
      'Everything runs on this device. No data leaves the phone.';

  @override
  String get cardDeletedUndo => 'Card removed';

  @override
  String get habitDeletedUndo => 'Habit removed';

  @override
  String get slotDeletedUndo => 'Class period removed';

  @override
  String get reviewLeaveTitle => 'Leave this review?';

  @override
  String get reviewLeaveBody =>
      'Your graded progress in this session will be lost.';

  @override
  String get leaveLabel => 'Leave';

  @override
  String get undoFailed => 'Could not undo the change';

  @override
  String get focusOngoingTitle => 'Focus running';

  @override
  String focusOngoingBody(String time) {
    return '$time left';
  }

  @override
  String get biometricUnlock => 'Unlock with this device';

  @override
  String get whatsNewTitle => 'What\'s new';

  @override
  String get whatsNewHeadline => 'Lekas got better';

  @override
  String get whatsNewContinue => 'Continue';

  @override
  String get whatsNewResponsive =>
      'A side rail on tablets and foldables, the bottom bar on phones.';

  @override
  String get whatsNewRestore =>
      'The app reopens on the tab you left after Android closes it.';

  @override
  String get whatsNewOngoingTimer =>
      'The focus timer keeps its remaining time in a notification while it runs.';

  @override
  String get whatsNewDeviceUnlock =>
      'Unlock with your fingerprint, face or screen lock from the lock screen.';

  @override
  String get whatsNewShortcuts =>
      'Launcher shortcuts and a Quick Settings tile open quick add, Today and cards.';

  @override
  String get taskStartDate => 'Start date';

  @override
  String get clearStartDate => 'Clear start date';

  @override
  String get skipOccurrence => 'Skip this occurrence';

  @override
  String get skipOccurrenceHint => 'Move a repeating task to its next date';

  @override
  String get retentionTitle => 'Card retention (30 days)';

  @override
  String retentionBody(int count) {
    return '$count reviews';
  }

  @override
  String get addExamTopic => 'Add a topic';

  @override
  String get examTopicHint => 'Chapter or material to study';

  @override
  String get amoledMode => 'AMOLED black';

  @override
  String get amoledOn => 'On, pure black';

  @override
  String get amoledOff => 'Off';

  @override
  String get dailyCapacityTitle => 'Daily capacity';

  @override
  String get dailyCapacityMinutes => 'Minutes available per day';

  @override
  String dailyCapacityRemaining(int minutes) {
    return '$minutes minutes left today';
  }

  @override
  String dailyCapacityOver(int minutes) {
    return '$minutes minutes over budget';
  }

  @override
  String get typeTyped => 'Typed answer';

  @override
  String get typedAnswerHint => 'Type your answer';

  @override
  String get checkAnswer => 'Check';

  @override
  String get typedCorrect => 'Correct';

  @override
  String get typedWrong => 'Not quite';

  @override
  String get answerLabel => 'Answer';

  @override
  String cumulativeGpa(String value) {
    return 'Cumulative GPA $value';
  }

  @override
  String get projectionTitle => 'Needed grade';

  @override
  String get projectionTargetLabel => 'Target average';

  @override
  String get projectionNoWeights =>
      'Set component weights first, in the subject page.';

  @override
  String projectionNoRemaining(String current) {
    return 'Every weighted component is graded. Current average $current.';
  }

  @override
  String projectionImpossible(String needed) {
    return 'A target this high is out of reach: even 100 on the rest gives $needed short.';
  }

  @override
  String get projectionSecured =>
      'Target secured: even zeros on the rest keep it.';

  @override
  String projectionNeeded(String needed, String weight) {
    return 'You need $needed on the remaining $weight% of the weight.';
  }

  @override
  String get mergeDuplicatesTitle => 'Merge duplicates';

  @override
  String get mergeDuplicatesAction => 'Merge';

  @override
  String mergeDuplicatesBody(int count) {
    return 'Move the notes, subtasks, tags and files of $count duplicate(s) into this task, then send them to the trash?';
  }

  @override
  String mergedDuplicatesToast(int count) {
    return '$count duplicate(s) merged';
  }

  @override
  String get commandPaletteTitle => 'Command palette';

  @override
  String get commandPaletteHint => 'Search actions and screens';

  @override
  String get archiveSemesterAction => 'Archive semester';

  @override
  String get restoreSemesterAction => 'Restore semester';

  @override
  String get archivedSemestersLabel => 'Archived';

  @override
  String semesterArchivedToast(String name) {
    return '$name archived';
  }

  @override
  String get journalTitle => 'Journal';

  @override
  String get journalNote => 'Today notes';

  @override
  String get journalNoteHint => 'What happened, what you learned, how you feel';

  @override
  String get journalSaved => 'Journal saved';

  @override
  String get journalHistory => 'Recent days';

  @override
  String get journalEmpty => 'No entries yet. One line is enough.';

  @override
  String get moodLow => 'Rough day';

  @override
  String get moodBad => 'Low';

  @override
  String get moodOkay => 'Okay';

  @override
  String get moodGood => 'Good';

  @override
  String get moodGreat => 'Great';

  @override
  String get habitDaysLabel => 'Days';

  @override
  String get habitEveryDay => 'Every day';

  @override
  String habitWeeklyTarget(int count) {
    return '$count per week';
  }

  @override
  String get habitWeeklyTargetLabel => 'Weekly target (1 to 7)';

  @override
  String get markdownExport => 'Export as Markdown';

  @override
  String get markdownExportHint =>
      'Share tasks and cards as a readable document';

  @override
  String get healthIntegrity => 'Data integrity';

  @override
  String get healthNotChecked => 'Not checked';

  @override
  String get healthCheck => 'Check';

  @override
  String get healthIntegrityOk => 'Sound: no orphan rows';

  @override
  String healthIntegrityIssues(int count) {
    return '$count orphan rows found';
  }

  @override
  String get healthCrashLog => 'Crash log';

  @override
  String get highContrastMode => 'High contrast';

  @override
  String get highContrastOn => 'On, stronger ink';

  @override
  String get highContrastOff => 'Off';

  @override
  String get clozeFromSentence => 'Build from a sentence';

  @override
  String get clozeSentenceLabel => 'Sentence';

  @override
  String get clozeHiddenWordLabel => 'Word to hide';

  @override
  String get promotePickCourses => 'Courses to copy';

  @override
  String get windDownTitle => 'Wind-down reminder';

  @override
  String get windDownBody =>
      'One gentle nudge in the evening to stop and sleep';

  @override
  String get windDownTimeLabel => 'Reminder time';

  @override
  String get windDownReminderTitle => 'Time to wind down';

  @override
  String get windDownReminderBody =>
      'Close the laptop, stretch, and get some sleep.';

  @override
  String get encryptedBackup => 'Encrypted backup';

  @override
  String get encryptedBackupHint =>
      'Save a password protected copy, safe in a cloud folder';

  @override
  String get encryptedImport => 'Restore an encrypted backup';

  @override
  String get encryptedImportHint => 'Open a .lekas file with its password';

  @override
  String get encryptedPasswordTitle => 'Backup password';

  @override
  String get encryptedPasswordLabel => 'Password';

  @override
  String get encryptedPasswordConfirm => 'Repeat the password';

  @override
  String get passwordMismatch => 'The passwords do not match';

  @override
  String get wrongPassword => 'Wrong password, or the file is damaged';

  @override
  String get whatsNewSearch =>
      'Search finds words in notes, fast even with thousands of tasks.';

  @override
  String get whatsNewJournal =>
      'A daily journal with a mood, a note and an optional wind-down reminder.';

  @override
  String get whatsNewArchive =>
      'Archive a semester without deleting it, and bring it back later.';

  @override
  String get whatsNewHabitSchedule =>
      'Habits can run on chosen weekdays with a weekly target.';

  @override
  String get whatsNewSecureBackup =>
      'Password protected backups and a daily automatic copy.';

  @override
  String get whatsNewPolish =>
      'Time blocking on the day grid, spread exam plans and a simulation trend.';

  @override
  String get scoreCsvInvalid => 'That file has no label and value columns.';

  @override
  String scoresImported(int count) {
    return '$count scores imported';
  }

  @override
  String cardStats(int days, int lapses) {
    return 'interval ${days}d, $lapses lapses';
  }

  @override
  String get moreActions => 'More actions';

  @override
  String get deckExport => 'Export deck';

  @override
  String get deckImport => 'Import deck';

  @override
  String deckImported(int count) {
    return '$count cards added';
  }

  @override
  String get deckImportInvalid => 'That file is not a Lekas deck';

  @override
  String get searchSettingsHint => 'Search settings';

  @override
  String get coachToday =>
      'Swipe right to finish a task, left to postpone it. Long press to pick several.';

  @override
  String get gotIt => 'Got it';

  @override
  String get csvPickTitleColumn => 'Which column holds the task title?';

  @override
  String get markdownImportTitle => 'Import tasks from Markdown';

  @override
  String get markdownImportBody =>
      'Read a checklist (- [ ] task) as inbox tasks, done ones included';

  @override
  String markdownImportConfirm(int count) {
    return '$count tasks will be added to the inbox';
  }

  @override
  String get breakOngoingTitle => 'Break running';

  @override
  String get replaceAllWarning =>
      'This replaces all current data with the backup. Export first if you are unsure.';
}
