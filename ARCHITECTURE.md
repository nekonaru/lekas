# ARCHITECTURE.md - Lekas (Aplikasi Tugas)

## Tumpukan
Flutter 3.47 (Dart), Drift (SQLite), Riverpod, flutter_local_notifications + timezone,
home_widget, share_plus, file_picker, receive_sharing_intent, speech_to_text,
path_provider, intl, uuid, pointycastle (cadangan terenkripsi), flutter_localizations.

## Struktur folder (lib/)
- core/  tema dan token desain (`design_tokens`, `theme`), komponen bersama (task card/section, bulk bar, undo snackbar, skeleton, progress, logo, empty state), motion, date util, crash log, shell intents
- data/  database Drift (skema 17, 33 tabel), satu repository per entitas, provider Riverpod, backup service + kripto cadangan, integrity service
- domain/  aturan murni tanpa Flutter: urgensi, fokus, nilai, IPK, retensi, tipe kartu, ICS/RRULE, pencarian, templat, layout, kapasitas
- features/  satu folder per layar (home, today, calendar, study, tasks, spaces, semester, settings, onboarding, quick_add, share_intake, csv, ics, search, kebiasaan, inbox)
- l10n/  app_id.arb (template Indonesia), app_en.arb, hasil gen-l10n
- lock/  kunci aplikasi: PIN salted SHA-256, LockService, layar buka kunci
- parser/  Dart murni: normalizer, time extractor, matcher, kamus id/en
- reminders/  ReminderService, kebijakan notifikasi, jam tenang kelas, ringkasan
- voice/  pembungkus speech_to_text untuk Voice Quick Add
- main.dart  entry point, provider akar, MaterialApp, routing deep link dan shortcut

## Android (native)
- Kotlin dan Java di `android/app/src/main`: MainActivity dengan channel
  `lekas/platform`, `lekas/files` dan `lekas/biometric`, lima widget provider,
  BootReceiver, QuickAddTileService, LekasFileChannel (Storage Access Framework),
  LekasBiometricChannel (prompt kredensial perangkat), LekasWidgets.
- `android/app/src/main/res/`: string dua bahasa, layout dan info widget,
  shortcuts, locales_config, splash bermerek.

## Prinsip
- Skor dihitung saat tampil, tidak disimpan.
- Database menyimpan kunci netral, bukan teks terjemahan.
- Waktu disimpan sebagai epoch milidetik, ditampilkan lokal.
- Satu repository per entitas; layar memakai repository, batch khusus (impor, widget) memakai provider database.
- Teks tampilan lewat AppLocalizations, tidak ada literal di kode.
- Aksi massal lewat helper bersama (`bulk_actions`) dengan transaksi dan snackbar undo yang sama di semua daftar.
- Snackbar undo satu banner dalam satu waktu, ditutup Timer 5 detik.
- Kunci aplikasi menyimpan hanya hash SHA-256 ber-salt; gerbang dikunci saat kembali ke foreground.
- Migrasi dibatasi skema yang membuat tabelnya, dan fixture tes membuat skema lama yang sungguhan (2 dan 6).
- Backup lama tanpa kolom baru diberi default; kunci perangkat tidak pernah diekspor atau diimpor.
- Offline-first: hanya pemeriksaan pembaruan opsional yang memakai jaringan.

## Verifikasi
- `flutter analyze` bersih dan `flutter test` lulus penuh (799 tes).
- CI: `.github/workflows/build-apk.yml` pada setiap push ke main dan pull request (analyze, test, lalu build), `release.yml` pada tag `v*`.
- Status: v6.10.0, skema 17 (33 tabel, indeks sekunder, indeks FTS5 untuk pencarian tugas).
- Catatan: Developer Mode mati di mesin pengembangan, jadi build plugin dan APK hanya diverifikasi di CI.
