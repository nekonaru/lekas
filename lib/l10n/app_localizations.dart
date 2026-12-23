import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  /// No description provided for @todayTitle.
  ///
  /// In id, this message translates to:
  /// **'Hari Ini'**
  String get todayTitle;

  /// No description provided for @greetingMorning.
  ///
  /// In id, this message translates to:
  /// **'Selamat pagi'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In id, this message translates to:
  /// **'Selamat siang'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In id, this message translates to:
  /// **'Selamat sore'**
  String get greetingEvening;

  /// No description provided for @greetingNight.
  ///
  /// In id, this message translates to:
  /// **'Selamat malam'**
  String get greetingNight;

  /// No description provided for @todayDoneOf.
  ///
  /// In id, this message translates to:
  /// **'{done} dari {total} selesai'**
  String todayDoneOf(int done, int total);

  /// No description provided for @tasksCount.
  ///
  /// In id, this message translates to:
  /// **'{count} tugas'**
  String tasksCount(int count);

  /// No description provided for @inboxTitle.
  ///
  /// In id, this message translates to:
  /// **'Inbox'**
  String get inboxTitle;

  /// No description provided for @spacesTitle.
  ///
  /// In id, this message translates to:
  /// **'Kategori'**
  String get spacesTitle;

  /// No description provided for @calendarTitle.
  ///
  /// In id, this message translates to:
  /// **'Kalender'**
  String get calendarTitle;

  /// No description provided for @settingsTitle.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan'**
  String get settingsTitle;

  /// No description provided for @quickAddHint.
  ///
  /// In id, this message translates to:
  /// **'Tambah tugas cepat...'**
  String get quickAddHint;

  /// No description provided for @pasteAction.
  ///
  /// In id, this message translates to:
  /// **'Tempel'**
  String get pasteAction;

  /// No description provided for @clipboardEmpty.
  ///
  /// In id, this message translates to:
  /// **'Papan klip kosong. Salin teks dulu.'**
  String get clipboardEmpty;

  /// No description provided for @repeatLastTask.
  ///
  /// In id, this message translates to:
  /// **'Ulangi tugas terakhir'**
  String get repeatLastTask;

  /// No description provided for @historySuggestion.
  ///
  /// In id, this message translates to:
  /// **'Mirip: {title}'**
  String historySuggestion(String title);

  /// No description provided for @emptyToday.
  ///
  /// In id, this message translates to:
  /// **'Belum ada tugas hari ini. Nikmati waktumu, atau rencanakan besok?'**
  String get emptyToday;

  /// No description provided for @undo.
  ///
  /// In id, this message translates to:
  /// **'Urungkan'**
  String get undo;

  /// No description provided for @done.
  ///
  /// In id, this message translates to:
  /// **'Selesai'**
  String get done;

  /// No description provided for @snooze1h.
  ///
  /// In id, this message translates to:
  /// **'Tunda 1 jam'**
  String get snooze1h;

  /// No description provided for @morningSummary.
  ///
  /// In id, this message translates to:
  /// **'Hari ini: {classes} kelas, {tasks} tugas.'**
  String morningSummary(int classes, int tasks);

  /// No description provided for @addSpace.
  ///
  /// In id, this message translates to:
  /// **'Tambah Kategori'**
  String get addSpace;

  /// No description provided for @cancel.
  ///
  /// In id, this message translates to:
  /// **'Batal'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In id, this message translates to:
  /// **'Simpan'**
  String get save;

  /// No description provided for @spaceName.
  ///
  /// In id, this message translates to:
  /// **'Nama kategori'**
  String get spaceName;

  /// No description provided for @spaceCode.
  ///
  /// In id, this message translates to:
  /// **'Kode (opsional)'**
  String get spaceCode;

  /// No description provided for @taskTitle.
  ///
  /// In id, this message translates to:
  /// **'Judul Tugas'**
  String get taskTitle;

  /// No description provided for @taskNotes.
  ///
  /// In id, this message translates to:
  /// **'Catatan'**
  String get taskNotes;

  /// No description provided for @taskContainer.
  ///
  /// In id, this message translates to:
  /// **'Kategori'**
  String get taskContainer;

  /// No description provided for @taskDeadline.
  ///
  /// In id, this message translates to:
  /// **'Deadline'**
  String get taskDeadline;

  /// No description provided for @taskPriority.
  ///
  /// In id, this message translates to:
  /// **'Prioritas'**
  String get taskPriority;

  /// No description provided for @priorityLow.
  ///
  /// In id, this message translates to:
  /// **'Rendah'**
  String get priorityLow;

  /// No description provided for @priorityMedium.
  ///
  /// In id, this message translates to:
  /// **'Sedang'**
  String get priorityMedium;

  /// No description provided for @priorityHigh.
  ///
  /// In id, this message translates to:
  /// **'Tinggi'**
  String get priorityHigh;

  /// No description provided for @pickDate.
  ///
  /// In id, this message translates to:
  /// **'Pilih tanggal'**
  String get pickDate;

  /// No description provided for @addTask.
  ///
  /// In id, this message translates to:
  /// **'Tambah Tugas'**
  String get addTask;

  /// No description provided for @editTask.
  ///
  /// In id, this message translates to:
  /// **'Edit Tugas'**
  String get editTask;

  /// No description provided for @taskDetail.
  ///
  /// In id, this message translates to:
  /// **'Detail Tugas'**
  String get taskDetail;

  /// No description provided for @language.
  ///
  /// In id, this message translates to:
  /// **'Bahasa'**
  String get language;

  /// No description provided for @darkMode.
  ///
  /// In id, this message translates to:
  /// **'Mode Gelap'**
  String get darkMode;

  /// No description provided for @exportBackup.
  ///
  /// In id, this message translates to:
  /// **'Ekspor Cadangan JSON'**
  String get exportBackup;

  /// No description provided for @importBackup.
  ///
  /// In id, this message translates to:
  /// **'Impor Cadangan JSON'**
  String get importBackup;

  /// No description provided for @checkReminder.
  ///
  /// In id, this message translates to:
  /// **'Cek Pengingat'**
  String get checkReminder;

  /// No description provided for @welcome.
  ///
  /// In id, this message translates to:
  /// **'Selamat Datang'**
  String get welcome;

  /// No description provided for @addFirstSpace.
  ///
  /// In id, this message translates to:
  /// **'Tambah Kategori Pertama'**
  String get addFirstSpace;

  /// No description provided for @start.
  ///
  /// In id, this message translates to:
  /// **'Mulai'**
  String get start;

  /// No description provided for @back.
  ///
  /// In id, this message translates to:
  /// **'Kembali'**
  String get back;

  /// No description provided for @saveContinue.
  ///
  /// In id, this message translates to:
  /// **'Simpan & Lanjut'**
  String get saveContinue;

  /// No description provided for @finish.
  ///
  /// In id, this message translates to:
  /// **'Selesai'**
  String get finish;

  /// No description provided for @chooseLanguage.
  ///
  /// In id, this message translates to:
  /// **'Pilih Bahasa'**
  String get chooseLanguage;

  /// No description provided for @indonesian.
  ///
  /// In id, this message translates to:
  /// **'Bahasa Indonesia'**
  String get indonesian;

  /// No description provided for @english.
  ///
  /// In id, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @chooseLevel.
  ///
  /// In id, this message translates to:
  /// **'Pilih Jenjang'**
  String get chooseLevel;

  /// No description provided for @college.
  ///
  /// In id, this message translates to:
  /// **'Kuliah'**
  String get college;

  /// No description provided for @school.
  ///
  /// In id, this message translates to:
  /// **'SMA'**
  String get school;

  /// No description provided for @spaceNameLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama Kategori'**
  String get spaceNameLabel;

  /// No description provided for @inboxCount.
  ///
  /// In id, this message translates to:
  /// **'{count} catatan belum dirapikan.'**
  String inboxCount(int count);

  /// No description provided for @reminderIn7Days.
  ///
  /// In id, this message translates to:
  /// **'Deadline 7 hari lagi'**
  String get reminderIn7Days;

  /// No description provided for @reminderIn3Days.
  ///
  /// In id, this message translates to:
  /// **'Deadline 3 hari lagi'**
  String get reminderIn3Days;

  /// No description provided for @reminderIn1Day.
  ///
  /// In id, this message translates to:
  /// **'Deadline besok'**
  String get reminderIn1Day;

  /// No description provided for @reminderIn3Hours.
  ///
  /// In id, this message translates to:
  /// **'Deadline 3 jam lagi'**
  String get reminderIn3Hours;

  /// No description provided for @reminderIn30Minutes.
  ///
  /// In id, this message translates to:
  /// **'Deadline 30 menit lagi'**
  String get reminderIn30Minutes;

  /// No description provided for @reminderSnoozed.
  ///
  /// In id, this message translates to:
  /// **'Pengingat ditunda 1 jam'**
  String get reminderSnoozed;

  /// No description provided for @testNotificationTitle.
  ///
  /// In id, this message translates to:
  /// **'Tes pengingat'**
  String get testNotificationTitle;

  /// No description provided for @testNotificationBody.
  ///
  /// In id, this message translates to:
  /// **'Bila kamu membaca ini, pengingat berfungsi.'**
  String get testNotificationBody;

  /// No description provided for @testNotification.
  ///
  /// In id, this message translates to:
  /// **'Tes notifikasi 1 menit'**
  String get testNotification;

  /// No description provided for @notifPermission.
  ///
  /// In id, this message translates to:
  /// **'Izin notifikasi'**
  String get notifPermission;

  /// No description provided for @exactAlarmPermission.
  ///
  /// In id, this message translates to:
  /// **'Izin alarm presisi'**
  String get exactAlarmPermission;

  /// No description provided for @batteryOptimization.
  ///
  /// In id, this message translates to:
  /// **'Penghemat baterai'**
  String get batteryOptimization;

  /// No description provided for @statusGranted.
  ///
  /// In id, this message translates to:
  /// **'Diizinkan'**
  String get statusGranted;

  /// No description provided for @statusDenied.
  ///
  /// In id, this message translates to:
  /// **'Ditolak'**
  String get statusDenied;

  /// No description provided for @statusUnknown.
  ///
  /// In id, this message translates to:
  /// **'Tidak diketahui'**
  String get statusUnknown;

  /// No description provided for @openSystemSettings.
  ///
  /// In id, this message translates to:
  /// **'Buka pengaturan sistem'**
  String get openSystemSettings;

  /// No description provided for @testHistory.
  ///
  /// In id, this message translates to:
  /// **'Riwayat tes'**
  String get testHistory;

  /// No description provided for @batteryGuide.
  ///
  /// In id, this message translates to:
  /// **'Beberapa merek seperti Xiaomi, Oppo, Realme, dan Samsung menahan notifikasi aplikasi di latar belakang. Matikan penghemat baterai untuk Lekas supaya pengingat selalu sampai.'**
  String get batteryGuide;

  /// No description provided for @reminderCheckHint.
  ///
  /// In id, this message translates to:
  /// **'Jalankan tes di bawah, lalu lihat apakah notifikasi masuk dalam satu menit.'**
  String get reminderCheckHint;

  /// No description provided for @permissionExplain.
  ///
  /// In id, this message translates to:
  /// **'Lekas butuh izin notifikasi supaya pengingat deadline sampai ke HP-mu.'**
  String get permissionExplain;

  /// No description provided for @allow.
  ///
  /// In id, this message translates to:
  /// **'Izinkan'**
  String get allow;

  /// No description provided for @notNow.
  ///
  /// In id, this message translates to:
  /// **'Nanti'**
  String get notNow;

  /// No description provided for @backupTitle.
  ///
  /// In id, this message translates to:
  /// **'Cadangan Data'**
  String get backupTitle;

  /// No description provided for @exportedTo.
  ///
  /// In id, this message translates to:
  /// **'Diekspor ke: {path}'**
  String exportedTo(String path);

  /// No description provided for @importedTasks.
  ///
  /// In id, this message translates to:
  /// **'Diimpor: {count} tugas'**
  String importedTasks(int count);

  /// No description provided for @exportFailed.
  ///
  /// In id, this message translates to:
  /// **'Ekspor gagal. Coba lagi.'**
  String get exportFailed;

  /// No description provided for @importFailed.
  ///
  /// In id, this message translates to:
  /// **'Impor gagal. Data yang ada tidak diubah.'**
  String get importFailed;

  /// No description provided for @recordNotFound.
  ///
  /// In id, this message translates to:
  /// **'Data tidak ditemukan.'**
  String get recordNotFound;

  /// No description provided for @attachmentTooBig.
  ///
  /// In id, this message translates to:
  /// **'File terlalu besar. Maksimal {limit} MB.'**
  String attachmentTooBig(int limit);

  /// No description provided for @autoBackupFolder.
  ///
  /// In id, this message translates to:
  /// **'Pilih Folder Cadangan Otomatis'**
  String get autoBackupFolder;

  /// No description provided for @autoBackupFolderHint.
  ///
  /// In id, this message translates to:
  /// **'Untuk cadangan mingguan otomatis'**
  String get autoBackupFolderHint;

  /// No description provided for @folderPicked.
  ///
  /// In id, this message translates to:
  /// **'Folder: {path}'**
  String folderPicked(String path);

  /// No description provided for @shareAsTextTitle.
  ///
  /// In id, this message translates to:
  /// **'Bagikan sebagai Teks'**
  String get shareAsTextTitle;

  /// No description provided for @taskDependenciesTitle.
  ///
  /// In id, this message translates to:
  /// **'Dependensi Tugas'**
  String get taskDependenciesTitle;

  /// No description provided for @taskDependenciesBody.
  ///
  /// In id, this message translates to:
  /// **'Tugas yang menunggu tugas lain selesai.'**
  String get taskDependenciesBody;

  /// No description provided for @noDependenciesYet.
  ///
  /// In id, this message translates to:
  /// **'Belum ada prasyarat.'**
  String get noDependenciesYet;

  /// No description provided for @addPrerequisiteLabel.
  ///
  /// In id, this message translates to:
  /// **'Tambah prasyarat'**
  String get addPrerequisiteLabel;

  /// No description provided for @searchTaskLabel.
  ///
  /// In id, this message translates to:
  /// **'Cari tugas'**
  String get searchTaskLabel;

  /// No description provided for @noOtherTasks.
  ///
  /// In id, this message translates to:
  /// **'Belum ada tugas lain.'**
  String get noOtherTasks;

  /// No description provided for @dependencyCycleError.
  ///
  /// In id, this message translates to:
  /// **'Itu akan membuat lingkaran. Pilih tugas lain.'**
  String get dependencyCycleError;

  /// No description provided for @taskUnblockedTitle.
  ///
  /// In id, this message translates to:
  /// **'Sekarang bisa mulai'**
  String get taskUnblockedTitle;

  /// No description provided for @importScheduleOcrTitle.
  ///
  /// In id, this message translates to:
  /// **'Impor Jadwal dari Tangkapan Layar'**
  String get importScheduleOcrTitle;

  /// No description provided for @weeklyLoadMapTitle.
  ///
  /// In id, this message translates to:
  /// **'Peta Beban Mingguan'**
  String get weeklyLoadMapTitle;

  /// No description provided for @projectMilestoneTitle.
  ///
  /// In id, this message translates to:
  /// **'Proyek dan Milestone'**
  String get projectMilestoneTitle;

  /// No description provided for @freeTimeSuggestionTitle.
  ///
  /// In id, this message translates to:
  /// **'Saran Waktu Kosong'**
  String get freeTimeSuggestionTitle;

  /// No description provided for @gradeSimulatorTitle.
  ///
  /// In id, this message translates to:
  /// **'Simulator Nilai'**
  String get gradeSimulatorTitle;

  /// No description provided for @examStudyPlanTitle.
  ///
  /// In id, this message translates to:
  /// **'Rencana Belajar Ujian'**
  String get examStudyPlanTitle;

  /// No description provided for @taskListTitle.
  ///
  /// In id, this message translates to:
  /// **'Daftar Tugas'**
  String get taskListTitle;

  /// No description provided for @taskListBody.
  ///
  /// In id, this message translates to:
  /// **'Daftar tugas.'**
  String get taskListBody;

  /// No description provided for @encryptedBackupTitle.
  ///
  /// In id, this message translates to:
  /// **'Cadangan Terenkripsi'**
  String get encryptedBackupTitle;

  /// No description provided for @enableBackupEncryption.
  ///
  /// In id, this message translates to:
  /// **'Aktifkan Enkripsi Cadangan'**
  String get enableBackupEncryption;

  /// No description provided for @backupEncryptionMethod.
  ///
  /// In id, this message translates to:
  /// **'AES-GCM dengan kata sandi'**
  String get backupEncryptionMethod;

  /// No description provided for @passwordWarning.
  ///
  /// In id, this message translates to:
  /// **'Peringatan'**
  String get passwordWarning;

  /// No description provided for @passwordLostWarning.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi yang hilang berarti cadangan tidak bisa dibuka.'**
  String get passwordLostWarning;

  /// No description provided for @voiceQuickAddTitle.
  ///
  /// In id, this message translates to:
  /// **'Quick Add Suara'**
  String get voiceQuickAddTitle;

  /// No description provided for @voiceQuickAddHint.
  ///
  /// In id, this message translates to:
  /// **'Tekan mikrofon untuk berbicara tugas'**
  String get voiceQuickAddHint;

  /// No description provided for @startRecording.
  ///
  /// In id, this message translates to:
  /// **'Mulai Rekaman'**
  String get startRecording;

  /// No description provided for @defaultChecklistTitle.
  ///
  /// In id, this message translates to:
  /// **'Daftar Bawaan per Matkul'**
  String get defaultChecklistTitle;

  /// No description provided for @checklistLaptop.
  ///
  /// In id, this message translates to:
  /// **'Laptop'**
  String get checklistLaptop;

  /// No description provided for @checklistLanCable.
  ///
  /// In id, this message translates to:
  /// **'Kabel LAN'**
  String get checklistLanCable;

  /// No description provided for @checklistPrintReport.
  ///
  /// In id, this message translates to:
  /// **'Laprak Cetak'**
  String get checklistPrintReport;

  /// No description provided for @demoModeTitle.
  ///
  /// In id, this message translates to:
  /// **'Mode Demo'**
  String get demoModeTitle;

  /// No description provided for @trySampleData.
  ///
  /// In id, this message translates to:
  /// **'Coba dengan Data Contoh'**
  String get trySampleData;

  /// No description provided for @trySampleDataSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Membuat satu mata kuliah contoh dengan 3 tugas'**
  String get trySampleDataSubtitle;

  /// No description provided for @schoolSampleDataSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Membuat satu mata pelajaran contoh dengan 3 tugas'**
  String get schoolSampleDataSubtitle;

  /// No description provided for @schoolSampleSubjectName.
  ///
  /// In id, this message translates to:
  /// **'Matematika (Contoh)'**
  String get schoolSampleSubjectName;

  /// No description provided for @schoolDemoTask1.
  ///
  /// In id, this message translates to:
  /// **'Latihan soal bab 3'**
  String get schoolDemoTask1;

  /// No description provided for @schoolDemoTask2.
  ///
  /// In id, this message translates to:
  /// **'Esai tentang siklus air'**
  String get schoolDemoTask2;

  /// No description provided for @schoolDemoTask3.
  ///
  /// In id, this message translates to:
  /// **'Slide presentasi sains'**
  String get schoolDemoTask3;

  /// No description provided for @schoolDemoScore1Label.
  ///
  /// In id, this message translates to:
  /// **'Harian 1'**
  String get schoolDemoScore1Label;

  /// No description provided for @schoolDemoScore2Label.
  ///
  /// In id, this message translates to:
  /// **'Harian 2'**
  String get schoolDemoScore2Label;

  /// No description provided for @schoolDemoScore3Label.
  ///
  /// In id, this message translates to:
  /// **'UTS'**
  String get schoolDemoScore3Label;

  /// No description provided for @deleteSampleData.
  ///
  /// In id, this message translates to:
  /// **'Hapus Data Contoh'**
  String get deleteSampleData;

  /// No description provided for @deleteSampleDataSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus semua data contoh'**
  String get deleteSampleDataSubtitle;

  /// No description provided for @appLockTitle.
  ///
  /// In id, this message translates to:
  /// **'Kunci Aplikasi'**
  String get appLockTitle;

  /// No description provided for @appLockOn.
  ///
  /// In id, this message translates to:
  /// **'Aktif'**
  String get appLockOn;

  /// No description provided for @appLockOff.
  ///
  /// In id, this message translates to:
  /// **'Nonaktif'**
  String get appLockOff;

  /// No description provided for @changePinLabel.
  ///
  /// In id, this message translates to:
  /// **'Ubah PIN'**
  String get changePinLabel;

  /// No description provided for @pinLabel.
  ///
  /// In id, this message translates to:
  /// **'PIN'**
  String get pinLabel;

  /// No description provided for @pinConfirmLabel.
  ///
  /// In id, this message translates to:
  /// **'Konfirmasi PIN'**
  String get pinConfirmLabel;

  /// No description provided for @pinMismatch.
  ///
  /// In id, this message translates to:
  /// **'PIN tidak sama'**
  String get pinMismatch;

  /// No description provided for @pinTooShort.
  ///
  /// In id, this message translates to:
  /// **'Pakai 4 sampai 6 digit'**
  String get pinTooShort;

  /// No description provided for @wrongPin.
  ///
  /// In id, this message translates to:
  /// **'PIN salah'**
  String get wrongPin;

  /// No description provided for @unlockLabel.
  ///
  /// In id, this message translates to:
  /// **'Buka'**
  String get unlockLabel;

  /// No description provided for @unlockTitle.
  ///
  /// In id, this message translates to:
  /// **'Buka Lekas'**
  String get unlockTitle;

  /// No description provided for @levelLabel.
  ///
  /// In id, this message translates to:
  /// **'Jenjang'**
  String get levelLabel;

  /// No description provided for @enableAppLock.
  ///
  /// In id, this message translates to:
  /// **'Aktifkan Kunci Aplikasi'**
  String get enableAppLock;

  /// No description provided for @appLockMethod.
  ///
  /// In id, this message translates to:
  /// **'Sidik jari atau PIN'**
  String get appLockMethod;

  /// No description provided for @schoolModeTheme.
  ///
  /// In id, this message translates to:
  /// **'Tema Mode SMA'**
  String get schoolModeTheme;

  /// No description provided for @schoolModeThemeSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Ubah terminologi ke SMA'**
  String get schoolModeThemeSubtitle;

  /// No description provided for @iconShortcutsTitle.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan Notifikasi'**
  String get iconShortcutsTitle;

  /// No description provided for @notificationChannelsTitle.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan Notifikasi'**
  String get notificationChannelsTitle;

  /// No description provided for @notificationChannelsHint.
  ///
  /// In id, this message translates to:
  /// **'Lekas meminta Android menangani notifikasi. Android yang menentukan: kamu bisa membungkam, memblokir, atau mencopot kanal apa pun dari layar ini.'**
  String get notificationChannelsHint;

  /// No description provided for @appIconShortcut.
  ///
  /// In id, this message translates to:
  /// **'Pintasan Ikon Aplikasi'**
  String get appIconShortcut;

  /// No description provided for @appIconShortcutSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Tekan lama ikon peluncur: Tambah Tugas, Hari Ini, Inbox'**
  String get appIconShortcutSubtitle;

  /// No description provided for @quickSettingsTile.
  ///
  /// In id, this message translates to:
  /// **'Tile Quick Settings'**
  String get quickSettingsTile;

  /// No description provided for @quickSettingsTileSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Satu ketukan dari bilah notifikasi membuka Quick Add'**
  String get quickSettingsTileSubtitle;

  /// No description provided for @optionalPersistentNotification.
  ///
  /// In id, this message translates to:
  /// **'Notifikasi Tetap Opsional'**
  String get optionalPersistentNotification;

  /// No description provided for @optionalPersistentNotificationSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Kolom ketik cepat (dimatikan bawaan)'**
  String get optionalPersistentNotificationSubtitle;

  /// No description provided for @globalQuickLinksTitle.
  ///
  /// In id, this message translates to:
  /// **'Tautan Cepat Global'**
  String get globalQuickLinksTitle;

  /// No description provided for @quickLinkSiakad.
  ///
  /// In id, this message translates to:
  /// **'SIAKAD'**
  String get quickLinkSiakad;

  /// No description provided for @addQuickLink.
  ///
  /// In id, this message translates to:
  /// **'Tambah tautan cepat'**
  String get addQuickLink;

  /// No description provided for @linkTitleLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama'**
  String get linkTitleLabel;

  /// No description provided for @deleteQuickLink.
  ///
  /// In id, this message translates to:
  /// **'Hapus tautan?'**
  String get deleteQuickLink;

  /// No description provided for @emptyQuickLinks.
  ///
  /// In id, this message translates to:
  /// **'Belum ada tautan cepat. Ketuk tombol tambah untuk situs yang sering kamu buka.'**
  String get emptyQuickLinks;

  /// No description provided for @quickLinkELearning.
  ///
  /// In id, this message translates to:
  /// **'E-Learning Kampus'**
  String get quickLinkELearning;

  /// No description provided for @quickLinkLibrary.
  ///
  /// In id, this message translates to:
  /// **'Perpustakaan'**
  String get quickLinkLibrary;

  /// No description provided for @simpleRecurringTasksTitle.
  ///
  /// In id, this message translates to:
  /// **'Tugas Berulang Sederhana'**
  String get simpleRecurringTasksTitle;

  /// No description provided for @recurringTasksExplainer.
  ///
  /// In id, this message translates to:
  /// **'Pilih ritme dan namanya. Setiap kali Anda mencentang tugas ini selesai di Hari Ini, tugas berikutnya dibuat otomatis.'**
  String get recurringTasksExplainer;

  /// No description provided for @repeatDaily.
  ///
  /// In id, this message translates to:
  /// **'Harian'**
  String get repeatDaily;

  /// No description provided for @repeatDailySubtitle.
  ///
  /// In id, this message translates to:
  /// **'Setiap hari'**
  String get repeatDailySubtitle;

  /// No description provided for @repeatWeekly.
  ///
  /// In id, this message translates to:
  /// **'Mingguan'**
  String get repeatWeekly;

  /// No description provided for @repeatWeeklySubtitle.
  ///
  /// In id, this message translates to:
  /// **'Hari tertentu setiap minggu'**
  String get repeatWeeklySubtitle;

  /// No description provided for @repeatMonthly.
  ///
  /// In id, this message translates to:
  /// **'Bulanan'**
  String get repeatMonthly;

  /// No description provided for @repeatMonthlySubtitle.
  ///
  /// In id, this message translates to:
  /// **'Tanggal tertentu setiap bulan'**
  String get repeatMonthlySubtitle;

  /// No description provided for @duplicateDetectionTitle.
  ///
  /// In id, this message translates to:
  /// **'Deteksi Duplikat'**
  String get duplicateDetectionTitle;

  /// No description provided for @duplicateDetectionItemSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Deteksi duplikat untuk tugas ini'**
  String get duplicateDetectionItemSubtitle;

  /// No description provided for @semesterStatsTitle.
  ///
  /// In id, this message translates to:
  /// **'Statistik dan Rekap Semester'**
  String get semesterStatsTitle;

  /// No description provided for @onTimePercentage.
  ///
  /// In id, this message translates to:
  /// **'Persentase Tepat Waktu'**
  String get onTimePercentage;

  /// No description provided for @busiestCourse.
  ///
  /// In id, this message translates to:
  /// **'Matkul Terpadat'**
  String get busiestCourse;

  /// No description provided for @attendanceRecap.
  ///
  /// In id, this message translates to:
  /// **'Rekap Kehadiran'**
  String get attendanceRecap;

  /// No description provided for @weeklyTrend.
  ///
  /// In id, this message translates to:
  /// **'Tren Per Minggu'**
  String get weeklyTrend;

  /// No description provided for @exportImagePdfTitle.
  ///
  /// In id, this message translates to:
  /// **'Bagikan Laporan'**
  String get exportImagePdfTitle;

  /// No description provided for @exportWeekSchedule.
  ///
  /// In id, this message translates to:
  /// **'Ekspor Jadwal Minggu'**
  String get exportWeekSchedule;

  /// No description provided for @exportWeekScheduleSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Bagikan jadwal minggu ini sebagai teks'**
  String get exportWeekScheduleSubtitle;

  /// No description provided for @exportTaskList.
  ///
  /// In id, this message translates to:
  /// **'Ekspor Daftar Tugas'**
  String get exportTaskList;

  /// No description provided for @exportTaskListSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Bagikan daftar tugas sebagai teks'**
  String get exportTaskListSubtitle;

  /// No description provided for @exportGradeRecap.
  ///
  /// In id, this message translates to:
  /// **'Ekspor Rekap Nilai'**
  String get exportGradeRecap;

  /// No description provided for @exportGradeRecapSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Bagikan bobot nilai per mata kuliah sebagai teks'**
  String get exportGradeRecapSubtitle;

  /// No description provided for @exportDeadlineHistory.
  ///
  /// In id, this message translates to:
  /// **'Ekspor Riwayat Deadline'**
  String get exportDeadlineHistory;

  /// No description provided for @exportDeadlineHistorySubtitle.
  ///
  /// In id, this message translates to:
  /// **'Bagikan riwayat perubahan deadline sebagai teks'**
  String get exportDeadlineHistorySubtitle;

  /// No description provided for @shortcutsTitle.
  ///
  /// In id, this message translates to:
  /// **'Pintasan'**
  String get shortcutsTitle;

  /// No description provided for @toolsTitle.
  ///
  /// In id, this message translates to:
  /// **'Alat'**
  String get toolsTitle;

  /// No description provided for @widgetTaskListSubtitle.
  ///
  /// In id, this message translates to:
  /// **'3-6 baris dengan kotak centang'**
  String get widgetTaskListSubtitle;

  /// No description provided for @widgetTodayClasses.
  ///
  /// In id, this message translates to:
  /// **'Kelas Hari Ini'**
  String get widgetTodayClasses;

  /// No description provided for @widgetTodayClassesSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Jadwal singkat'**
  String get widgetTodayClassesSubtitle;

  /// No description provided for @widgetExamCountdown.
  ///
  /// In id, this message translates to:
  /// **'Hitung Mundur Ujian'**
  String get widgetExamCountdown;

  /// No description provided for @widgetExamCountdownSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Countdown ke ujian berikutnya'**
  String get widgetExamCountdownSubtitle;

  /// No description provided for @widgetTodayFocus.
  ///
  /// In id, this message translates to:
  /// **'Fokus Hari Ini'**
  String get widgetTodayFocus;

  /// No description provided for @widgetTodayFocusSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Tiga tugas fokus dengan kotak centang'**
  String get widgetTodayFocusSubtitle;

  /// No description provided for @todayFocusTitle.
  ///
  /// In id, this message translates to:
  /// **'Fokus Hari Ini'**
  String get todayFocusTitle;

  /// No description provided for @ocrScreenshotTitle.
  ///
  /// In id, this message translates to:
  /// **'OCR Tangkapan Layar'**
  String get ocrScreenshotTitle;

  /// No description provided for @chooseScreenshot.
  ///
  /// In id, this message translates to:
  /// **'Pilih Tangkapan Layar'**
  String get chooseScreenshot;

  /// No description provided for @chooseScreenshotSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Pilih gambar untuk diekstrak teksnya'**
  String get chooseScreenshotSubtitle;

  /// No description provided for @extractedFile.
  ///
  /// In id, this message translates to:
  /// **'Diekstrak: {path}'**
  String extractedFile(String path);

  /// No description provided for @ocrLimitations.
  ///
  /// In id, this message translates to:
  /// **'Batasan OCR'**
  String get ocrLimitations;

  /// No description provided for @ocrLimitationsSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Hasil OCR pada tulisan tangan atau foto miring akan buruk.'**
  String get ocrLimitationsSubtitle;

  /// No description provided for @gradePredictionTitle.
  ///
  /// In id, this message translates to:
  /// **'Prediksi Nilai'**
  String get gradePredictionTitle;

  /// No description provided for @noGradeComponents.
  ///
  /// In id, this message translates to:
  /// **'Belum ada komponen penilaian.'**
  String get noGradeComponents;

  /// No description provided for @weightPercentLabel.
  ///
  /// In id, this message translates to:
  /// **'Bobot: {percent}%'**
  String weightPercentLabel(String percent);

  /// No description provided for @autoBackupTitle.
  ///
  /// In id, this message translates to:
  /// **'Cadangan Otomatis'**
  String get autoBackupTitle;

  /// No description provided for @weeklyBackup.
  ///
  /// In id, this message translates to:
  /// **'Cadangan Mingguan'**
  String get weeklyBackup;

  /// No description provided for @weeklyBackupSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Cadangan otomatis ke folder yang dipilih'**
  String get weeklyBackupSubtitle;

  /// No description provided for @backupFolderPicked.
  ///
  /// In id, this message translates to:
  /// **'Folder cadangan: {path}'**
  String backupFolderPicked(String path);

  /// No description provided for @keepLast4Backups.
  ///
  /// In id, this message translates to:
  /// **'Simpan 4 Cadangan Terakhir'**
  String get keepLast4Backups;

  /// No description provided for @keepLast4BackupsSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Cadangan lebih lama akan dihapus otomatis'**
  String get keepLast4BackupsSubtitle;

  /// No description provided for @warnOlderThan14Days.
  ///
  /// In id, this message translates to:
  /// **'Peringatan Bila > 14 Hari'**
  String get warnOlderThan14Days;

  /// No description provided for @warnOlderThan14DaysSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Peringatkan bila cadangan terakhir lebih dari 14 hari'**
  String get warnOlderThan14DaysSubtitle;

  /// No description provided for @deadlineHistoryTitle.
  ///
  /// In id, this message translates to:
  /// **'Riwayat Deadline'**
  String get deadlineHistoryTitle;

  /// No description provided for @emptyDeadlineHistory.
  ///
  /// In id, this message translates to:
  /// **'Belum ada riwayat perubahan deadline.'**
  String get emptyDeadlineHistory;

  /// No description provided for @deadlineChangeLabel.
  ///
  /// In id, this message translates to:
  /// **'{oldValue} → {newValue}'**
  String deadlineChangeLabel(String oldValue, String newValue);

  /// No description provided for @mergeImportTitle.
  ///
  /// In id, this message translates to:
  /// **'Impor Gabung'**
  String get mergeImportTitle;

  /// No description provided for @importAndMergeBackup.
  ///
  /// In id, this message translates to:
  /// **'Impor dan Gabung Cadangan'**
  String get importAndMergeBackup;

  /// No description provided for @importAndMergeBackupSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Gabungkan data dari cadangan dengan data saat ini'**
  String get importAndMergeBackupSubtitle;

  /// No description provided for @mergedTasks.
  ///
  /// In id, this message translates to:
  /// **'Digabung: {count} tugas'**
  String mergedTasks(int count);

  /// No description provided for @actionFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal: {error}'**
  String actionFailed(String error);

  /// No description provided for @multiLineQuickAddTitle.
  ///
  /// In id, this message translates to:
  /// **'Quick Add Banyak Baris'**
  String get multiLineQuickAddTitle;

  /// No description provided for @pasteMultipleLinesLabel.
  ///
  /// In id, this message translates to:
  /// **'Tempel beberapa baris (satu baris = satu tugas)'**
  String get pasteMultipleLinesLabel;

  /// No description provided for @tasksWillBeCreated.
  ///
  /// In id, this message translates to:
  /// **'{count} tugas akan dibuat'**
  String tasksWillBeCreated(int count);

  /// No description provided for @createTasks.
  ///
  /// In id, this message translates to:
  /// **'Buat Tugas'**
  String get createTasks;

  /// No description provided for @trashTitle.
  ///
  /// In id, this message translates to:
  /// **'Sampah'**
  String get trashTitle;

  /// No description provided for @emptyTrash.
  ///
  /// In id, this message translates to:
  /// **'Sampah kosong.'**
  String get emptyTrash;

  /// No description provided for @deletedAtLabel.
  ///
  /// In id, this message translates to:
  /// **'Dihapus: {date}'**
  String deletedAtLabel(String date);

  /// No description provided for @restoreLabel.
  ///
  /// In id, this message translates to:
  /// **'Pulihkan'**
  String get restoreLabel;

  /// No description provided for @deletePermanentlyLabel.
  ///
  /// In id, this message translates to:
  /// **'Hapus permanen'**
  String get deletePermanentlyLabel;

  /// No description provided for @deletePermanentlyBody.
  ///
  /// In id, this message translates to:
  /// **'Tugas ini hilang selamanya dan tidak bisa dibatalkan.'**
  String get deletePermanentlyBody;

  /// No description provided for @attachmentsTitle.
  ///
  /// In id, this message translates to:
  /// **'Lampiran'**
  String get attachmentsTitle;

  /// No description provided for @classContactsLinksTitle.
  ///
  /// In id, this message translates to:
  /// **'Kontak dan Tautan Kelas'**
  String get classContactsLinksTitle;

  /// No description provided for @lecturerLabel.
  ///
  /// In id, this message translates to:
  /// **'Dosen / Pengajar'**
  String get lecturerLabel;

  /// No description provided for @roomLabel.
  ///
  /// In id, this message translates to:
  /// **'Ruangan'**
  String get roomLabel;

  /// No description provided for @classLinkLabel.
  ///
  /// In id, this message translates to:
  /// **'Tautan Kelas'**
  String get classLinkLabel;

  /// No description provided for @openLecturerWhatsApp.
  ///
  /// In id, this message translates to:
  /// **'Buka WhatsApp Dosen'**
  String get openLecturerWhatsApp;

  /// No description provided for @copyRoomNumber.
  ///
  /// In id, this message translates to:
  /// **'Salin Nomor Ruangan'**
  String get copyRoomNumber;

  /// No description provided for @examStudyMaterialsTitle.
  ///
  /// In id, this message translates to:
  /// **'Ujian dan Materi Belajar'**
  String get examStudyMaterialsTitle;

  /// No description provided for @noExamsYet.
  ///
  /// In id, this message translates to:
  /// **'Belum ada ujian.'**
  String get noExamsYet;

  /// No description provided for @daysRemaining.
  ///
  /// In id, this message translates to:
  /// **'{days} hari lagi'**
  String daysRemaining(int days);

  /// No description provided for @examNoDeadline.
  ///
  /// In id, this message translates to:
  /// **'Kapan-kapan'**
  String get examNoDeadline;

  /// No description provided for @quizLabel.
  ///
  /// In id, this message translates to:
  /// **'Kuis'**
  String get quizLabel;

  /// No description provided for @midtermLabel.
  ///
  /// In id, this message translates to:
  /// **'UTS'**
  String get midtermLabel;

  /// No description provided for @finalExamLabel.
  ///
  /// In id, this message translates to:
  /// **'UAS'**
  String get finalExamLabel;

  /// No description provided for @morningNightSummaryTitle.
  ///
  /// In id, this message translates to:
  /// **'Ringkasan Pagi dan Malam'**
  String get morningNightSummaryTitle;

  /// No description provided for @todaySummary.
  ///
  /// In id, this message translates to:
  /// **'Ringkasan Hari Ini'**
  String get todaySummary;

  /// No description provided for @todayTasksLabel.
  ///
  /// In id, this message translates to:
  /// **'Tugas hari ini'**
  String get todayTasksLabel;

  /// No description provided for @tomorrowTasksLabel.
  ///
  /// In id, this message translates to:
  /// **'Tugas besok'**
  String get tomorrowTasksLabel;

  /// No description provided for @overdueTasksLabel.
  ///
  /// In id, this message translates to:
  /// **'Tugas terlambat'**
  String get overdueTasksLabel;

  /// No description provided for @doneTodayLabel.
  ///
  /// In id, this message translates to:
  /// **'Selesai hari ini'**
  String get doneTodayLabel;

  /// No description provided for @summaryScheduleNote.
  ///
  /// In id, this message translates to:
  /// **'Ringkasan pagi dikirim pukul 07.00\nPenutup malam dikirim pukul 20.30'**
  String get summaryScheduleNote;

  /// No description provided for @searchFilterTitle.
  ///
  /// In id, this message translates to:
  /// **'Pencarian dan Penyaring'**
  String get searchFilterTitle;

  /// No description provided for @searchTitleOrNotesLabel.
  ///
  /// In id, this message translates to:
  /// **'Cari judul atau catatan'**
  String get searchTitleOrNotesLabel;

  /// No description provided for @filterLabel.
  ///
  /// In id, this message translates to:
  /// **'Penyaring'**
  String get filterLabel;

  /// No description provided for @filterSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Kategori, status, urutan'**
  String get filterSubtitle;

  /// No description provided for @newSemester.
  ///
  /// In id, this message translates to:
  /// **'Semester Baru'**
  String get newSemester;

  /// No description provided for @semesterPeriodExample.
  ///
  /// In id, this message translates to:
  /// **'Contoh: Ganjil 2026/2027'**
  String get semesterPeriodExample;

  /// No description provided for @deleteLabel.
  ///
  /// In id, this message translates to:
  /// **'Hapus'**
  String get deleteLabel;

  /// No description provided for @createNewSemester.
  ///
  /// In id, this message translates to:
  /// **'Buat Semester Baru'**
  String get createNewSemester;

  /// No description provided for @snoozeReminderTitle.
  ///
  /// In id, this message translates to:
  /// **'Tunda Pengingat'**
  String get snoozeReminderTitle;

  /// No description provided for @pickSnoozeTimeLabel.
  ///
  /// In id, this message translates to:
  /// **'Pilih waktu tunda:'**
  String get pickSnoozeTimeLabel;

  /// No description provided for @oneHourLabel.
  ///
  /// In id, this message translates to:
  /// **'1 jam'**
  String get oneHourLabel;

  /// No description provided for @tonight7pmLabel.
  ///
  /// In id, this message translates to:
  /// **'Nanti malam 19.00'**
  String get tonight7pmLabel;

  /// No description provided for @tomorrow7amLabel.
  ///
  /// In id, this message translates to:
  /// **'Besok pagi 07.00'**
  String get tomorrow7amLabel;

  /// No description provided for @weekendLabel.
  ///
  /// In id, this message translates to:
  /// **'Akhir pekan'**
  String get weekendLabel;

  /// No description provided for @pickTimeLabel.
  ///
  /// In id, this message translates to:
  /// **'Pilih waktu'**
  String get pickTimeLabel;

  /// No description provided for @meetingNotesTitle.
  ///
  /// In id, this message translates to:
  /// **'Catatan Pertemuan'**
  String get meetingNotesTitle;

  /// No description provided for @noteTitleLabel.
  ///
  /// In id, this message translates to:
  /// **'Judul catatan'**
  String get noteTitleLabel;

  /// No description provided for @noteBodyLabel.
  ///
  /// In id, this message translates to:
  /// **'Isi catatan'**
  String get noteBodyLabel;

  /// No description provided for @noMeetingNotesYet.
  ///
  /// In id, this message translates to:
  /// **'Belum ada catatan pertemuan.'**
  String get noMeetingNotesYet;

  /// No description provided for @untitledNote.
  ///
  /// In id, this message translates to:
  /// **'Tanpa judul'**
  String get untitledNote;

  /// No description provided for @submissionMethodTitle.
  ///
  /// In id, this message translates to:
  /// **'Cara Kumpul'**
  String get submissionMethodTitle;

  /// No description provided for @submissionMethodLabel.
  ///
  /// In id, this message translates to:
  /// **'Cara Kumpul'**
  String get submissionMethodLabel;

  /// No description provided for @submitMethodPaper.
  ///
  /// In id, this message translates to:
  /// **'Kertas / Hard Copy'**
  String get submitMethodPaper;

  /// No description provided for @othersLabel.
  ///
  /// In id, this message translates to:
  /// **'Lainnya'**
  String get othersLabel;

  /// No description provided for @submitTargetLabel.
  ///
  /// In id, this message translates to:
  /// **'Tujuan (email, kelas LMS, ruangan)'**
  String get submitTargetLabel;

  /// No description provided for @filenamePatternLabel.
  ///
  /// In id, this message translates to:
  /// **'Pola Nama Berkas'**
  String get filenamePatternLabel;

  /// No description provided for @componentWeightTitle.
  ///
  /// In id, this message translates to:
  /// **'Bobot Komponen - {spaceName}'**
  String componentWeightTitle(String spaceName);

  /// No description provided for @weightPercentFieldLabel.
  ///
  /// In id, this message translates to:
  /// **'Bobot (%)'**
  String get weightPercentFieldLabel;

  /// No description provided for @weightTotalMustBe100.
  ///
  /// In id, this message translates to:
  /// **'Total bobot: {total}%, harus 100%'**
  String weightTotalMustBe100(String total);

  /// No description provided for @assignmentLabel.
  ///
  /// In id, this message translates to:
  /// **'Tugas'**
  String get assignmentLabel;

  /// No description provided for @attendanceLabel.
  ///
  /// In id, this message translates to:
  /// **'Kehadiran'**
  String get attendanceLabel;

  /// No description provided for @subtasksTitle.
  ///
  /// In id, this message translates to:
  /// **'Subtugas'**
  String get subtasksTitle;

  /// No description provided for @noSubtasksYet.
  ///
  /// In id, this message translates to:
  /// **'Belum ada subtugas.'**
  String get noSubtasksYet;

  /// No description provided for @editSubtaskTitle.
  ///
  /// In id, this message translates to:
  /// **'Edit Subtugas'**
  String get editSubtaskTitle;

  /// No description provided for @personalTargetTitle.
  ///
  /// In id, this message translates to:
  /// **'Target Pribadi'**
  String get personalTargetTitle;

  /// No description provided for @targetCompletionDate.
  ///
  /// In id, this message translates to:
  /// **'Target Selesai'**
  String get targetCompletionDate;

  /// No description provided for @notSetYet.
  ///
  /// In id, this message translates to:
  /// **'Belum diatur'**
  String get notSetYet;

  /// No description provided for @attendanceTitle.
  ///
  /// In id, this message translates to:
  /// **'Kehadiran'**
  String get attendanceTitle;

  /// No description provided for @presentLabel.
  ///
  /// In id, this message translates to:
  /// **'Hadir'**
  String get presentLabel;

  /// No description provided for @remainingAbsenceQuota.
  ///
  /// In id, this message translates to:
  /// **'Sisa Jatah Absen'**
  String get remainingAbsenceQuota;

  /// No description provided for @markLabel.
  ///
  /// In id, this message translates to:
  /// **'Tandai'**
  String get markLabel;

  /// No description provided for @absentLabel.
  ///
  /// In id, this message translates to:
  /// **'Absen'**
  String get absentLabel;

  /// No description provided for @excusedLabel.
  ///
  /// In id, this message translates to:
  /// **'Izin'**
  String get excusedLabel;

  /// No description provided for @sickLabel.
  ///
  /// In id, this message translates to:
  /// **'Sakit'**
  String get sickLabel;

  /// No description provided for @shareIntakeTitle.
  ///
  /// In id, this message translates to:
  /// **'Tugas dari Bagikan'**
  String get shareIntakeTitle;

  /// No description provided for @shareIntakeHint.
  ///
  /// In id, this message translates to:
  /// **'Centang kalimat yang mau dibuat tugas, lalu koreksi lewat chip.'**
  String get shareIntakeHint;

  /// No description provided for @shareNoCandidates.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada kalimat yang cocok. Simpan sebagai satu tugas.'**
  String get shareNoCandidates;

  /// No description provided for @saveSelected.
  ///
  /// In id, this message translates to:
  /// **'Simpan yang Dicentang'**
  String get saveSelected;

  /// No description provided for @savedTasksCount.
  ///
  /// In id, this message translates to:
  /// **'Tersimpan: {count} tugas'**
  String savedTasksCount(int count);

  /// No description provided for @savedViewsTitle.
  ///
  /// In id, this message translates to:
  /// **'Tampilan Tersimpan'**
  String get savedViewsTitle;

  /// No description provided for @saveViewTitle.
  ///
  /// In id, this message translates to:
  /// **'Simpan Tampilan'**
  String get saveViewTitle;

  /// No description provided for @viewNameLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama tampilan'**
  String get viewNameLabel;

  /// No description provided for @overdueTaskReminderTitle.
  ///
  /// In id, this message translates to:
  /// **'Pengingat Tugas Terlambat'**
  String get overdueTaskReminderTitle;

  /// No description provided for @noOverdueTasks.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada tugas terlambat.'**
  String get noOverdueTasks;

  /// No description provided for @overdueDaysLabel.
  ///
  /// In id, this message translates to:
  /// **'Terlambat {days} hari. Deadline: {deadline}'**
  String overdueDaysLabel(int days, String deadline);

  /// No description provided for @resetDeadlineLabel.
  ///
  /// In id, this message translates to:
  /// **'Atur ulang'**
  String get resetDeadlineLabel;

  /// No description provided for @priorityBadgeLabel.
  ///
  /// In id, this message translates to:
  /// **'Prioritas {value}'**
  String priorityBadgeLabel(String value);

  /// No description provided for @deadlineAtLabel.
  ///
  /// In id, this message translates to:
  /// **'Deadline: {value}'**
  String deadlineAtLabel(String value);

  /// No description provided for @estimateMinutesLabel.
  ///
  /// In id, this message translates to:
  /// **'Estimasi: {minutes} menit'**
  String estimateMinutesLabel(int minutes);

  /// No description provided for @subtaskProgressLabel.
  ///
  /// In id, this message translates to:
  /// **'Subtugas ({done}/{total})'**
  String subtaskProgressLabel(int done, int total);

  /// No description provided for @addLabel.
  ///
  /// In id, this message translates to:
  /// **'Tambah'**
  String get addLabel;

  /// No description provided for @reopenTooltip.
  ///
  /// In id, this message translates to:
  /// **'Buka kembali'**
  String get reopenTooltip;

  /// No description provided for @markDoneTooltip.
  ///
  /// In id, this message translates to:
  /// **'Tandai selesai'**
  String get markDoneTooltip;

  /// No description provided for @addSubtaskTitle.
  ///
  /// In id, this message translates to:
  /// **'Tambah Subtugas'**
  String get addSubtaskTitle;

  /// No description provided for @subtaskTitleHint.
  ///
  /// In id, this message translates to:
  /// **'Judul subtugas'**
  String get subtaskTitleHint;

  /// No description provided for @statusTodo.
  ///
  /// In id, this message translates to:
  /// **'Belum'**
  String get statusTodo;

  /// No description provided for @statusDoing.
  ///
  /// In id, this message translates to:
  /// **'Dikerjakan'**
  String get statusDoing;

  /// No description provided for @statusRevision.
  ///
  /// In id, this message translates to:
  /// **'Revisi'**
  String get statusRevision;

  /// No description provided for @taskModeGroup.
  ///
  /// In id, this message translates to:
  /// **'Kelompok'**
  String get taskModeGroup;

  /// No description provided for @emptyInboxNote.
  ///
  /// In id, this message translates to:
  /// **'Belum ada catatan.'**
  String get emptyInboxNote;

  /// No description provided for @noNotesLabel.
  ///
  /// In id, this message translates to:
  /// **'Tanpa catatan'**
  String get noNotesLabel;

  /// No description provided for @previousMonth.
  ///
  /// In id, this message translates to:
  /// **'Bulan sebelumnya'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In id, this message translates to:
  /// **'Bulan berikutnya'**
  String get nextMonth;

  /// No description provided for @quickAddMenuLabel.
  ///
  /// In id, this message translates to:
  /// **'Tambah Tugas Cepat'**
  String get quickAddMenuLabel;

  /// No description provided for @smartSnoozeLabel.
  ///
  /// In id, this message translates to:
  /// **'Tunda Cerdas'**
  String get smartSnoozeLabel;

  /// No description provided for @morningNightSummaryShort.
  ///
  /// In id, this message translates to:
  /// **'Ringkasan Pagi/Malam'**
  String get morningNightSummaryShort;

  /// No description provided for @overdueTasksMenuLabel.
  ///
  /// In id, this message translates to:
  /// **'Tugas Terlambat'**
  String get overdueTasksMenuLabel;

  /// No description provided for @exportBackupShort.
  ///
  /// In id, this message translates to:
  /// **'Ekspor Cadangan'**
  String get exportBackupShort;

  /// No description provided for @importBackupShort.
  ///
  /// In id, this message translates to:
  /// **'Impor Cadangan'**
  String get importBackupShort;

  /// No description provided for @emptySpaces.
  ///
  /// In id, this message translates to:
  /// **'Belum ada kategori.'**
  String get emptySpaces;

  /// No description provided for @spaceCodeValue.
  ///
  /// In id, this message translates to:
  /// **'Kode: {value}'**
  String spaceCodeValue(String value);

  /// No description provided for @spaceLevelValue.
  ///
  /// In id, this message translates to:
  /// **'Jenjang: {value}'**
  String spaceLevelValue(String value);

  /// No description provided for @spacePeriodValue.
  ///
  /// In id, this message translates to:
  /// **'Semester: {value}'**
  String spacePeriodValue(String value);

  /// No description provided for @spaceSksValue.
  ///
  /// In id, this message translates to:
  /// **'SKS: {value}'**
  String spaceSksValue(String value);

  /// No description provided for @spaceTargetGradeValue.
  ///
  /// In id, this message translates to:
  /// **'Target Nilai: {value}'**
  String spaceTargetGradeValue(String value);

  /// No description provided for @classScheduleTitle.
  ///
  /// In id, this message translates to:
  /// **'Jadwal Kelas'**
  String get classScheduleTitle;

  /// No description provided for @tasksMenuLabel.
  ///
  /// In id, this message translates to:
  /// **'Tugas'**
  String get tasksMenuLabel;

  /// No description provided for @componentWeightLabel.
  ///
  /// In id, this message translates to:
  /// **'Bobot Komponen'**
  String get componentWeightLabel;

  /// No description provided for @defaultChecklistShort.
  ///
  /// In id, this message translates to:
  /// **'Daftar Bawaan'**
  String get defaultChecklistShort;

  /// No description provided for @startTimeLabel.
  ///
  /// In id, this message translates to:
  /// **'Jam Mulai (HH:MM)'**
  String get startTimeLabel;

  /// No description provided for @endTimeLabel.
  ///
  /// In id, this message translates to:
  /// **'Jam Selesai (HH:MM)'**
  String get endTimeLabel;

  /// No description provided for @emptyClassSchedule.
  ///
  /// In id, this message translates to:
  /// **'Belum ada jadwal kelas.'**
  String get emptyClassSchedule;

  /// No description provided for @monday.
  ///
  /// In id, this message translates to:
  /// **'Senin'**
  String get monday;

  /// No description provided for @tuesday.
  ///
  /// In id, this message translates to:
  /// **'Selasa'**
  String get tuesday;

  /// No description provided for @wednesday.
  ///
  /// In id, this message translates to:
  /// **'Rabu'**
  String get wednesday;

  /// No description provided for @thursday.
  ///
  /// In id, this message translates to:
  /// **'Kamis'**
  String get thursday;

  /// No description provided for @friday.
  ///
  /// In id, this message translates to:
  /// **'Jumat'**
  String get friday;

  /// No description provided for @saturday.
  ///
  /// In id, this message translates to:
  /// **'Sabtu'**
  String get saturday;

  /// No description provided for @sunday.
  ///
  /// In id, this message translates to:
  /// **'Minggu'**
  String get sunday;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Lekas membantumu mencatat tugas dan deadline kuliah.'**
  String get welcomeSubtitle;

  /// No description provided for @enterFirstCourseSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Masukkan nama kategori pertama kamu.'**
  String get enterFirstCourseSubtitle;

  /// No description provided for @firstCourseFallback.
  ///
  /// In id, this message translates to:
  /// **'Kategori Pertama'**
  String get firstCourseFallback;

  /// No description provided for @allLabel.
  ///
  /// In id, this message translates to:
  /// **'Semua'**
  String get allLabel;

  /// No description provided for @typeLabReport.
  ///
  /// In id, this message translates to:
  /// **'Laprak'**
  String get typeLabReport;

  /// No description provided for @typePaper.
  ///
  /// In id, this message translates to:
  /// **'Makalah'**
  String get typePaper;

  /// No description provided for @typePresentation.
  ///
  /// In id, this message translates to:
  /// **'Presentasi'**
  String get typePresentation;

  /// No description provided for @emptyTaskList.
  ///
  /// In id, this message translates to:
  /// **'Belum ada tugas.'**
  String get emptyTaskList;

  /// No description provided for @typeLabel.
  ///
  /// In id, this message translates to:
  /// **'Jenis'**
  String get typeLabel;

  /// No description provided for @attachmentFileMissing.
  ///
  /// In id, this message translates to:
  /// **'File tidak ada di perangkat ini.'**
  String get attachmentFileMissing;

  /// No description provided for @viewSaved.
  ///
  /// In id, this message translates to:
  /// **'Tampilan disimpan'**
  String get viewSaved;

  /// No description provided for @deleteSavedView.
  ///
  /// In id, this message translates to:
  /// **'Hapus tampilan?'**
  String get deleteSavedView;

  /// No description provided for @emptySavedViews.
  ///
  /// In id, this message translates to:
  /// **'Belum ada tampilan tersimpan. Pakai ikon bookmark di Pencarian untuk menyimpannya.'**
  String get emptySavedViews;

  /// No description provided for @tapToOpenView.
  ///
  /// In id, this message translates to:
  /// **'Ketuk untuk membuka'**
  String get tapToOpenView;

  /// No description provided for @openLabel.
  ///
  /// In id, this message translates to:
  /// **'Buka'**
  String get openLabel;

  /// No description provided for @noDuplicateFound.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada duplikat untuk tugas ini.'**
  String get noDuplicateFound;

  /// No description provided for @saved.
  ///
  /// In id, this message translates to:
  /// **'Tersimpan'**
  String get saved;

  /// No description provided for @copiedToClipboard.
  ///
  /// In id, this message translates to:
  /// **'Disalin ke papan klip'**
  String get copiedToClipboard;

  /// No description provided for @noStatsDataYet.
  ///
  /// In id, this message translates to:
  /// **'Belum ada data untuk statistik ini.'**
  String get noStatsDataYet;

  /// No description provided for @attendanceSavedToday.
  ///
  /// In id, this message translates to:
  /// **'Kehadiran hari ini: {status}'**
  String attendanceSavedToday(String status);

  /// No description provided for @featureNotAvailable.
  ///
  /// In id, this message translates to:
  /// **'Fitur ini belum tersedia.'**
  String get featureNotAvailable;

  /// No description provided for @enabledLabel.
  ///
  /// In id, this message translates to:
  /// **'Aktif'**
  String get enabledLabel;

  /// No description provided for @disabledLabel.
  ///
  /// In id, this message translates to:
  /// **'Nonaktif'**
  String get disabledLabel;

  /// No description provided for @spaceCreated.
  ///
  /// In id, this message translates to:
  /// **'Kategori dibuat: {name}'**
  String spaceCreated(String name);

  /// No description provided for @deleted.
  ///
  /// In id, this message translates to:
  /// **'Dihapus'**
  String get deleted;

  /// No description provided for @sampleDataRemoved.
  ///
  /// In id, this message translates to:
  /// **'Data contoh dihapus'**
  String get sampleDataRemoved;

  /// No description provided for @sectionOverdue.
  ///
  /// In id, this message translates to:
  /// **'Terlambat'**
  String get sectionOverdue;

  /// No description provided for @sectionDoing.
  ///
  /// In id, this message translates to:
  /// **'Sedang Dikerjakan'**
  String get sectionDoing;

  /// No description provided for @sectionToday.
  ///
  /// In id, this message translates to:
  /// **'Hari Ini dan Besok'**
  String get sectionToday;

  /// No description provided for @sectionThisWeek.
  ///
  /// In id, this message translates to:
  /// **'Minggu Ini'**
  String get sectionThisWeek;

  /// No description provided for @sectionUpcoming.
  ///
  /// In id, this message translates to:
  /// **'Mendatang'**
  String get sectionUpcoming;

  /// No description provided for @sectionWaiting.
  ///
  /// In id, this message translates to:
  /// **'Menunggu'**
  String get sectionWaiting;

  /// No description provided for @sectionSomeday.
  ///
  /// In id, this message translates to:
  /// **'Kapan-kapan'**
  String get sectionSomeday;

  /// No description provided for @reasonOverdue.
  ///
  /// In id, this message translates to:
  /// **'Lewat deadline'**
  String get reasonOverdue;

  /// No description provided for @reasonDueInHours.
  ///
  /// In id, this message translates to:
  /// **'{hours} jam lagi'**
  String reasonDueInHours(int hours);

  /// No description provided for @reasonHighPriority.
  ///
  /// In id, this message translates to:
  /// **'Prioritas tinggi'**
  String get reasonHighPriority;

  /// No description provided for @reasonTightEstimate.
  ///
  /// In id, this message translates to:
  /// **'Perkiraan waktu mepet'**
  String get reasonTightEstimate;

  /// No description provided for @reasonTimeLeft.
  ///
  /// In id, this message translates to:
  /// **'Sisa {hours} jam'**
  String reasonTimeLeft(int hours);

  /// No description provided for @reasonNoDeadline.
  ///
  /// In id, this message translates to:
  /// **'Tanpa deadline'**
  String get reasonNoDeadline;

  /// No description provided for @reasonWeight.
  ///
  /// In id, this message translates to:
  /// **'bobot {percent}%'**
  String reasonWeight(String percent);

  /// No description provided for @warningTitle.
  ///
  /// In id, this message translates to:
  /// **'Peringatan'**
  String get warningTitle;

  /// No description provided for @warningPermissionRevoked.
  ///
  /// In id, this message translates to:
  /// **'Izin pengingat dicabut. Ketuk untuk membuka pengaturan.'**
  String get warningPermissionRevoked;

  /// No description provided for @warningInboxPile.
  ///
  /// In id, this message translates to:
  /// **'Inbox menumpuk: {count} tugas tanpa kategori. Ketuk untuk membereskan.'**
  String warningInboxPile(int count);

  /// No description provided for @warningBusyWeek.
  ///
  /// In id, this message translates to:
  /// **'Minggu padat: {count} tugas jatuh tempo. Ketuk untuk melihat.'**
  String warningBusyWeek(int count);

  /// No description provided for @closeLabel.
  ///
  /// In id, this message translates to:
  /// **'Tutup'**
  String get closeLabel;

  /// No description provided for @selectedCount.
  ///
  /// In id, this message translates to:
  /// **'{count} dipilih'**
  String selectedCount(int count);

  /// No description provided for @selectAllLabel.
  ///
  /// In id, this message translates to:
  /// **'Pilih semua'**
  String get selectAllLabel;

  /// No description provided for @reorderLabel.
  ///
  /// In id, this message translates to:
  /// **'Ubah urutan'**
  String get reorderLabel;

  /// No description provided for @archiveLabel.
  ///
  /// In id, this message translates to:
  /// **'Arsipkan'**
  String get archiveLabel;

  /// No description provided for @archiveActive.
  ///
  /// In id, this message translates to:
  /// **'Aktif'**
  String get archiveActive;

  /// No description provided for @archiveArchive.
  ///
  /// In id, this message translates to:
  /// **'Arsip'**
  String get archiveArchive;

  /// No description provided for @archiveEmptyText.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada kategori yang diarsipkan di sini. Saat kamu mengarsip sebuah kategori, kategori itu menunggu di sini, dan bisa kamu pulihkan atau hapus permanen.'**
  String get archiveEmptyText;

  /// No description provided for @deleteSpaceTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus kategori'**
  String get deleteSpaceTitle;

  /// No description provided for @deleteSpaceBody.
  ///
  /// In id, this message translates to:
  /// **'Ini menghapus kategori beserta jadwal, presensi, catatan, komponen nilai, dan checklist. Tugasnya pindah ke Inbox. Tindakan ini tidak bisa dibatalkan.'**
  String get deleteSpaceBody;

  /// No description provided for @spaceRestored.
  ///
  /// In id, this message translates to:
  /// **'Kategori dipulihkan'**
  String get spaceRestored;

  /// No description provided for @drawerSectionTasks.
  ///
  /// In id, this message translates to:
  /// **'Tugas'**
  String get drawerSectionTasks;

  /// No description provided for @drawerSectionData.
  ///
  /// In id, this message translates to:
  /// **'Data'**
  String get drawerSectionData;

  /// No description provided for @drawerSectionSystem.
  ///
  /// In id, this message translates to:
  /// **'Sistem'**
  String get drawerSectionSystem;

  /// No description provided for @editSpaceTitle.
  ///
  /// In id, this message translates to:
  /// **'Ubah kategori'**
  String get editSpaceTitle;

  /// No description provided for @taskDeletedUndo.
  ///
  /// In id, this message translates to:
  /// **'Tugas dihapus'**
  String get taskDeletedUndo;

  /// No description provided for @tasksRestored.
  ///
  /// In id, this message translates to:
  /// **'{count} tugas dipulihkan'**
  String tasksRestored(int count);

  /// No description provided for @spacesArchivedUndo.
  ///
  /// In id, this message translates to:
  /// **'{count} kategori diarsipkan'**
  String spacesArchivedUndo(int count);

  /// No description provided for @taskCompletedUndo.
  ///
  /// In id, this message translates to:
  /// **'Tugas diselesaikan'**
  String get taskCompletedUndo;

  /// No description provided for @tasksDeletedUndo.
  ///
  /// In id, this message translates to:
  /// **'{count} tugas dihapus'**
  String tasksDeletedUndo(int count);

  /// No description provided for @bulkUpdated.
  ///
  /// In id, this message translates to:
  /// **'{count} tugas diperbarui'**
  String bulkUpdated(int count);

  /// No description provided for @snoozeSet.
  ///
  /// In id, this message translates to:
  /// **'Pengingat ditunda ke {time}'**
  String snoozeSet(String time);

  /// No description provided for @reminderIn6Hours.
  ///
  /// In id, this message translates to:
  /// **'Deadline 6 jam lagi'**
  String get reminderIn6Hours;

  /// No description provided for @reminderIn12Hours.
  ///
  /// In id, this message translates to:
  /// **'Deadline 12 jam lagi'**
  String get reminderIn12Hours;

  /// No description provided for @reminderIn18Hours.
  ///
  /// In id, this message translates to:
  /// **'Deadline 18 jam lagi'**
  String get reminderIn18Hours;

  /// No description provided for @groupedReminderTitle.
  ///
  /// In id, this message translates to:
  /// **'{count} tugas mendekati deadline'**
  String groupedReminderTitle(int count);

  /// No description provided for @summaryReminderTitle.
  ///
  /// In id, this message translates to:
  /// **'Ringkasan pengingat'**
  String get summaryReminderTitle;

  /// No description provided for @summaryReminderBody.
  ///
  /// In id, this message translates to:
  /// **'{count} pengingat digabung ke ringkasan ini'**
  String summaryReminderBody(int count);

  /// No description provided for @reminderIntensity.
  ///
  /// In id, this message translates to:
  /// **'Intensitas pengingat'**
  String get reminderIntensity;

  /// No description provided for @intensityCalm.
  ///
  /// In id, this message translates to:
  /// **'Tenang: H-1 dan 3 jam'**
  String get intensityCalm;

  /// No description provided for @intensityNormal.
  ///
  /// In id, this message translates to:
  /// **'Normal: H-3, H-1, 3 jam, 30 menit'**
  String get intensityNormal;

  /// No description provided for @intensityEager.
  ///
  /// In id, this message translates to:
  /// **'Gencar: ditambah tiap 6 jam di hari deadline'**
  String get intensityEager;

  /// No description provided for @notificationBudget.
  ///
  /// In id, this message translates to:
  /// **'Anggaran notifikasi harian'**
  String get notificationBudget;

  /// No description provided for @budgetPerDay.
  ///
  /// In id, this message translates to:
  /// **'{count} notifikasi per hari'**
  String budgetPerDay(int count);

  /// No description provided for @overdueDigestBody.
  ///
  /// In id, this message translates to:
  /// **'{count} tugas melewati deadline. Ketuk untuk melihat daftarnya.'**
  String overdueDigestBody(int count);

  /// No description provided for @overdueReminderToggle.
  ///
  /// In id, this message translates to:
  /// **'Satu notifikasi per hari pukul 09.00'**
  String get overdueReminderToggle;

  /// No description provided for @morningSummaryNotificationTitle.
  ///
  /// In id, this message translates to:
  /// **'Ringkasan pagi'**
  String get morningSummaryNotificationTitle;

  /// No description provided for @morningSummaryMostUrgent.
  ///
  /// In id, this message translates to:
  /// **'Paling mendesak: {title} (deadline {time})'**
  String morningSummaryMostUrgent(String title, String time);

  /// No description provided for @summaryMorningToggle.
  ///
  /// In id, this message translates to:
  /// **'Dikirim pukul 07.00'**
  String get summaryMorningToggle;

  /// No description provided for @eveningSummaryTitle.
  ///
  /// In id, this message translates to:
  /// **'Penutup malam'**
  String get eveningSummaryTitle;

  /// No description provided for @eveningSummaryBody.
  ///
  /// In id, this message translates to:
  /// **'Ada {count} tugas besok. Mau cek sekarang?'**
  String eveningSummaryBody(int count);

  /// No description provided for @summaryEveningToggle.
  ///
  /// In id, this message translates to:
  /// **'Dikirim pukul 20.30 bila ada tugas besok'**
  String get summaryEveningToggle;

  /// No description provided for @weeklySummaryTitle.
  ///
  /// In id, this message translates to:
  /// **'Ringkasan minggu'**
  String get weeklySummaryTitle;

  /// No description provided for @weeklySummaryOnTime.
  ///
  /// In id, this message translates to:
  /// **'{count} tugas selesai tepat waktu minggu ini.'**
  String weeklySummaryOnTime(int count);

  /// No description provided for @weeklySummaryBusiest.
  ///
  /// In id, this message translates to:
  /// **'Matkul terpadat minggu depan: {name} ({count} tugas).'**
  String weeklySummaryBusiest(String name, int count);

  /// No description provided for @weeklySummaryBackup.
  ///
  /// In id, this message translates to:
  /// **'Cadangan terakhir {days} hari lalu.'**
  String weeklySummaryBackup(int days);

  /// No description provided for @summaryWeeklyToggle.
  ///
  /// In id, this message translates to:
  /// **'Minggu malam pukul 20.30'**
  String get summaryWeeklyToggle;

  /// No description provided for @tagsLabel.
  ///
  /// In id, this message translates to:
  /// **'Tag'**
  String get tagsLabel;

  /// No description provided for @tagsHint.
  ///
  /// In id, this message translates to:
  /// **'Pisahkan dengan koma, misalnya revisi, kelompok'**
  String get tagsHint;

  /// No description provided for @editTagsTitle.
  ///
  /// In id, this message translates to:
  /// **'Ubah tag'**
  String get editTagsTitle;

  /// No description provided for @sectionPinned.
  ///
  /// In id, this message translates to:
  /// **'Disematkan'**
  String get sectionPinned;

  /// No description provided for @pinTaskLabel.
  ///
  /// In id, this message translates to:
  /// **'Sematkan di atas layar Hari Ini'**
  String get pinTaskLabel;

  /// No description provided for @duplicateTask.
  ///
  /// In id, this message translates to:
  /// **'Duplikat tugas'**
  String get duplicateTask;

  /// No description provided for @duplicatedToast.
  ///
  /// In id, this message translates to:
  /// **'Salinan tugas dibuat'**
  String get duplicatedToast;

  /// No description provided for @taskTemplatesTitle.
  ///
  /// In id, this message translates to:
  /// **'Templat Tugas'**
  String get taskTemplatesTitle;

  /// No description provided for @emptyTemplates.
  ///
  /// In id, this message translates to:
  /// **'Belum ada templat. Buka detail tugas lalu pilih Simpan sebagai templat.'**
  String get emptyTemplates;

  /// No description provided for @templateSummary.
  ///
  /// In id, this message translates to:
  /// **'{subtasks} subtugas, estimasi {minutes} menit'**
  String templateSummary(int subtasks, int minutes);

  /// No description provided for @templateSubtaskCount.
  ///
  /// In id, this message translates to:
  /// **'{count} subtugas'**
  String templateSubtaskCount(int count);

  /// No description provided for @saveAsTemplate.
  ///
  /// In id, this message translates to:
  /// **'Simpan sebagai templat'**
  String get saveAsTemplate;

  /// No description provided for @templateNameLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama templat'**
  String get templateNameLabel;

  /// No description provided for @templateUsedToast.
  ///
  /// In id, this message translates to:
  /// **'Tugas baru dibuat dari templat'**
  String get templateUsedToast;

  /// No description provided for @templateSavedToast.
  ///
  /// In id, this message translates to:
  /// **'Templat disimpan'**
  String get templateSavedToast;

  /// No description provided for @attendanceProgress.
  ///
  /// In id, this message translates to:
  /// **'Hadir {attended} dari {planned} pertemuan'**
  String attendanceProgress(int attended, int planned);

  /// No description provided for @attendanceLimitNote.
  ///
  /// In id, this message translates to:
  /// **'Batas absen {percent} persen, jatah terpakai {limit}'**
  String attendanceLimitNote(int percent, int limit);

  /// No description provided for @attendanceRemaining.
  ///
  /// In id, this message translates to:
  /// **'Sisa jatah absen {count}'**
  String attendanceRemaining(int count);

  /// No description provided for @attendanceLastOne.
  ///
  /// In id, this message translates to:
  /// **'Sisa jatah absen tinggal satu. Hati-hati.'**
  String get attendanceLastOne;

  /// No description provided for @attendanceExhausted.
  ///
  /// In id, this message translates to:
  /// **'Jatah absen habis, kehadiranmu sudah di batas kampus.'**
  String get attendanceExhausted;

  /// No description provided for @totalMeetingsLabel.
  ///
  /// In id, this message translates to:
  /// **'Jumlah pertemuan rencana'**
  String get totalMeetingsLabel;

  /// No description provided for @absentLimitLabel.
  ///
  /// In id, this message translates to:
  /// **'Batas absen maksimal (persen)'**
  String get absentLimitLabel;

  /// No description provided for @excusedCountsLabel.
  ///
  /// In id, this message translates to:
  /// **'Izin dan sakit dihitung absen'**
  String get excusedCountsLabel;

  /// No description provided for @morningSummaryQuotaLast.
  ///
  /// In id, this message translates to:
  /// **'Jatah absen {name} tinggal 1, hati-hati hari ini.'**
  String morningSummaryQuotaLast(String name);

  /// No description provided for @morningSummaryQuotaOut.
  ///
  /// In id, this message translates to:
  /// **'Jatah absen {name} sudah habis.'**
  String morningSummaryQuotaOut(String name);

  /// No description provided for @chooseFocusAction.
  ///
  /// In id, this message translates to:
  /// **'Pilih fokus hari ini'**
  String get chooseFocusAction;

  /// No description provided for @pickFocusLabel.
  ///
  /// In id, this message translates to:
  /// **'Pilih tugas'**
  String get pickFocusLabel;

  /// No description provided for @focusLimitToast.
  ///
  /// In id, this message translates to:
  /// **'Fokus hari ini sudah penuh, maksimal 3 tugas'**
  String get focusLimitToast;

  /// No description provided for @focusAllDoneMsg.
  ///
  /// In id, this message translates to:
  /// **'Semua tugas fokus hari ini selesai.'**
  String get focusAllDoneMsg;

  /// No description provided for @focusEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada fokus hari ini. Pilih sampai 3 tugas.'**
  String get focusEmpty;

  /// No description provided for @focusRemoveTooltip.
  ///
  /// In id, this message translates to:
  /// **'Keluarkan dari fokus'**
  String get focusRemoveTooltip;

  /// No description provided for @attendPromptTitle.
  ///
  /// In id, this message translates to:
  /// **'Isi kehadiran'**
  String get attendPromptTitle;

  /// No description provided for @attendPromptBody.
  ///
  /// In id, this message translates to:
  /// **'Kelas {name} selesai 10 menit lalu.'**
  String attendPromptBody(String name);

  /// No description provided for @attendPromptAction.
  ///
  /// In id, this message translates to:
  /// **'Isi sekarang'**
  String get attendPromptAction;

  /// No description provided for @attendPromptToggle.
  ///
  /// In id, this message translates to:
  /// **'Notifikasi Isi kehadiran'**
  String get attendPromptToggle;

  /// No description provided for @attendPromptToggleHint.
  ///
  /// In id, this message translates to:
  /// **'Muncul 10 menit setelah kelas selesai'**
  String get attendPromptToggleHint;

  /// No description provided for @continueFocusQuestion.
  ///
  /// In id, this message translates to:
  /// **'Lanjutkan {count} tugas fokus kemarin?'**
  String continueFocusQuestion(int count);

  /// No description provided for @continueFocusAction.
  ///
  /// In id, this message translates to:
  /// **'Lanjutkan'**
  String get continueFocusAction;

  /// No description provided for @eveningBringLine.
  ///
  /// In id, this message translates to:
  /// **'Besok bawa: {items}'**
  String eveningBringLine(String items);

  /// No description provided for @eveningBringMore.
  ///
  /// In id, this message translates to:
  /// **'(+{count} lagi)'**
  String eveningBringMore(Object count);

  /// No description provided for @chipEstimateHours.
  ///
  /// In id, this message translates to:
  /// **'Estimasi: {hours} jam'**
  String chipEstimateHours(int hours);

  /// No description provided for @chipSubmitLms.
  ///
  /// In id, this message translates to:
  /// **'Kumpul lewat LMS'**
  String get chipSubmitLms;

  /// No description provided for @chipSubmitEmail.
  ///
  /// In id, this message translates to:
  /// **'Kumpul lewat email'**
  String get chipSubmitEmail;

  /// No description provided for @chipSubmitPaper.
  ///
  /// In id, this message translates to:
  /// **'Kumpul dicetak'**
  String get chipSubmitPaper;

  /// No description provided for @chipFilename.
  ///
  /// In id, this message translates to:
  /// **'Cek pola: {pattern}'**
  String chipFilename(String pattern);

  /// No description provided for @chipSubtasks.
  ///
  /// In id, this message translates to:
  /// **'{count} subtugas'**
  String chipSubtasks(int count);

  /// No description provided for @chipLinks.
  ///
  /// In id, this message translates to:
  /// **'{count} tautan'**
  String chipLinks(int count);

  /// No description provided for @chipNote.
  ///
  /// In id, this message translates to:
  /// **'Catatan: {note}'**
  String chipNote(String note);

  /// No description provided for @chipPriorityConflict.
  ///
  /// In id, this message translates to:
  /// **'Prioritas campur'**
  String get chipPriorityConflict;

  /// No description provided for @micUnavailable.
  ///
  /// In id, this message translates to:
  /// **'Pengenalan suara tidak tersedia di perangkat ini.'**
  String get micUnavailable;

  /// No description provided for @micPermissionDenied.
  ///
  /// In id, this message translates to:
  /// **'Izin mikrofon diperlukan untuk Quick Add suara.'**
  String get micPermissionDenied;

  /// No description provided for @voiceListening.
  ///
  /// In id, this message translates to:
  /// **'Mendengarkan...'**
  String get voiceListening;

  /// No description provided for @appVersionLabel.
  ///
  /// In id, this message translates to:
  /// **'Versi aplikasi'**
  String get appVersionLabel;

  /// No description provided for @accentColor.
  ///
  /// In id, this message translates to:
  /// **'Warna aksen'**
  String get accentColor;

  /// No description provided for @fontSize.
  ///
  /// In id, this message translates to:
  /// **'Ukuran font'**
  String get fontSize;

  /// No description provided for @fontSmall.
  ///
  /// In id, this message translates to:
  /// **'Kecil'**
  String get fontSmall;

  /// No description provided for @fontNormal.
  ///
  /// In id, this message translates to:
  /// **'Normal'**
  String get fontNormal;

  /// No description provided for @fontLarge.
  ///
  /// In id, this message translates to:
  /// **'Besar'**
  String get fontLarge;

  /// No description provided for @fontXlarge.
  ///
  /// In id, this message translates to:
  /// **'Sangat besar'**
  String get fontXlarge;

  /// No description provided for @colorDefault.
  ///
  /// In id, this message translates to:
  /// **'Bawaan'**
  String get colorDefault;

  /// No description provided for @previewLight.
  ///
  /// In id, this message translates to:
  /// **'Terang'**
  String get previewLight;

  /// No description provided for @previewDark.
  ///
  /// In id, this message translates to:
  /// **'Gelap'**
  String get previewDark;

  /// No description provided for @presetMidnight.
  ///
  /// In id, this message translates to:
  /// **'Tengah malam'**
  String get presetMidnight;

  /// No description provided for @presetSunset.
  ///
  /// In id, this message translates to:
  /// **'Senja'**
  String get presetSunset;

  /// No description provided for @presetForest.
  ///
  /// In id, this message translates to:
  /// **'Hutan'**
  String get presetForest;

  /// No description provided for @semesterTitle.
  ///
  /// In id, this message translates to:
  /// **'Semester'**
  String get semesterTitle;

  /// No description provided for @semesterActiveLabel.
  ///
  /// In id, this message translates to:
  /// **'Semester Aktif'**
  String get semesterActiveLabel;

  /// No description provided for @semesterOtherLabel.
  ///
  /// In id, this message translates to:
  /// **'Semester Lain'**
  String get semesterOtherLabel;

  /// No description provided for @courseCount.
  ///
  /// In id, this message translates to:
  /// **'{count} mata kuliah'**
  String courseCount(int count);

  /// No description provided for @subjectCount.
  ///
  /// In id, this message translates to:
  /// **'{count} mata pelajaran'**
  String subjectCount(int count);

  /// No description provided for @openTasksCount.
  ///
  /// In id, this message translates to:
  /// **'{count} tugas'**
  String openTasksCount(int count);

  /// No description provided for @tasksDoneOf.
  ///
  /// In id, this message translates to:
  /// **'{done} dari {total} tugas selesai'**
  String tasksDoneOf(int done, int total);

  /// No description provided for @semesterOverdue.
  ///
  /// In id, this message translates to:
  /// **'{count} terlambat'**
  String semesterOverdue(int count);

  /// No description provided for @manageCoursesLabel.
  ///
  /// In id, this message translates to:
  /// **'Kelola Mata Kuliah'**
  String get manageCoursesLabel;

  /// No description provided for @courseListTitle.
  ///
  /// In id, this message translates to:
  /// **'Mata Kuliah Semester Ini'**
  String get courseListTitle;

  /// No description provided for @makeActiveLabel.
  ///
  /// In id, this message translates to:
  /// **'Jadikan Aktif'**
  String get makeActiveLabel;

  /// No description provided for @noSemesterTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada semester'**
  String get noSemesterTitle;

  /// No description provided for @noSemesterBody.
  ///
  /// In id, this message translates to:
  /// **'Buat semester pertamamu untuk mengelompokkan mata kuliah.'**
  String get noSemesterBody;

  /// No description provided for @semesterCreated.
  ///
  /// In id, this message translates to:
  /// **'Semester dibuat'**
  String get semesterCreated;

  /// No description provided for @semesterDeleted.
  ///
  /// In id, this message translates to:
  /// **'Semester dihapus'**
  String get semesterDeleted;

  /// No description provided for @semesterDeleteTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus Semester?'**
  String get semesterDeleteTitle;

  /// No description provided for @semesterDeleteBody.
  ///
  /// In id, this message translates to:
  /// **'Semua kategori di semester ini dihapus beserta jadwal, catatan, nilai dan absensinya. Tugasnya pindah ke Kotak Masuk. Tindakan ini tidak bisa dibatalkan.'**
  String get semesterDeleteBody;

  /// No description provided for @editSemesterLabel.
  ///
  /// In id, this message translates to:
  /// **'Ubah nama semester'**
  String get editSemesterLabel;

  /// No description provided for @clearDeadline.
  ///
  /// In id, this message translates to:
  /// **'Hapus'**
  String get clearDeadline;

  /// No description provided for @resetLabel.
  ///
  /// In id, this message translates to:
  /// **'Atur Ulang'**
  String get resetLabel;

  /// No description provided for @statusLabel.
  ///
  /// In id, this message translates to:
  /// **'Status'**
  String get statusLabel;

  /// No description provided for @pendingLabel.
  ///
  /// In id, this message translates to:
  /// **'Belum Selesai'**
  String get pendingLabel;

  /// No description provided for @doneLabel.
  ///
  /// In id, this message translates to:
  /// **'Selesai'**
  String get doneLabel;

  /// No description provided for @sortLabel.
  ///
  /// In id, this message translates to:
  /// **'Urutkan'**
  String get sortLabel;

  /// No description provided for @sortDeadlineAsc.
  ///
  /// In id, this message translates to:
  /// **'Deadline terdekat dulu'**
  String get sortDeadlineAsc;

  /// No description provided for @sortDeadlineDesc.
  ///
  /// In id, this message translates to:
  /// **'Deadline terjauh dulu'**
  String get sortDeadlineDesc;

  /// No description provided for @sortCreatedDesc.
  ///
  /// In id, this message translates to:
  /// **'Terbaru dibuat dulu'**
  String get sortCreatedDesc;

  /// No description provided for @sortPriorityHighFirst.
  ///
  /// In id, this message translates to:
  /// **'Prioritas tertinggi dulu'**
  String get sortPriorityHighFirst;

  /// No description provided for @groupByCategory.
  ///
  /// In id, this message translates to:
  /// **'Kelompokkan per kategori'**
  String get groupByCategory;

  /// No description provided for @listViewLabel.
  ///
  /// In id, this message translates to:
  /// **'Daftar'**
  String get listViewLabel;

  /// No description provided for @noFilterMatch.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada tugas yang cocok dengan filter ini.'**
  String get noFilterMatch;

  /// No description provided for @noCategoryFallback.
  ///
  /// In id, this message translates to:
  /// **'Tanpa kategori'**
  String get noCategoryFallback;

  /// No description provided for @tapToCheckUpdates.
  ///
  /// In id, this message translates to:
  /// **'Ketuk untuk memeriksa versi terbaru'**
  String get tapToCheckUpdates;

  /// No description provided for @autoUpdateCheckTitle.
  ///
  /// In id, this message translates to:
  /// **'Periksa pembaruan otomatis'**
  String get autoUpdateCheckTitle;

  /// No description provided for @autoUpdateCheckSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Sekali sehari saat membuka aplikasi; tidak mengirim data'**
  String get autoUpdateCheckSubtitle;

  /// No description provided for @updateAvailableTitle.
  ///
  /// In id, this message translates to:
  /// **'Pembaruan tersedia'**
  String get updateAvailableTitle;

  /// No description provided for @updateAvailableBody.
  ///
  /// In id, this message translates to:
  /// **'Lekas {version} sudah ada. Unduh dan pasang APK terbaru agar aplikasi selalu paling baru.'**
  String updateAvailableBody(String version);

  /// No description provided for @updateAvailableShort.
  ///
  /// In id, this message translates to:
  /// **'Pembaruan tersedia: {version}'**
  String updateAvailableShort(String version);

  /// No description provided for @updateDownload.
  ///
  /// In id, this message translates to:
  /// **'Unduh'**
  String get updateDownload;

  /// No description provided for @updateLater.
  ///
  /// In id, this message translates to:
  /// **'Nanti'**
  String get updateLater;

  /// No description provided for @appUpToDate.
  ///
  /// In id, this message translates to:
  /// **'Kamu memakai versi terbaru ({version})'**
  String appUpToDate(String version);

  /// No description provided for @updateCheckFailed.
  ///
  /// In id, this message translates to:
  /// **'Tidak bisa memeriksa pembaruan. Periksa koneksi internet.'**
  String get updateCheckFailed;

  /// No description provided for @kategoriTitle.
  ///
  /// In id, this message translates to:
  /// **'Kategori'**
  String get kategoriTitle;

  /// No description provided for @addCategory.
  ///
  /// In id, this message translates to:
  /// **'Kategori Baru'**
  String get addCategory;

  /// No description provided for @categoryNameLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama kategori'**
  String get categoryNameLabel;

  /// No description provided for @kategoriEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada kategori. Buat untuk organisasi, kepanitiaan, komunitas, atau apa pun.'**
  String get kategoriEmpty;

  /// No description provided for @uncategorizedInfo.
  ///
  /// In id, this message translates to:
  /// **'Tugas tanpa kategori tersimpan di sini'**
  String get uncategorizedInfo;

  /// No description provided for @mataKuliahTitle.
  ///
  /// In id, this message translates to:
  /// **'Mata Kuliah'**
  String get mataKuliahTitle;

  /// No description provided for @addCourse.
  ///
  /// In id, this message translates to:
  /// **'Mata Kuliah Baru'**
  String get addCourse;

  /// No description provided for @bringItemLabel.
  ///
  /// In id, this message translates to:
  /// **'Bawaan'**
  String get bringItemLabel;

  /// No description provided for @addBringItem.
  ///
  /// In id, this message translates to:
  /// **'Tambah bawaan'**
  String get addBringItem;

  /// No description provided for @editBringItem.
  ///
  /// In id, this message translates to:
  /// **'Ubah bawaan'**
  String get editBringItem;

  /// No description provided for @bringItemDeleted.
  ///
  /// In id, this message translates to:
  /// **'Bawaan dihapus'**
  String get bringItemDeleted;

  /// No description provided for @emptyBringList.
  ///
  /// In id, this message translates to:
  /// **'Belum ada bawaan untuk {name}.'**
  String emptyBringList(String name);

  /// No description provided for @broughtLabel.
  ///
  /// In id, this message translates to:
  /// **'Sudah dibawa'**
  String get broughtLabel;

  /// No description provided for @attendanceHistory.
  ///
  /// In id, this message translates to:
  /// **'Riwayat'**
  String get attendanceHistory;

  /// No description provided for @attendanceHistoryEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada catatan kehadiran.'**
  String get attendanceHistoryEmpty;

  /// No description provided for @editAttendanceRecord.
  ///
  /// In id, this message translates to:
  /// **'Ubah catatan'**
  String get editAttendanceRecord;

  /// No description provided for @deleteAttendanceRecord.
  ///
  /// In id, this message translates to:
  /// **'Hapus catatan?'**
  String get deleteAttendanceRecord;

  /// No description provided for @deleteAttendanceRecordBody.
  ///
  /// In id, this message translates to:
  /// **'Catatan kehadiran ini akan dihapus.'**
  String get deleteAttendanceRecordBody;

  /// No description provided for @attendanceRecordDeleted.
  ///
  /// In id, this message translates to:
  /// **'Catatan dihapus'**
  String get attendanceRecordDeleted;

  /// No description provided for @attendanceNoteLabel.
  ///
  /// In id, this message translates to:
  /// **'Catatan (opsional)'**
  String get attendanceNoteLabel;

  /// No description provided for @dateLabel.
  ///
  /// In id, this message translates to:
  /// **'Tanggal'**
  String get dateLabel;

  /// No description provided for @editLabel.
  ///
  /// In id, this message translates to:
  /// **'Ubah'**
  String get editLabel;

  /// No description provided for @weekdayLabel.
  ///
  /// In id, this message translates to:
  /// **'Hari'**
  String get weekdayLabel;

  /// No description provided for @classKindLabel.
  ///
  /// In id, this message translates to:
  /// **'Jenis'**
  String get classKindLabel;

  /// No description provided for @kindLecture.
  ///
  /// In id, this message translates to:
  /// **'Kuliah'**
  String get kindLecture;

  /// No description provided for @kindLab.
  ///
  /// In id, this message translates to:
  /// **'Praktikum'**
  String get kindLab;

  /// No description provided for @classScheduleHint.
  ///
  /// In id, this message translates to:
  /// **'Kuliah dan praktikum beserta jam dan ruangnya'**
  String get classScheduleHint;

  /// No description provided for @addClassSlot.
  ///
  /// In id, this message translates to:
  /// **'Tambah Jadwal'**
  String get addClassSlot;

  /// No description provided for @editClassSlot.
  ///
  /// In id, this message translates to:
  /// **'Ubah Jadwal'**
  String get editClassSlot;

  /// No description provided for @deleteClassSlot.
  ///
  /// In id, this message translates to:
  /// **'Hapus Jadwal?'**
  String get deleteClassSlot;

  /// No description provided for @deleteClassSlotBody.
  ///
  /// In id, this message translates to:
  /// **'Jadwal ini akan dihapus.'**
  String get deleteClassSlotBody;

  /// No description provided for @classTimeOrderError.
  ///
  /// In id, this message translates to:
  /// **'Jam selesai harus setelah jam mulai.'**
  String get classTimeOrderError;

  /// No description provided for @monShort.
  ///
  /// In id, this message translates to:
  /// **'Sen'**
  String get monShort;

  /// No description provided for @tueShort.
  ///
  /// In id, this message translates to:
  /// **'Sel'**
  String get tueShort;

  /// No description provided for @wedShort.
  ///
  /// In id, this message translates to:
  /// **'Rab'**
  String get wedShort;

  /// No description provided for @thuShort.
  ///
  /// In id, this message translates to:
  /// **'Kam'**
  String get thuShort;

  /// No description provided for @friShort.
  ///
  /// In id, this message translates to:
  /// **'Jum'**
  String get friShort;

  /// No description provided for @satShort.
  ///
  /// In id, this message translates to:
  /// **'Sab'**
  String get satShort;

  /// No description provided for @sunShort.
  ///
  /// In id, this message translates to:
  /// **'Min'**
  String get sunShort;

  /// No description provided for @agendaTitle.
  ///
  /// In id, this message translates to:
  /// **'Agenda'**
  String get agendaTitle;

  /// No description provided for @agendaEmpty.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada kelas atau tugas pada hari ini.'**
  String get agendaEmpty;

  /// No description provided for @seeAllTasks.
  ///
  /// In id, this message translates to:
  /// **'Lihat semua'**
  String get seeAllTasks;

  /// No description provided for @filesLabel.
  ///
  /// In id, this message translates to:
  /// **'Berkas'**
  String get filesLabel;

  /// No description provided for @filesSetupTitle.
  ///
  /// In id, this message translates to:
  /// **'Simpan berkas di penyimpanan HP'**
  String get filesSetupTitle;

  /// No description provided for @filesSetupBody.
  ///
  /// In id, this message translates to:
  /// **'Lekas menyimpan modul, catatan, soal, dan arsip di folder pada penyimpanan HP kamu, bukan di dalam aplikasi. Pilih folder untuk menyimpannya.'**
  String get filesSetupBody;

  /// No description provided for @pickFilesFolder.
  ///
  /// In id, this message translates to:
  /// **'Pilih folder'**
  String get pickFilesFolder;

  /// No description provided for @filesImportFailed.
  ///
  /// In id, this message translates to:
  /// **'Berkas tidak bisa diimpor. Pilih folder lagi atau coba berkas lain.'**
  String get filesImportFailed;

  /// No description provided for @newFolderLabel.
  ///
  /// In id, this message translates to:
  /// **'Folder baru'**
  String get newFolderLabel;

  /// No description provided for @folderNameLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama folder'**
  String get folderNameLabel;

  /// No description provided for @folderAlreadyExists.
  ///
  /// In id, this message translates to:
  /// **'Folder dengan nama itu sudah ada.'**
  String get folderAlreadyExists;

  /// No description provided for @deleteFolder.
  ///
  /// In id, this message translates to:
  /// **'Hapus folder?'**
  String get deleteFolder;

  /// No description provided for @deleteFile.
  ///
  /// In id, this message translates to:
  /// **'Hapus berkas?'**
  String get deleteFile;

  /// No description provided for @deleteFolderBody.
  ///
  /// In id, this message translates to:
  /// **'Semua isi folder akan dihapus.'**
  String get deleteFolderBody;

  /// No description provided for @filesOpenFailed.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada aplikasi di HP ini yang bisa membuka berkas ini.'**
  String get filesOpenFailed;

  /// No description provided for @renameFolder.
  ///
  /// In id, this message translates to:
  /// **'Ubah nama folder'**
  String get renameFolder;

  /// No description provided for @renameFile.
  ///
  /// In id, this message translates to:
  /// **'Ubah nama berkas'**
  String get renameFile;

  /// No description provided for @importFileLabel.
  ///
  /// In id, this message translates to:
  /// **'Impor berkas'**
  String get importFileLabel;

  /// No description provided for @filesOpenInFileManager.
  ///
  /// In id, this message translates to:
  /// **'Berkas tersimpan di penyimpanan HP; kelola bebas dengan file manager apa pun.'**
  String get filesOpenInFileManager;

  /// No description provided for @folderEmpty.
  ///
  /// In id, this message translates to:
  /// **'Folder ini kosong.'**
  String get folderEmpty;

  /// No description provided for @folderLabel.
  ///
  /// In id, this message translates to:
  /// **'Folder'**
  String get folderLabel;

  /// No description provided for @fileImported.
  ///
  /// In id, this message translates to:
  /// **'Berkas diimpor'**
  String get fileImported;

  /// No description provided for @filesSurviveDeletion.
  ///
  /// In id, this message translates to:
  /// **'Berkas tertinggal di penyimpanan HP dan tidak terhapus saat mata kuliah dihapus.'**
  String get filesSurviveDeletion;

  /// No description provided for @unableToCreateFolder.
  ///
  /// In id, this message translates to:
  /// **'Folder tidak bisa dibuat'**
  String get unableToCreateFolder;

  /// No description provided for @permissionLostFolder.
  ///
  /// In id, this message translates to:
  /// **'Akses ke folder yang dipilih hilang; pilih ulang'**
  String get permissionLostFolder;

  /// No description provided for @filesOpFailed.
  ///
  /// In id, this message translates to:
  /// **'Itu tidak berhasil'**
  String get filesOpFailed;

  /// No description provided for @colorLabel.
  ///
  /// In id, this message translates to:
  /// **'Warna'**
  String get colorLabel;

  /// No description provided for @targetGradeFieldLabel.
  ///
  /// In id, this message translates to:
  /// **'Target nilai'**
  String get targetGradeFieldLabel;

  /// No description provided for @splashTagline.
  ///
  /// In id, this message translates to:
  /// **'Tugas, beres.'**
  String get splashTagline;

  /// No description provided for @sponsorTitle.
  ///
  /// In id, this message translates to:
  /// **'Dukung Lekas'**
  String get sponsorTitle;

  /// No description provided for @sponsorCaption.
  ///
  /// In id, this message translates to:
  /// **'Lekas gratis selamanya. Kalau Lekas membantu kamu, traktir kopi untuk mendukung pengembangannya.'**
  String get sponsorCaption;

  /// No description provided for @aboutTitle.
  ///
  /// In id, this message translates to:
  /// **'Tentang'**
  String get aboutTitle;

  /// No description provided for @aboutLekas.
  ///
  /// In id, this message translates to:
  /// **'Tentang Lekas'**
  String get aboutLekas;

  /// No description provided for @aboutBody.
  ///
  /// In id, this message translates to:
  /// **'Lekas adalah aplikasi pelacak tugas gratis dan open source untuk mahasiswa. Bekerja offline, data tersimpan di ponselmu, tanpa iklan, tanpa telemetri, dan tanpa fitur berbayar.'**
  String get aboutBody;

  /// No description provided for @licenseTitle.
  ///
  /// In id, this message translates to:
  /// **'Lisensi'**
  String get licenseTitle;

  /// No description provided for @sourceCodeTitle.
  ///
  /// In id, this message translates to:
  /// **'Kode sumber'**
  String get sourceCodeTitle;

  /// No description provided for @viewOnGithub.
  ///
  /// In id, this message translates to:
  /// **'Lihat di GitHub'**
  String get viewOnGithub;

  /// No description provided for @sectionAppearance.
  ///
  /// In id, this message translates to:
  /// **'Tampilan'**
  String get sectionAppearance;

  /// No description provided for @sectionReminders.
  ///
  /// In id, this message translates to:
  /// **'Pengingat'**
  String get sectionReminders;

  /// No description provided for @sectionBackup.
  ///
  /// In id, this message translates to:
  /// **'Cadangan'**
  String get sectionBackup;

  /// No description provided for @sectionSchool.
  ///
  /// In id, this message translates to:
  /// **'Sekolah'**
  String get sectionSchool;

  /// No description provided for @themeModeSystem.
  ///
  /// In id, this message translates to:
  /// **'Ikuti sistem'**
  String get themeModeSystem;

  /// No description provided for @dark.
  ///
  /// In id, this message translates to:
  /// **'Gelap'**
  String get dark;

  /// No description provided for @light.
  ///
  /// In id, this message translates to:
  /// **'Terang'**
  String get light;

  /// No description provided for @subjectsTitle.
  ///
  /// In id, this message translates to:
  /// **'Mata Pelajaran'**
  String get subjectsTitle;

  /// No description provided for @addSubject.
  ///
  /// In id, this message translates to:
  /// **'Mata Pelajaran Baru'**
  String get addSubject;

  /// No description provided for @manageSubjectsLabel.
  ///
  /// In id, this message translates to:
  /// **'Kelola Mata Pelajaran'**
  String get manageSubjectsLabel;

  /// No description provided for @subjectListTitle.
  ///
  /// In id, this message translates to:
  /// **'Mata Pelajaran Semester Ini'**
  String get subjectListTitle;

  /// No description provided for @classYearLabel.
  ///
  /// In id, this message translates to:
  /// **'Kelas'**
  String get classYearLabel;

  /// No description provided for @classYearValue.
  ///
  /// In id, this message translates to:
  /// **'Kelas: {value}'**
  String classYearValue(String value);

  /// No description provided for @flashcardsTitle.
  ///
  /// In id, this message translates to:
  /// **'Kartu Belajar'**
  String get flashcardsTitle;

  /// No description provided for @generalDeckLabel.
  ///
  /// In id, this message translates to:
  /// **'Deck Umum'**
  String get generalDeckLabel;

  /// No description provided for @deckDueSummary.
  ///
  /// In id, this message translates to:
  /// **'{due} jatuh tempo dari {total} kartu'**
  String deckDueSummary(int due, int total);

  /// No description provided for @addFlashcard.
  ///
  /// In id, this message translates to:
  /// **'Kartu Baru'**
  String get addFlashcard;

  /// No description provided for @editFlashcard.
  ///
  /// In id, this message translates to:
  /// **'Ubah Kartu'**
  String get editFlashcard;

  /// No description provided for @flashcardFront.
  ///
  /// In id, this message translates to:
  /// **'Sisi depan'**
  String get flashcardFront;

  /// No description provided for @flashcardBack.
  ///
  /// In id, this message translates to:
  /// **'Sisi belakang'**
  String get flashcardBack;

  /// No description provided for @flashcardSave.
  ///
  /// In id, this message translates to:
  /// **'Simpan Kartu'**
  String get flashcardSave;

  /// No description provided for @deleteCardTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus kartu ini?'**
  String get deleteCardTitle;

  /// No description provided for @deleteCardBody.
  ///
  /// In id, this message translates to:
  /// **'Kartu dan progres ulasannya ikut terhapus. Tidak bisa dibatalkan.'**
  String get deleteCardBody;

  /// No description provided for @tapToFlip.
  ///
  /// In id, this message translates to:
  /// **'Ketuk kartu untuk melihat jawaban'**
  String get tapToFlip;

  /// No description provided for @gradeForgot.
  ///
  /// In id, this message translates to:
  /// **'Lupa'**
  String get gradeForgot;

  /// No description provided for @gradeHard.
  ///
  /// In id, this message translates to:
  /// **'Sulit'**
  String get gradeHard;

  /// No description provided for @gradeEasy.
  ///
  /// In id, this message translates to:
  /// **'Mudah'**
  String get gradeEasy;

  /// No description provided for @reviewDoneTitle.
  ///
  /// In id, this message translates to:
  /// **'Ulasan selesai'**
  String get reviewDoneTitle;

  /// No description provided for @reviewDoneBody.
  ///
  /// In id, this message translates to:
  /// **'{count} kartu sudah diulas.'**
  String reviewDoneBody(int count);

  /// No description provided for @reviewProgress.
  ///
  /// In id, this message translates to:
  /// **'{current} dari {total}'**
  String reviewProgress(int current, int total);

  /// No description provided for @studyStatsTitle.
  ///
  /// In id, this message translates to:
  /// **'Statistik Belajar'**
  String get studyStatsTitle;

  /// No description provided for @focusToday.
  ///
  /// In id, this message translates to:
  /// **'Fokus hari ini'**
  String get focusToday;

  /// No description provided for @focusThisWeek.
  ///
  /// In id, this message translates to:
  /// **'Fokus 7 hari'**
  String get focusThisWeek;

  /// No description provided for @minutesUnit.
  ///
  /// In id, this message translates to:
  /// **'mnt'**
  String get minutesUnit;

  /// No description provided for @tasksDoneThisWeek.
  ///
  /// In id, this message translates to:
  /// **'Tugas selesai 7 hari'**
  String get tasksDoneThisWeek;

  /// No description provided for @completionStreakLabel.
  ///
  /// In id, this message translates to:
  /// **'Hari beruntun ada tugas selesai'**
  String get completionStreakLabel;

  /// No description provided for @last14Days.
  ///
  /// In id, this message translates to:
  /// **'Fokus 14 hari terakhir'**
  String get last14Days;

  /// No description provided for @noStudyData.
  ///
  /// In id, this message translates to:
  /// **'Belum ada sesi fokus. Mulai satu dari mode Fokus di tab Hari Ini.'**
  String get noStudyData;

  /// No description provided for @focusTimerTitle.
  ///
  /// In id, this message translates to:
  /// **'Sesi Fokus'**
  String get focusTimerTitle;

  /// No description provided for @startFocus.
  ///
  /// In id, this message translates to:
  /// **'Mulai Fokus'**
  String get startFocus;

  /// No description provided for @pauseFocus.
  ///
  /// In id, this message translates to:
  /// **'Jeda'**
  String get pauseFocus;

  /// No description provided for @resumeFocus.
  ///
  /// In id, this message translates to:
  /// **'Lanjut'**
  String get resumeFocus;

  /// No description provided for @resetFocus.
  ///
  /// In id, this message translates to:
  /// **'Ulangi'**
  String get resetFocus;

  /// No description provided for @endFocusEarly.
  ///
  /// In id, this message translates to:
  /// **'Selesai Lebih Awal'**
  String get endFocusEarly;

  /// No description provided for @focusSessionSaved.
  ///
  /// In id, this message translates to:
  /// **'Sesi fokus tercatat.'**
  String get focusSessionSaved;

  /// No description provided for @focusNeedsTask.
  ///
  /// In id, this message translates to:
  /// **'Pilih satu tugas fokus dulu, baru mulai timer.'**
  String get focusNeedsTask;

  /// No description provided for @focusSessionTooShort.
  ///
  /// In id, this message translates to:
  /// **'Sesi di bawah 30 detik tidak dicatat.'**
  String get focusSessionTooShort;

  /// No description provided for @drawerSectionStudy.
  ///
  /// In id, this message translates to:
  /// **'Belajar'**
  String get drawerSectionStudy;

  /// No description provided for @reviewDeckAction.
  ///
  /// In id, this message translates to:
  /// **'Tinjau Sekarang'**
  String get reviewDeckAction;

  /// No description provided for @emptyDeckTitle.
  ///
  /// In id, this message translates to:
  /// **'Deck ini masih kosong'**
  String get emptyDeckTitle;

  /// No description provided for @emptyDeckBody.
  ///
  /// In id, this message translates to:
  /// **'Tambahkan kartu lewat tombol tambah di bawah.'**
  String get emptyDeckBody;

  /// No description provided for @emptyDecksTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada kartu'**
  String get emptyDecksTitle;

  /// No description provided for @emptyDecksBody.
  ///
  /// In id, this message translates to:
  /// **'Buat kartu untuk mata pelajaranmu dan ulas dengan pengulangan berjeda.'**
  String get emptyDecksBody;

  /// No description provided for @reviewDeck.
  ///
  /// In id, this message translates to:
  /// **'Tinjau deck'**
  String get reviewDeck;

  /// No description provided for @deckCardCount.
  ///
  /// In id, this message translates to:
  /// **'{count} kartu'**
  String deckCardCount(int count);

  /// No description provided for @gradeBookTitle.
  ///
  /// In id, this message translates to:
  /// **'Buku Nilai'**
  String get gradeBookTitle;

  /// No description provided for @raportTitle.
  ///
  /// In id, this message translates to:
  /// **'Rapor'**
  String get raportTitle;

  /// No description provided for @averageLabel.
  ///
  /// In id, this message translates to:
  /// **'Rata-rata'**
  String get averageLabel;

  /// No description provided for @kkmLabel.
  ///
  /// In id, this message translates to:
  /// **'KKM'**
  String get kkmLabel;

  /// No description provided for @kkmPassed.
  ///
  /// In id, this message translates to:
  /// **'Tuntas'**
  String get kkmPassed;

  /// No description provided for @kkmFailed.
  ///
  /// In id, this message translates to:
  /// **'Di bawah KKM'**
  String get kkmFailed;

  /// No description provided for @addScore.
  ///
  /// In id, this message translates to:
  /// **'Nilai Baru'**
  String get addScore;

  /// No description provided for @scoreLabel.
  ///
  /// In id, this message translates to:
  /// **'Label (misal: Harian 1, UTS)'**
  String get scoreLabel;

  /// No description provided for @scoreValue.
  ///
  /// In id, this message translates to:
  /// **'Nilai (0-100)'**
  String get scoreValue;

  /// No description provided for @scoreNote.
  ///
  /// In id, this message translates to:
  /// **'Catatan (opsional)'**
  String get scoreNote;

  /// No description provided for @takenAtLabel.
  ///
  /// In id, this message translates to:
  /// **'Tanggal'**
  String get takenAtLabel;

  /// No description provided for @kkmEditTitle.
  ///
  /// In id, this message translates to:
  /// **'Atur KKM'**
  String get kkmEditTitle;

  /// No description provided for @kkmInvalid.
  ///
  /// In id, this message translates to:
  /// **'KKM harus 0-100.'**
  String get kkmInvalid;

  /// No description provided for @valueInvalid.
  ///
  /// In id, this message translates to:
  /// **'Nilai harus 0-100.'**
  String get valueInvalid;

  /// No description provided for @deleteScoreTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus nilai ini?'**
  String get deleteScoreTitle;

  /// No description provided for @deleteScoreBody.
  ///
  /// In id, this message translates to:
  /// **'Nilainya ikut terhapus dari buku nilai. Tidak bisa dibatalkan.'**
  String get deleteScoreBody;

  /// No description provided for @noScoresYet.
  ///
  /// In id, this message translates to:
  /// **'Belum ada nilai. Tambah lewat tombol +.'**
  String get noScoresYet;

  /// No description provided for @raportShare.
  ///
  /// In id, this message translates to:
  /// **'Bagikan rapor'**
  String get raportShare;

  /// No description provided for @raportAverage.
  ///
  /// In id, this message translates to:
  /// **'Rata-rata semester'**
  String get raportAverage;

  /// No description provided for @raportSubjectEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada mata pelajaran di semester aktif.'**
  String get raportSubjectEmpty;

  /// No description provided for @scoresCount.
  ///
  /// In id, this message translates to:
  /// **'{count} nilai'**
  String scoresCount(int count);

  /// No description provided for @calendarIcsTitle.
  ///
  /// In id, this message translates to:
  /// **'Kalender (.ics)'**
  String get calendarIcsTitle;

  /// No description provided for @icsExportTitle.
  ///
  /// In id, this message translates to:
  /// **'Ekspor ke .ics'**
  String get icsExportTitle;

  /// No description provided for @icsExportBody.
  ///
  /// In id, this message translates to:
  /// **'Bagikan semua kelas dan tenggat sebagai file kalender yang bisa dibaca aplikasi kalender mana pun.'**
  String get icsExportBody;

  /// No description provided for @icsImportTitle.
  ///
  /// In id, this message translates to:
  /// **'Impor dari .ics'**
  String get icsImportTitle;

  /// No description provided for @icsImportBody.
  ///
  /// In id, this message translates to:
  /// **'Ubah setiap kejadian di file .ics menjadi tugas di inbox.'**
  String get icsImportBody;

  /// No description provided for @icsImportConfirm.
  ///
  /// In id, this message translates to:
  /// **'{count} kejadian akan masuk inbox sebagai tugas. Lanjutkan?'**
  String icsImportConfirm(int count);

  /// No description provided for @icsImported.
  ///
  /// In id, this message translates to:
  /// **'{count} tugas diimpor.'**
  String icsImported(int count);

  /// No description provided for @icsImportInvalid.
  ///
  /// In id, this message translates to:
  /// **'Berkas itu bukan file kalender (.ics), atau tidak berisi kejadian.'**
  String get icsImportInvalid;

  /// No description provided for @icsImportTooLarge.
  ///
  /// In id, this message translates to:
  /// **'Hanya 500 kejadian pertama yang diimpor.'**
  String get icsImportTooLarge;

  /// No description provided for @icsImportSourceHint.
  ///
  /// In id, this message translates to:
  /// **'Kejadian yang diimpor masuk ke inbox.'**
  String get icsImportSourceHint;

  /// No description provided for @icsExportFailed.
  ///
  /// In id, this message translates to:
  /// **'Berkas kalender gagal dibuat.'**
  String get icsExportFailed;

  /// No description provided for @dueCardsBanner.
  ///
  /// In id, this message translates to:
  /// **'{count} kartu jatuh tempo. Tinjau sekarang?'**
  String dueCardsBanner(int count);

  /// No description provided for @kebiasaanTitle.
  ///
  /// In id, this message translates to:
  /// **'Kebiasaan'**
  String get kebiasaanTitle;

  /// No description provided for @habitAdd.
  ///
  /// In id, this message translates to:
  /// **'Kebiasaan Baru'**
  String get habitAdd;

  /// No description provided for @habitName.
  ///
  /// In id, this message translates to:
  /// **'Nama kebiasaan'**
  String get habitName;

  /// No description provided for @habitDeleteTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus kebiasaan?'**
  String get habitDeleteTitle;

  /// No description provided for @habitDeleteBody.
  ///
  /// In id, this message translates to:
  /// **'Kebiasaan dan centangannya ikut terhapus. Tidak bisa dibatalkan.'**
  String get habitDeleteBody;

  /// No description provided for @noHabitsYet.
  ///
  /// In id, this message translates to:
  /// **'Belum ada kebiasaan. Mulai satu janji kecil untuk dirimu.'**
  String get noHabitsYet;

  /// No description provided for @habitStreakLabel.
  ///
  /// In id, this message translates to:
  /// **'hari beruntun'**
  String get habitStreakLabel;

  /// No description provided for @habitThisWeek.
  ///
  /// In id, this message translates to:
  /// **'{checked}/{total} minggu ini'**
  String habitThisWeek(int checked, int total);

  /// No description provided for @habitWeekSummary.
  ///
  /// In id, this message translates to:
  /// **'Minggu ini: {checked} dari {total} centangan'**
  String habitWeekSummary(int checked, int total);

  /// No description provided for @heatmapTitle.
  ///
  /// In id, this message translates to:
  /// **'90 hari menyelesaikan tugas'**
  String get heatmapTitle;

  /// No description provided for @heatmapLess.
  ///
  /// In id, this message translates to:
  /// **'Sedikit'**
  String get heatmapLess;

  /// No description provided for @heatmapMore.
  ///
  /// In id, this message translates to:
  /// **'Banyak'**
  String get heatmapMore;

  /// No description provided for @heatmapSummary.
  ///
  /// In id, this message translates to:
  /// **'Aktivitas 12 minggu terakhir: {count}'**
  String heatmapSummary(int count);

  /// No description provided for @exportCsv.
  ///
  /// In id, this message translates to:
  /// **'Bagikan CSV'**
  String get exportCsv;

  /// No description provided for @focusPerSubject.
  ///
  /// In id, this message translates to:
  /// **'Fokus per mata pelajaran'**
  String get focusPerSubject;

  /// No description provided for @thisWeekVsLastWeek.
  ///
  /// In id, this message translates to:
  /// **'Minggu ini vs minggu lalu'**
  String get thisWeekVsLastWeek;

  /// No description provided for @habitHistoryTitle.
  ///
  /// In id, this message translates to:
  /// **'Centangan kebiasaan, 90 hari terakhir'**
  String get habitHistoryTitle;

  /// No description provided for @csvTitle.
  ///
  /// In id, this message translates to:
  /// **'Spreadsheet (.csv)'**
  String get csvTitle;

  /// No description provided for @csvExportTitle.
  ///
  /// In id, this message translates to:
  /// **'Ekspor tugas ke CSV'**
  String get csvExportTitle;

  /// No description provided for @csvExportBody.
  ///
  /// In id, this message translates to:
  /// **'Semua tugas sebagai spreadsheet: judul, deadline, prioritas, status, ruang, bobot, dan tag.'**
  String get csvExportBody;

  /// No description provided for @csvImportTitle.
  ///
  /// In id, this message translates to:
  /// **'Impor tugas dari CSV'**
  String get csvImportTitle;

  /// No description provided for @csvImportBody.
  ///
  /// In id, this message translates to:
  /// **'Impor berkas CSV dengan kolom title; tag dipisah titik koma.'**
  String get csvImportBody;

  /// No description provided for @csvImportConfirm.
  ///
  /// In id, this message translates to:
  /// **'{count} tugas akan dibuat ({skipped} baris dilewati). Lanjutkan?'**
  String csvImportConfirm(int count, int skipped);

  /// No description provided for @csvImported.
  ///
  /// In id, this message translates to:
  /// **'{count} tugas diimpor.'**
  String csvImported(int count);

  /// No description provided for @csvImportInvalid.
  ///
  /// In id, this message translates to:
  /// **'Berkas itu bukan CSV, atau tidak punya kolom title.'**
  String get csvImportInvalid;

  /// No description provided for @csvImportTooLarge.
  ///
  /// In id, this message translates to:
  /// **'Hanya 1000 baris pertama yang diimpor.'**
  String get csvImportTooLarge;

  /// No description provided for @csvExportFailed.
  ///
  /// In id, this message translates to:
  /// **'Berkas CSV gagal dibuat.'**
  String get csvExportFailed;

  /// No description provided for @flashcardsExport.
  ///
  /// In id, this message translates to:
  /// **'Bagikan kartu sebagai CSV'**
  String get flashcardsExport;

  /// No description provided for @flashcardsImport.
  ///
  /// In id, this message translates to:
  /// **'Impor kartu dari CSV'**
  String get flashcardsImport;

  /// No description provided for @flashcardsImportConfirm.
  ///
  /// In id, this message translates to:
  /// **'{count} kartu akan ditambahkan ke deck ini. Lanjutkan?'**
  String flashcardsImportConfirm(int count);

  /// No description provided for @flashcardsImported.
  ///
  /// In id, this message translates to:
  /// **'{count} kartu diimpor.'**
  String flashcardsImported(int count);

  /// No description provided for @flashcardsImportInvalid.
  ///
  /// In id, this message translates to:
  /// **'Berkas itu bukan CSV dengan kolom front dan back.'**
  String get flashcardsImportInvalid;

  /// No description provided for @flashcardsImportCap.
  ///
  /// In id, this message translates to:
  /// **'Hanya 500 kartu pertama yang diimpor.'**
  String get flashcardsImportCap;

  /// No description provided for @saveFailed.
  ///
  /// In id, this message translates to:
  /// **'Tugas gagal disimpan. Coba lagi.'**
  String get saveFailed;

  /// No description provided for @habitReminderTitle.
  ///
  /// In id, this message translates to:
  /// **'Pengingat centang harian'**
  String get habitReminderTitle;

  /// No description provided for @habitReminderBody.
  ///
  /// In id, this message translates to:
  /// **'Jangan lupa centang kebiasaanmu hari ini.'**
  String get habitReminderBody;

  /// No description provided for @habitReminderFailed.
  ///
  /// In id, this message translates to:
  /// **'Pengingat harian gagal dijadwalkan.'**
  String get habitReminderFailed;

  /// No description provided for @weeklyGoalsTitle.
  ///
  /// In id, this message translates to:
  /// **'Target minggu ini'**
  String get weeklyGoalsTitle;

  /// No description provided for @weeklyTaskGoalLabel.
  ///
  /// In id, this message translates to:
  /// **'Tugas selesai'**
  String get weeklyTaskGoalLabel;

  /// No description provided for @weeklyFocusGoalLabel.
  ///
  /// In id, this message translates to:
  /// **'Menit fokus'**
  String get weeklyFocusGoalLabel;

  /// No description provided for @editWeeklyGoals.
  ///
  /// In id, this message translates to:
  /// **'Ubah target mingguan'**
  String get editWeeklyGoals;

  /// No description provided for @weeklyGoalHint.
  ///
  /// In id, this message translates to:
  /// **'Pasang target yang bisa kamu jaga. Nol mematikan target.'**
  String get weeklyGoalHint;

  /// No description provided for @globalSearchTitle.
  ///
  /// In id, this message translates to:
  /// **'Cari semua data'**
  String get globalSearchTitle;

  /// No description provided for @globalSearchHint.
  ///
  /// In id, this message translates to:
  /// **'Tugas, kartu, kebiasaan, mata pelajaran'**
  String get globalSearchHint;

  /// No description provided for @globalSearchNoResults.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada yang cocok dengan pencarian ini.'**
  String get globalSearchNoResults;

  /// No description provided for @globalSearchSectionTasks.
  ///
  /// In id, this message translates to:
  /// **'Tugas'**
  String get globalSearchSectionTasks;

  /// No description provided for @globalSearchSectionCards.
  ///
  /// In id, this message translates to:
  /// **'Kartu Belajar'**
  String get globalSearchSectionCards;

  /// No description provided for @globalSearchSectionHabits.
  ///
  /// In id, this message translates to:
  /// **'Kebiasaan'**
  String get globalSearchSectionHabits;

  /// No description provided for @globalSearchSectionSpaces.
  ///
  /// In id, this message translates to:
  /// **'Mata Pelajaran'**
  String get globalSearchSectionSpaces;

  /// No description provided for @dailyReviewTitle.
  ///
  /// In id, this message translates to:
  /// **'Refleksi harian'**
  String get dailyReviewTitle;

  /// No description provided for @dailyReviewCompleted.
  ///
  /// In id, this message translates to:
  /// **'{count} tugas selesai hari ini'**
  String dailyReviewCompleted(int count);

  /// No description provided for @dailyReviewOverdue.
  ///
  /// In id, this message translates to:
  /// **'{count} masih terlambat'**
  String dailyReviewOverdue(int count);

  /// No description provided for @dailyReviewFocus.
  ///
  /// In id, this message translates to:
  /// **'{count} menit fokus'**
  String dailyReviewFocus(int count);

  /// No description provided for @dailyReviewHabits.
  ///
  /// In id, this message translates to:
  /// **'{checked} dari {total} kebiasaan dicentang'**
  String dailyReviewHabits(int checked, int total);

  /// No description provided for @dailyReviewShare.
  ///
  /// In id, this message translates to:
  /// **'Bagikan refleksi hari ini'**
  String get dailyReviewShare;

  /// No description provided for @dailyReviewEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada yang tercatat hari ini.'**
  String get dailyReviewEmpty;

  /// No description provided for @estimateLabel.
  ///
  /// In id, this message translates to:
  /// **'Estimasi vs fokus'**
  String get estimateLabel;

  /// No description provided for @estimateDetail.
  ///
  /// In id, this message translates to:
  /// **'{planned} mnt direncanakan, {actual} mnt aktual'**
  String estimateDetail(int planned, int actual);

  /// No description provided for @estimateDiff.
  ///
  /// In id, this message translates to:
  /// **'{percent}% lebih lama dari estimasi'**
  String estimateDiff(int percent);

  /// No description provided for @studyStreakLabel.
  ///
  /// In id, this message translates to:
  /// **'hari belajar beruntun'**
  String get studyStreakLabel;

  /// No description provided for @breakTimerTitle.
  ///
  /// In id, this message translates to:
  /// **'Istirahat sebentar'**
  String get breakTimerTitle;

  /// No description provided for @skipBreak.
  ///
  /// In id, this message translates to:
  /// **'Lewati istirahat'**
  String get skipBreak;

  /// No description provided for @raportAttendance.
  ///
  /// In id, this message translates to:
  /// **'{attended}/{planned} hadir'**
  String raportAttendance(Object attended, Object planned);

  /// No description provided for @habitRestDay.
  ///
  /// In id, this message translates to:
  /// **'Hari libur (tekan lama)'**
  String get habitRestDay;

  /// No description provided for @flashcardReminderTitle.
  ///
  /// In id, this message translates to:
  /// **'Saatnya mengulas kartu'**
  String get flashcardReminderTitle;

  /// No description provided for @flashcardReminderBody.
  ///
  /// In id, this message translates to:
  /// **'Buka Kartu Belajar dan selesaikan yang jatuh tempo hari ini.'**
  String get flashcardReminderBody;

  /// No description provided for @flashcardReminderFailed.
  ///
  /// In id, this message translates to:
  /// **'Pengingat kartu gagal dijadwalkan.'**
  String get flashcardReminderFailed;

  /// No description provided for @timerSettings.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan timer'**
  String get timerSettings;

  /// No description provided for @workMinutes.
  ///
  /// In id, this message translates to:
  /// **'Menit fokus'**
  String get workMinutes;

  /// No description provided for @breakMinutes.
  ///
  /// In id, this message translates to:
  /// **'Menit istirahat'**
  String get breakMinutes;

  /// No description provided for @sessionLogTitle.
  ///
  /// In id, this message translates to:
  /// **'Sesi fokus'**
  String get sessionLogTitle;

  /// No description provided for @sessionLogEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada sesi fokus yang tercatat.'**
  String get sessionLogEmpty;

  /// No description provided for @sessionLogTotal.
  ///
  /// In id, this message translates to:
  /// **'Total {minutes} menit'**
  String sessionLogTotal(int minutes);

  /// No description provided for @cardTypeLabel.
  ///
  /// In id, this message translates to:
  /// **'Tipe kartu'**
  String get cardTypeLabel;

  /// No description provided for @typeQuestionAnswer.
  ///
  /// In id, this message translates to:
  /// **'Pertanyaan dan jawaban'**
  String get typeQuestionAnswer;

  /// No description provided for @typeCloze.
  ///
  /// In id, this message translates to:
  /// **'Isi titik-titik'**
  String get typeCloze;

  /// No description provided for @typeChoice.
  ///
  /// In id, this message translates to:
  /// **'Pilihan ganda'**
  String get typeChoice;

  /// No description provided for @optionsLabel.
  ///
  /// In id, this message translates to:
  /// **'Pilihan, dipisah titik koma'**
  String get optionsLabel;

  /// No description provided for @clozeHint.
  ///
  /// In id, this message translates to:
  /// **'Tulis ____ di depan kartu untuk titik-titiknya.'**
  String get clozeHint;

  /// No description provided for @choicePickPrompt.
  ///
  /// In id, this message translates to:
  /// **'Pilih jawaban yang benar'**
  String get choicePickPrompt;

  /// No description provided for @finalGradeValue.
  ///
  /// In id, this message translates to:
  /// **'Nilai akhir (0-100)'**
  String get finalGradeValue;

  /// No description provided for @transcriptTitle.
  ///
  /// In id, this message translates to:
  /// **'Transkrip nilai'**
  String get transcriptTitle;

  /// No description provided for @repeatWeekdays.
  ///
  /// In id, this message translates to:
  /// **'Pada hari tertentu'**
  String get repeatWeekdays;

  /// No description provided for @repeatWeekdaysSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Pilih hari dalam minggu saat tugas diulang'**
  String get repeatWeekdaysSubtitle;

  /// No description provided for @examPlanAction.
  ///
  /// In id, this message translates to:
  /// **'Buat rencana belajar'**
  String get examPlanAction;

  /// No description provided for @examPlanCreated.
  ///
  /// In id, this message translates to:
  /// **'{count} tugas belajar dibuat'**
  String examPlanCreated(int count);

  /// No description provided for @examPlanTask.
  ///
  /// In id, this message translates to:
  /// **'Ulas untuk {title}'**
  String examPlanTask(String title);

  /// No description provided for @batchEditTitle.
  ///
  /// In id, this message translates to:
  /// **'Ubah {count} tugas'**
  String batchEditTitle(int count);

  /// No description provided for @batchEditHint.
  ///
  /// In id, this message translates to:
  /// **'Pilih hanya yang ingin diubah. Kolom lain tetap apa adanya.'**
  String get batchEditHint;

  /// No description provided for @batchMoveToCategory.
  ///
  /// In id, this message translates to:
  /// **'Pindah ke kategori'**
  String get batchMoveToCategory;

  /// No description provided for @batchSetPriority.
  ///
  /// In id, this message translates to:
  /// **'Atur prioritas'**
  String get batchSetPriority;

  /// No description provided for @batchSetStatus.
  ///
  /// In id, this message translates to:
  /// **'Atur status'**
  String get batchSetStatus;

  /// No description provided for @batchAddTags.
  ///
  /// In id, this message translates to:
  /// **'Tambah tag'**
  String get batchAddTags;

  /// No description provided for @batchKeepValue.
  ///
  /// In id, this message translates to:
  /// **'Biarkan apa adanya'**
  String get batchKeepValue;

  /// No description provided for @batchEditMenu.
  ///
  /// In id, this message translates to:
  /// **'Ubah banyak tugas'**
  String get batchEditMenu;

  /// No description provided for @batchPickTasks.
  ///
  /// In id, this message translates to:
  /// **'Pilih tugas dulu'**
  String get batchPickTasks;

  /// No description provided for @batchNoTasks.
  ///
  /// In id, this message translates to:
  /// **'Belum ada tugas untuk diubah.'**
  String get batchNoTasks;

  /// No description provided for @typeOrder.
  ///
  /// In id, this message translates to:
  /// **'Urutan'**
  String get typeOrder;

  /// No description provided for @typePair.
  ///
  /// In id, this message translates to:
  /// **'Pasangan'**
  String get typePair;

  /// No description provided for @orderHint.
  ///
  /// In id, this message translates to:
  /// **'Tulis satu langkah per baris di kolom depan.'**
  String get orderHint;

  /// No description provided for @pairHint.
  ///
  /// In id, this message translates to:
  /// **'Tulis pertanyaan|jawaban per baris di kolom depan.'**
  String get pairHint;

  /// No description provided for @examSimulationTitle.
  ///
  /// In id, this message translates to:
  /// **'Simulasi ujian'**
  String get examSimulationTitle;

  /// No description provided for @examSimulationScore.
  ///
  /// In id, this message translates to:
  /// **'Skor: {correct} dari {total}'**
  String examSimulationScore(int correct, int total);

  /// No description provided for @retryLabel.
  ///
  /// In id, this message translates to:
  /// **'Coba lagi'**
  String get retryLabel;

  /// No description provided for @onboardHabitTitle.
  ///
  /// In id, this message translates to:
  /// **'Satu kebiasaan kecil'**
  String get onboardHabitTitle;

  /// No description provided for @onboardHabitSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Opsional. Bangun streak dari sesuatu yang kamu lakukan tiap hari.'**
  String get onboardHabitSubtitle;

  /// No description provided for @onboardHabitName.
  ///
  /// In id, this message translates to:
  /// **'Nama kebiasaan (opsional)'**
  String get onboardHabitName;

  /// No description provided for @weekPlannerTitle.
  ///
  /// In id, this message translates to:
  /// **'Rencana minggu ini'**
  String get weekPlannerTitle;

  /// No description provided for @weekPlannerPrevious.
  ///
  /// In id, this message translates to:
  /// **'Minggu sebelumnya'**
  String get weekPlannerPrevious;

  /// No description provided for @weekPlannerNext.
  ///
  /// In id, this message translates to:
  /// **'Minggu berikutnya'**
  String get weekPlannerNext;

  /// No description provided for @energyLabel.
  ///
  /// In id, this message translates to:
  /// **'Energi'**
  String get energyLabel;

  /// No description provided for @energyLight.
  ///
  /// In id, this message translates to:
  /// **'Ringan'**
  String get energyLight;

  /// No description provided for @energyMedium.
  ///
  /// In id, this message translates to:
  /// **'Sedang'**
  String get energyMedium;

  /// No description provided for @energyHeavy.
  ///
  /// In id, this message translates to:
  /// **'Berat'**
  String get energyHeavy;

  /// No description provided for @energySuggestion.
  ///
  /// In id, this message translates to:
  /// **'Cocok dikerjakan sekarang'**
  String get energySuggestion;

  /// No description provided for @scheduleConflictTitle.
  ///
  /// In id, this message translates to:
  /// **'Jadwal kelas bentrok'**
  String get scheduleConflictTitle;

  /// No description provided for @scheduleConflictBody.
  ///
  /// In id, this message translates to:
  /// **'{count} jadwal kelas bertabrakan dengan mata kuliah lain'**
  String scheduleConflictBody(int count);

  /// No description provided for @examCoverage.
  ///
  /// In id, this message translates to:
  /// **'Cakupan belajar {percent}%'**
  String examCoverage(int percent);

  /// No description provided for @taskRescheduled.
  ///
  /// In id, this message translates to:
  /// **'Dipindah ke {date}'**
  String taskRescheduled(String date);

  /// No description provided for @cardTagsLabel.
  ///
  /// In id, this message translates to:
  /// **'Tag'**
  String get cardTagsLabel;

  /// No description provided for @cardTagsHint.
  ///
  /// In id, this message translates to:
  /// **'uts, bab 1'**
  String get cardTagsHint;

  /// No description provided for @addCardImage.
  ///
  /// In id, this message translates to:
  /// **'Tambah gambar'**
  String get addCardImage;

  /// No description provided for @cardImageNone.
  ///
  /// In id, this message translates to:
  /// **'Tanpa gambar'**
  String get cardImageNone;

  /// No description provided for @cardImageReady.
  ///
  /// In id, this message translates to:
  /// **'Gambar terlampir'**
  String get cardImageReady;

  /// No description provided for @removeCardImage.
  ///
  /// In id, this message translates to:
  /// **'Hapus gambar'**
  String get removeCardImage;

  /// No description provided for @filterAll.
  ///
  /// In id, this message translates to:
  /// **'Semua'**
  String get filterAll;

  /// No description provided for @filterDue.
  ///
  /// In id, this message translates to:
  /// **'Jatuh tempo'**
  String get filterDue;

  /// No description provided for @filterForgotten.
  ///
  /// In id, this message translates to:
  /// **'Sering lupa'**
  String get filterForgotten;

  /// No description provided for @filterNotMastered.
  ///
  /// In id, this message translates to:
  /// **'Belum dikuasai'**
  String get filterNotMastered;

  /// No description provided for @filterReady.
  ///
  /// In id, this message translates to:
  /// **'Siap diuji'**
  String get filterReady;

  /// No description provided for @filterAllTags.
  ///
  /// In id, this message translates to:
  /// **'Semua tag'**
  String get filterAllTags;

  /// No description provided for @filterByTag.
  ///
  /// In id, this message translates to:
  /// **'Filter menurut tag'**
  String get filterByTag;

  /// No description provided for @simulationHistoryTitle.
  ///
  /// In id, this message translates to:
  /// **'Riwayat simulasi'**
  String get simulationHistoryTitle;

  /// No description provided for @simulationHistoryEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada simulasi selesai'**
  String get simulationHistoryEmpty;

  /// No description provided for @simulationEntry.
  ///
  /// In id, this message translates to:
  /// **'{correct} dari {total} benar'**
  String simulationEntry(int correct, int total);

  /// No description provided for @masteryReportTitle.
  ///
  /// In id, this message translates to:
  /// **'Penguasaan kartu'**
  String get masteryReportTitle;

  /// No description provided for @masteryMastered.
  ///
  /// In id, this message translates to:
  /// **'Dikuasai'**
  String get masteryMastered;

  /// No description provided for @masteryLearning.
  ///
  /// In id, this message translates to:
  /// **'Sedang dipelajari'**
  String get masteryLearning;

  /// No description provided for @masteryReview.
  ///
  /// In id, this message translates to:
  /// **'Perlu ulang'**
  String get masteryReview;

  /// No description provided for @masteryNextReview.
  ///
  /// In id, this message translates to:
  /// **'Sesi berikutnya: fokus kartu yang perlu diulang'**
  String get masteryNextReview;

  /// No description provided for @masteryNextLearning.
  ///
  /// In id, this message translates to:
  /// **'Sesi berikutnya: kuatkan kartu yang masih dipelajari'**
  String get masteryNextLearning;

  /// No description provided for @masteryNextMaintain.
  ///
  /// In id, this message translates to:
  /// **'Sesi berikutnya: pertahankan kartu yang dikuasai'**
  String get masteryNextMaintain;

  /// No description provided for @gpaTargetTitle.
  ///
  /// In id, this message translates to:
  /// **'Target IPK'**
  String get gpaTargetTitle;

  /// No description provided for @gpaTargetLabel.
  ///
  /// In id, this message translates to:
  /// **'Target IPK (0,0 - 4,0)'**
  String get gpaTargetLabel;

  /// No description provided for @gpaProjectionTitle.
  ///
  /// In id, this message translates to:
  /// **'Proyeksi IPK'**
  String get gpaProjectionTitle;

  /// No description provided for @gpaProjectionValue.
  ///
  /// In id, this message translates to:
  /// **'{current} dari {target}'**
  String gpaProjectionValue(String current, String target);

  /// No description provided for @gpaTargetReached.
  ///
  /// In id, this message translates to:
  /// **'Target tercapai'**
  String get gpaTargetReached;

  /// No description provided for @gpaTargetPending.
  ///
  /// In id, this message translates to:
  /// **'Terus menuju target'**
  String get gpaTargetPending;

  /// No description provided for @promoteSemesterAction.
  ///
  /// In id, this message translates to:
  /// **'Naik kelas'**
  String get promoteSemesterAction;

  /// No description provided for @promoteNextYear.
  ///
  /// In id, this message translates to:
  /// **'Tahun depan'**
  String get promoteNextYear;

  /// No description provided for @promoteSemesterBody.
  ///
  /// In id, this message translates to:
  /// **'Menyalin mata pelajaran {name} ke semester baru. Nilai dan tugas lama tetap tersimpan.'**
  String promoteSemesterBody(String name);

  /// No description provided for @promoteSemesterCreated.
  ///
  /// In id, this message translates to:
  /// **'{count} mata pelajaran disalin'**
  String promoteSemesterCreated(int count);

  /// No description provided for @confirmLabel.
  ///
  /// In id, this message translates to:
  /// **'Konfirmasi'**
  String get confirmLabel;

  /// No description provided for @batchEditApplied.
  ///
  /// In id, this message translates to:
  /// **'{count} tugas diperbarui'**
  String batchEditApplied(int count);

  /// No description provided for @studyPackageExport.
  ///
  /// In id, this message translates to:
  /// **'Ekspor paket belajar'**
  String get studyPackageExport;

  /// No description provided for @studyPackageHint.
  ///
  /// In id, this message translates to:
  /// **'Bagikan tugas, kartu, nilai dan riwayat ulasan dalam satu file'**
  String get studyPackageHint;

  /// No description provided for @healthTitle.
  ///
  /// In id, this message translates to:
  /// **'Kesehatan sistem'**
  String get healthTitle;

  /// No description provided for @healthRefresh.
  ///
  /// In id, this message translates to:
  /// **'Segarkan'**
  String get healthRefresh;

  /// No description provided for @healthSchema.
  ///
  /// In id, this message translates to:
  /// **'Skema database'**
  String get healthSchema;

  /// No description provided for @healthIndexes.
  ///
  /// In id, this message translates to:
  /// **'Indeks sekunder'**
  String get healthIndexes;

  /// No description provided for @healthBackup.
  ///
  /// In id, this message translates to:
  /// **'Cadangan terakhir'**
  String get healthBackup;

  /// No description provided for @healthNever.
  ///
  /// In id, this message translates to:
  /// **'Belum pernah'**
  String get healthNever;

  /// No description provided for @healthDaysAgo.
  ///
  /// In id, this message translates to:
  /// **'{count} hari lalu'**
  String healthDaysAgo(int count);

  /// No description provided for @healthNotifications.
  ///
  /// In id, this message translates to:
  /// **'Notifikasi'**
  String get healthNotifications;

  /// No description provided for @healthExactAlarm.
  ///
  /// In id, this message translates to:
  /// **'Alarm tepat'**
  String get healthExactAlarm;

  /// No description provided for @healthPendingRoute.
  ///
  /// In id, this message translates to:
  /// **'Rute notifikasi tertunda'**
  String get healthPendingRoute;

  /// No description provided for @healthNone.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada'**
  String get healthNone;

  /// No description provided for @healthYes.
  ///
  /// In id, this message translates to:
  /// **'Aktif'**
  String get healthYes;

  /// No description provided for @healthNo.
  ///
  /// In id, this message translates to:
  /// **'Nonaktif'**
  String get healthNo;

  /// No description provided for @healthOfflineNote.
  ///
  /// In id, this message translates to:
  /// **'Semuanya berjalan di perangkat ini. Tidak ada data yang keluar dari ponsel.'**
  String get healthOfflineNote;

  /// No description provided for @cardDeletedUndo.
  ///
  /// In id, this message translates to:
  /// **'Kartu dihapus'**
  String get cardDeletedUndo;

  /// No description provided for @habitDeletedUndo.
  ///
  /// In id, this message translates to:
  /// **'Kebiasaan dihapus'**
  String get habitDeletedUndo;

  /// No description provided for @slotDeletedUndo.
  ///
  /// In id, this message translates to:
  /// **'Jadwal kelas dihapus'**
  String get slotDeletedUndo;

  /// No description provided for @reviewLeaveTitle.
  ///
  /// In id, this message translates to:
  /// **'Keluar dari ulasan?'**
  String get reviewLeaveTitle;

  /// No description provided for @reviewLeaveBody.
  ///
  /// In id, this message translates to:
  /// **'Progres yang sudah dinilai di sesi ini akan hilang.'**
  String get reviewLeaveBody;

  /// No description provided for @leaveLabel.
  ///
  /// In id, this message translates to:
  /// **'Keluar'**
  String get leaveLabel;

  /// No description provided for @undoFailed.
  ///
  /// In id, this message translates to:
  /// **'Perubahan tidak bisa dibatalkan'**
  String get undoFailed;

  /// No description provided for @focusOngoingTitle.
  ///
  /// In id, this message translates to:
  /// **'Fokus berjalan'**
  String get focusOngoingTitle;

  /// No description provided for @focusOngoingBody.
  ///
  /// In id, this message translates to:
  /// **'Sisa {time}'**
  String focusOngoingBody(String time);

  /// No description provided for @biometricUnlock.
  ///
  /// In id, this message translates to:
  /// **'Buka dengan perangkat ini'**
  String get biometricUnlock;

  /// No description provided for @whatsNewTitle.
  ///
  /// In id, this message translates to:
  /// **'Yang baru'**
  String get whatsNewTitle;

  /// No description provided for @whatsNewHeadline.
  ///
  /// In id, this message translates to:
  /// **'Lekas makin baik'**
  String get whatsNewHeadline;

  /// No description provided for @whatsNewContinue.
  ///
  /// In id, this message translates to:
  /// **'Lanjut'**
  String get whatsNewContinue;

  /// No description provided for @whatsNewResponsive.
  ///
  /// In id, this message translates to:
  /// **'Rel samping di tablet dan foldable, bilah bawah di ponsel.'**
  String get whatsNewResponsive;

  /// No description provided for @whatsNewRestore.
  ///
  /// In id, this message translates to:
  /// **'Aplikasi terbuka lagi di tab terakhir setelah Android menutupnya.'**
  String get whatsNewRestore;

  /// No description provided for @whatsNewOngoingTimer.
  ///
  /// In id, this message translates to:
  /// **'Timer fokus menampilkan sisa waktu di notifikasi selama berjalan.'**
  String get whatsNewOngoingTimer;

  /// No description provided for @whatsNewDeviceUnlock.
  ///
  /// In id, this message translates to:
  /// **'Buka dengan sidik jari, wajah, atau kunci layar dari layar kunci.'**
  String get whatsNewDeviceUnlock;

  /// No description provided for @whatsNewShortcuts.
  ///
  /// In id, this message translates to:
  /// **'Shortcut peluncur dan tile Pengaturan Cepat membuka tambah cepat, Hari Ini, dan kartu.'**
  String get whatsNewShortcuts;

  /// No description provided for @taskStartDate.
  ///
  /// In id, this message translates to:
  /// **'Tanggal mulai'**
  String get taskStartDate;

  /// No description provided for @clearStartDate.
  ///
  /// In id, this message translates to:
  /// **'Hapus tanggal mulai'**
  String get clearStartDate;

  /// No description provided for @skipOccurrence.
  ///
  /// In id, this message translates to:
  /// **'Lewati kemunculan ini'**
  String get skipOccurrence;

  /// No description provided for @skipOccurrenceHint.
  ///
  /// In id, this message translates to:
  /// **'Pindahkan tugas berulang ke tanggal berikutnya'**
  String get skipOccurrenceHint;

  /// No description provided for @retentionTitle.
  ///
  /// In id, this message translates to:
  /// **'Retensi kartu (30 hari)'**
  String get retentionTitle;

  /// No description provided for @retentionBody.
  ///
  /// In id, this message translates to:
  /// **'{count} ulasan'**
  String retentionBody(int count);

  /// No description provided for @addExamTopic.
  ///
  /// In id, this message translates to:
  /// **'Tambah materi'**
  String get addExamTopic;

  /// No description provided for @examTopicHint.
  ///
  /// In id, this message translates to:
  /// **'Bab atau materi yang dipelajari'**
  String get examTopicHint;

  /// No description provided for @amoledMode.
  ///
  /// In id, this message translates to:
  /// **'AMOLED hitam'**
  String get amoledMode;

  /// No description provided for @amoledOn.
  ///
  /// In id, this message translates to:
  /// **'Aktif, hitam pekat'**
  String get amoledOn;

  /// No description provided for @amoledOff.
  ///
  /// In id, this message translates to:
  /// **'Nonaktif'**
  String get amoledOff;

  /// No description provided for @dailyCapacityTitle.
  ///
  /// In id, this message translates to:
  /// **'Kapasitas harian'**
  String get dailyCapacityTitle;

  /// No description provided for @dailyCapacityMinutes.
  ///
  /// In id, this message translates to:
  /// **'Menit tersedia per hari'**
  String get dailyCapacityMinutes;

  /// No description provided for @dailyCapacityRemaining.
  ///
  /// In id, this message translates to:
  /// **'Sisa {minutes} menit hari ini'**
  String dailyCapacityRemaining(int minutes);

  /// No description provided for @dailyCapacityOver.
  ///
  /// In id, this message translates to:
  /// **'Lebih {minutes} menit dari kapasitas'**
  String dailyCapacityOver(int minutes);

  /// No description provided for @typeTyped.
  ///
  /// In id, this message translates to:
  /// **'Jawaban ketik'**
  String get typeTyped;

  /// No description provided for @typedAnswerHint.
  ///
  /// In id, this message translates to:
  /// **'Ketik jawabanmu'**
  String get typedAnswerHint;

  /// No description provided for @checkAnswer.
  ///
  /// In id, this message translates to:
  /// **'Periksa'**
  String get checkAnswer;

  /// No description provided for @typedCorrect.
  ///
  /// In id, this message translates to:
  /// **'Benar'**
  String get typedCorrect;

  /// No description provided for @typedWrong.
  ///
  /// In id, this message translates to:
  /// **'Belum tepat'**
  String get typedWrong;

  /// No description provided for @answerLabel.
  ///
  /// In id, this message translates to:
  /// **'Jawaban'**
  String get answerLabel;

  /// No description provided for @cumulativeGpa.
  ///
  /// In id, this message translates to:
  /// **'IPK kumulatif {value}'**
  String cumulativeGpa(String value);

  /// No description provided for @projectionTitle.
  ///
  /// In id, this message translates to:
  /// **'Nilai yang dibutuhkan'**
  String get projectionTitle;

  /// No description provided for @projectionTargetLabel.
  ///
  /// In id, this message translates to:
  /// **'Target rata-rata'**
  String get projectionTargetLabel;

  /// No description provided for @projectionNoWeights.
  ///
  /// In id, this message translates to:
  /// **'Atur bobot komponen dulu, di halaman mata pelajaran.'**
  String get projectionNoWeights;

  /// No description provided for @projectionNoRemaining.
  ///
  /// In id, this message translates to:
  /// **'Semua komponen berbobot sudah dinilai. Rata-rata sekarang {current}.'**
  String projectionNoRemaining(String current);

  /// No description provided for @projectionImpossible.
  ///
  /// In id, this message translates to:
  /// **'Target setinggi ini tidak tercapai: bahkan 100 di sisanya masih kurang {needed}.'**
  String projectionImpossible(String needed);

  /// No description provided for @projectionSecured.
  ///
  /// In id, this message translates to:
  /// **'Target aman: bahkan nol di sisanya tetap tercapai.'**
  String get projectionSecured;

  /// No description provided for @projectionNeeded.
  ///
  /// In id, this message translates to:
  /// **'Kamu butuh {needed} pada sisa bobot {weight}%.'**
  String projectionNeeded(String needed, String weight);

  /// No description provided for @mergeDuplicatesTitle.
  ///
  /// In id, this message translates to:
  /// **'Gabungkan duplikat'**
  String get mergeDuplicatesTitle;

  /// No description provided for @mergeDuplicatesAction.
  ///
  /// In id, this message translates to:
  /// **'Gabungkan'**
  String get mergeDuplicatesAction;

  /// No description provided for @mergeDuplicatesBody.
  ///
  /// In id, this message translates to:
  /// **'Pindahkan catatan, subtugas, tag, dan file dari {count} duplikat ke tugas ini, lalu kirim ke sampah?'**
  String mergeDuplicatesBody(int count);

  /// No description provided for @mergedDuplicatesToast.
  ///
  /// In id, this message translates to:
  /// **'{count} duplikat digabungkan'**
  String mergedDuplicatesToast(int count);

  /// No description provided for @commandPaletteTitle.
  ///
  /// In id, this message translates to:
  /// **'Palet perintah'**
  String get commandPaletteTitle;

  /// No description provided for @commandPaletteHint.
  ///
  /// In id, this message translates to:
  /// **'Cari aksi dan layar'**
  String get commandPaletteHint;

  /// No description provided for @archiveSemesterAction.
  ///
  /// In id, this message translates to:
  /// **'Arsipkan semester'**
  String get archiveSemesterAction;

  /// No description provided for @restoreSemesterAction.
  ///
  /// In id, this message translates to:
  /// **'Pulihkan semester'**
  String get restoreSemesterAction;

  /// No description provided for @archivedSemestersLabel.
  ///
  /// In id, this message translates to:
  /// **'Diarsipkan'**
  String get archivedSemestersLabel;

  /// No description provided for @semesterArchivedToast.
  ///
  /// In id, this message translates to:
  /// **'{name} diarsipkan'**
  String semesterArchivedToast(String name);

  /// No description provided for @journalTitle.
  ///
  /// In id, this message translates to:
  /// **'Jurnal'**
  String get journalTitle;

  /// No description provided for @journalNote.
  ///
  /// In id, this message translates to:
  /// **'Catatan hari ini'**
  String get journalNote;

  /// No description provided for @journalNoteHint.
  ///
  /// In id, this message translates to:
  /// **'Apa yang terjadi, apa yang dipelajari, bagaimana perasaanmu'**
  String get journalNoteHint;

  /// No description provided for @journalSaved.
  ///
  /// In id, this message translates to:
  /// **'Jurnal tersimpan'**
  String get journalSaved;

  /// No description provided for @journalHistory.
  ///
  /// In id, this message translates to:
  /// **'Hari terakhir'**
  String get journalHistory;

  /// No description provided for @journalEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada catatan. Satu baris cukup.'**
  String get journalEmpty;

  /// No description provided for @moodLow.
  ///
  /// In id, this message translates to:
  /// **'Hari berat'**
  String get moodLow;

  /// No description provided for @moodBad.
  ///
  /// In id, this message translates to:
  /// **'Kurang'**
  String get moodBad;

  /// No description provided for @moodOkay.
  ///
  /// In id, this message translates to:
  /// **'Biasa'**
  String get moodOkay;

  /// No description provided for @moodGood.
  ///
  /// In id, this message translates to:
  /// **'Baik'**
  String get moodGood;

  /// No description provided for @moodGreat.
  ///
  /// In id, this message translates to:
  /// **'Luar biasa'**
  String get moodGreat;

  /// No description provided for @habitDaysLabel.
  ///
  /// In id, this message translates to:
  /// **'Hari'**
  String get habitDaysLabel;

  /// No description provided for @habitEveryDay.
  ///
  /// In id, this message translates to:
  /// **'Setiap hari'**
  String get habitEveryDay;

  /// No description provided for @habitWeeklyTarget.
  ///
  /// In id, this message translates to:
  /// **'{count} per minggu'**
  String habitWeeklyTarget(int count);

  /// No description provided for @habitWeeklyTargetLabel.
  ///
  /// In id, this message translates to:
  /// **'Target mingguan (1 sampai 7)'**
  String get habitWeeklyTargetLabel;

  /// No description provided for @markdownExport.
  ///
  /// In id, this message translates to:
  /// **'Ekspor sebagai Markdown'**
  String get markdownExport;

  /// No description provided for @markdownExportHint.
  ///
  /// In id, this message translates to:
  /// **'Bagikan tugas dan kartu sebagai dokumen yang mudah dibaca'**
  String get markdownExportHint;

  /// No description provided for @healthIntegrity.
  ///
  /// In id, this message translates to:
  /// **'Integritas data'**
  String get healthIntegrity;

  /// No description provided for @healthNotChecked.
  ///
  /// In id, this message translates to:
  /// **'Belum diperiksa'**
  String get healthNotChecked;

  /// No description provided for @healthCheck.
  ///
  /// In id, this message translates to:
  /// **'Periksa'**
  String get healthCheck;

  /// No description provided for @healthIntegrityOk.
  ///
  /// In id, this message translates to:
  /// **'Sehat: tidak ada baris yatim'**
  String get healthIntegrityOk;

  /// No description provided for @healthIntegrityIssues.
  ///
  /// In id, this message translates to:
  /// **'{count} baris yatim ditemukan'**
  String healthIntegrityIssues(int count);

  /// No description provided for @healthCrashLog.
  ///
  /// In id, this message translates to:
  /// **'Log crash'**
  String get healthCrashLog;

  /// No description provided for @highContrastMode.
  ///
  /// In id, this message translates to:
  /// **'Kontras tinggi'**
  String get highContrastMode;

  /// No description provided for @highContrastOn.
  ///
  /// In id, this message translates to:
  /// **'Aktif, tinta lebih tegas'**
  String get highContrastOn;

  /// No description provided for @highContrastOff.
  ///
  /// In id, this message translates to:
  /// **'Nonaktif'**
  String get highContrastOff;

  /// No description provided for @clozeFromSentence.
  ///
  /// In id, this message translates to:
  /// **'Buat dari kalimat'**
  String get clozeFromSentence;

  /// No description provided for @clozeSentenceLabel.
  ///
  /// In id, this message translates to:
  /// **'Kalimat'**
  String get clozeSentenceLabel;

  /// No description provided for @clozeHiddenWordLabel.
  ///
  /// In id, this message translates to:
  /// **'Kata yang disembunyikan'**
  String get clozeHiddenWordLabel;

  /// No description provided for @promotePickCourses.
  ///
  /// In id, this message translates to:
  /// **'Mata pelajaran yang disalin'**
  String get promotePickCourses;

  /// No description provided for @windDownTitle.
  ///
  /// In id, this message translates to:
  /// **'Pengingat bersiap tidur'**
  String get windDownTitle;

  /// No description provided for @windDownBody.
  ///
  /// In id, this message translates to:
  /// **'Satu nudge lembut di malam hari untuk berhenti dan tidur'**
  String get windDownBody;

  /// No description provided for @windDownTimeLabel.
  ///
  /// In id, this message translates to:
  /// **'Jam pengingat'**
  String get windDownTimeLabel;

  /// No description provided for @windDownReminderTitle.
  ///
  /// In id, this message translates to:
  /// **'Waktunya bersiap tidur'**
  String get windDownReminderTitle;

  /// No description provided for @windDownReminderBody.
  ///
  /// In id, this message translates to:
  /// **'Tutup laptop, regangkan badan, lalu tidur cukup.'**
  String get windDownReminderBody;

  /// No description provided for @encryptedBackup.
  ///
  /// In id, this message translates to:
  /// **'Cadangan terenkripsi'**
  String get encryptedBackup;

  /// No description provided for @encryptedBackupHint.
  ///
  /// In id, this message translates to:
  /// **'Simpan salinan terlindungi sandi, aman di folder cloud'**
  String get encryptedBackupHint;

  /// No description provided for @encryptedImport.
  ///
  /// In id, this message translates to:
  /// **'Pulihkan cadangan terenkripsi'**
  String get encryptedImport;

  /// No description provided for @encryptedImportHint.
  ///
  /// In id, this message translates to:
  /// **'Buka file .lekas beserta sandinya'**
  String get encryptedImportHint;

  /// No description provided for @encryptedPasswordTitle.
  ///
  /// In id, this message translates to:
  /// **'Sandi cadangan'**
  String get encryptedPasswordTitle;

  /// No description provided for @encryptedPasswordLabel.
  ///
  /// In id, this message translates to:
  /// **'Sandi'**
  String get encryptedPasswordLabel;

  /// No description provided for @encryptedPasswordConfirm.
  ///
  /// In id, this message translates to:
  /// **'Ulangi sandi'**
  String get encryptedPasswordConfirm;

  /// No description provided for @passwordMismatch.
  ///
  /// In id, this message translates to:
  /// **'Sandi tidak sama'**
  String get passwordMismatch;

  /// No description provided for @wrongPassword.
  ///
  /// In id, this message translates to:
  /// **'Sandi salah, atau file rusak'**
  String get wrongPassword;

  /// No description provided for @whatsNewSearch.
  ///
  /// In id, this message translates to:
  /// **'Pencarian menemukan kata di catatan, cepat walau ada ribuan tugas.'**
  String get whatsNewSearch;

  /// No description provided for @whatsNewJournal.
  ///
  /// In id, this message translates to:
  /// **'Jurnal harian dengan mood, catatan, dan pengingat bersiap tidur opsional.'**
  String get whatsNewJournal;

  /// No description provided for @whatsNewArchive.
  ///
  /// In id, this message translates to:
  /// **'Arsipkan semester tanpa menghapusnya, dan pulihkan kapan saja.'**
  String get whatsNewArchive;

  /// No description provided for @whatsNewHabitSchedule.
  ///
  /// In id, this message translates to:
  /// **'Kebiasaan bisa berjalan di hari tertentu dengan target mingguan.'**
  String get whatsNewHabitSchedule;

  /// No description provided for @whatsNewSecureBackup.
  ///
  /// In id, this message translates to:
  /// **'Cadangan terlindungi sandi dan salinan otomatis setiap hari.'**
  String get whatsNewSecureBackup;

  /// No description provided for @whatsNewPolish.
  ///
  /// In id, this message translates to:
  /// **'Time blocking di grid hari, rencana ujian tersebar, dan tren simulasi.'**
  String get whatsNewPolish;

  /// No description provided for @scoreCsvInvalid.
  ///
  /// In id, this message translates to:
  /// **'File itu tidak punya kolom label dan value.'**
  String get scoreCsvInvalid;

  /// No description provided for @scoresImported.
  ///
  /// In id, this message translates to:
  /// **'{count} nilai diimpor'**
  String scoresImported(int count);

  /// No description provided for @cardStats.
  ///
  /// In id, this message translates to:
  /// **'interval {days}h, {lapses} lupa'**
  String cardStats(int days, int lapses);

  /// No description provided for @moreActions.
  ///
  /// In id, this message translates to:
  /// **'Aksi lain'**
  String get moreActions;

  /// No description provided for @deckExport.
  ///
  /// In id, this message translates to:
  /// **'Ekspor deck'**
  String get deckExport;

  /// No description provided for @deckImport.
  ///
  /// In id, this message translates to:
  /// **'Impor deck'**
  String get deckImport;

  /// No description provided for @deckImported.
  ///
  /// In id, this message translates to:
  /// **'{count} kartu ditambahkan'**
  String deckImported(int count);

  /// No description provided for @deckImportInvalid.
  ///
  /// In id, this message translates to:
  /// **'File itu bukan deck Lekas'**
  String get deckImportInvalid;

  /// No description provided for @searchSettingsHint.
  ///
  /// In id, this message translates to:
  /// **'Cari pengaturan'**
  String get searchSettingsHint;

  /// No description provided for @coachToday.
  ///
  /// In id, this message translates to:
  /// **'Geser kanan untuk menyelesaikan tugas, kiri untuk menundanya. Tekan lama untuk memilih beberapa.'**
  String get coachToday;

  /// No description provided for @gotIt.
  ///
  /// In id, this message translates to:
  /// **'Mengerti'**
  String get gotIt;

  /// No description provided for @csvPickTitleColumn.
  ///
  /// In id, this message translates to:
  /// **'Kolom mana yang berisi judul tugas?'**
  String get csvPickTitleColumn;

  /// No description provided for @markdownImportTitle.
  ///
  /// In id, this message translates to:
  /// **'Impor tugas dari Markdown'**
  String get markdownImportTitle;

  /// No description provided for @markdownImportBody.
  ///
  /// In id, this message translates to:
  /// **'Baca checklist (- [ ] tugas) sebagai tugas inbox, yang selesai ikut'**
  String get markdownImportBody;

  /// No description provided for @markdownImportConfirm.
  ///
  /// In id, this message translates to:
  /// **'{count} tugas akan ditambahkan ke inbox'**
  String markdownImportConfirm(int count);

  /// No description provided for @breakOngoingTitle.
  ///
  /// In id, this message translates to:
  /// **'Istirahat berjalan'**
  String get breakOngoingTitle;

  /// No description provided for @replaceAllWarning.
  ///
  /// In id, this message translates to:
  /// **'Ini mengganti semua data saat ini dengan isi cadangan. Ekspor dulu bila ragu.'**
  String get replaceAllWarning;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
