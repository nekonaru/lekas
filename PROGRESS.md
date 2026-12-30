# PROGRESS.md - Lekas

Status pembangunan terkini. Sejarah rilis lengkap ada di `CHANGELOG.md` dan
`CHANGELOG.id.md`; arsitektur di `ARCHITECTURE.md`.

Terakhir diperbarui: 29 Desember 2026

---

## Status

- Versi: **v6.10.0+62**
- Skema database: **17** (33 tabel, indeks sekunder, indeks FTS5 untuk pencarian tugas)
- `flutter analyze`: bersih
- `flutter test`: **799 tes lulus**
- CI: Build APK (analyze, test, lalu build) pada setiap push ke main dan pull request, Release pada tag `v*`

---

## Sudah ada

### Pencatatan
- [x] Quick Add dengan parser dua bahasa (deadline, mata pelajaran, prioritas, tag, subtugas, tautan, estimasi, metode pengumpulan)
- [x] Voice Quick Add
- [x] Share intake dengan pratinjau kandidat
- [x] Frase tanggal alami kedua bahasa

### Tugas dan perencanaan
- [x] Tugas, subtugas, tag, lampiran, dependensi, tugas berulang, tanggal mulai
- [x] Prioritas, energi, estimasi, bobot nilai, target pribadi
- [x] Edit massal dengan undo, gabung duplikat, template dengan placeholder
- [x] Tampilan tersimpan, filter dan pengurutan bersama
- [x] Kapasitas harian dan saran tugas berdasar energi

### Hari Ini dan fokus
- [x] Skor urgensi, bagian terlambat/hari ini/menunggu/nanti, multi select, geser selesai/tunda
- [x] Mode fokus (maksimal tiga tugas) dan timer Pomodoro berbasis jam dinding
- [x] Kebiasaan dengan jadwal pekan, target mingguan, streak, hari libur, heatmap
- [x] Jurnal harian dengan mood dan catatan, pengingat bersiap tidur

### Belajar
- [x] Kartu belajar SM-2 per deck, tipe qa/cloze/choice/order/pair/typed, tag, filter, gambar lokal
- [x] Log ulasan dan retensi 30 hari, laporan penguasaan
- [x] Simulasi ujian dengan riwayat dan tren
- [x] Statistik belajar, tujuan mingguan, streak

### Sekolah dan kuliah
- [x] Semester aktif, arsip semester, naik kelas selektif, transkrip dengan IPK kumulatif
- [x] Buku nilai SMA, rapor, target IPK, proyeksi nilai yang dibutuhkan
- [x] Kehadiran per mata kuliah, daftar bawaan, catatan pertemuan, kontak kelas

### Kalender dan kelas
- [x] Kalender bulan dengan agenda, geser tugas ke hari lain, time blocking per jam
- [x] Jadwal kelas dengan deteksi konflik, pengecualian kelas, rencana mingguan
- [x] Layout dua panel di layar lebar

### Pengingat dan native
- [x] Pengingat lokal berlapis, jam tenang, ringkasan pagi/malam/mingguan, digest terlambat
- [x] Notifikasi timer berjalan, tile Pengaturan Cepat, shortcut peluncur, deep link
- [x] Lima widget layar utama, predictive back, splash bermerek, bahasa per-aplikasi
- [x] Kunci aplikasi PIN dengan buka lewat biometrik/kunci layar perangkat

### Data
- [x] Backup JSON, merge, cadangan otomatis harian, cadangan terenkripsi sandi
- [x] Ekspor/impor ICS, CSV tugas dan nilai, Markdown, paket belajar
- [x] Pemeriksaan integritas dan log crash lokal

### Tampilan
- [x] Indonesia default dan Inggris, tema terang/gelap/sistem, AMOLED, kontras tinggi, aksen
- [x] Skala teks, reduced motion, target sentuh 48dp, label pembaca layar
- [x] Shell responsif (rail di layar lebar), restorasi tab, palet perintah, pencarian pengaturan

---

## Batasan yang diketahui

- **Build native hanya diverifikasi di CI.** Developer Mode mati di mesin
  pengembangan, jadi `flutter build apk` dan plugin bersandi native tidak bisa
  dijalankan lokal. CI adalah gerbang APK.
- **Dynamic color Material You belum dipakai.** Paket `dynamic_color` tidak
  kompatibel dengan versi Flutter ini.
- **Nama channel notifikasi berbahasa Inggris.** Nilainya kosmetik; menggantinya
  membutuhkan sinkronisasi bahasa sistem.
- **Animated list untuk sisip/hapus baris belum ada.** Animasi masuk memakai
  `FadeSlideIn` dan keluar lewat `Dismissible`; diffing daftar dari stream
  berisiko state basi dibanding manfaatnya.

---

## Verifikasi sebelum push

```bash
dart analyze
flutter test
```

Gerbang rilis: keduanya bersih dan Build APK CI hijau sebelum tag `vX.Y.Z`.

---

## Catatan keputusan yang masih berlaku

- **L10n lewat ARB.** Kunci ada di `lib/l10n/app_id.arb` (template) dan
  `app_en.arb`, lalu `flutter gen-l10n`. File `app_localizations*.dart`
  dihasilkan dan tidak diedit manual.
- **Migrasi dibatasi skema yang membuat tabelnya.** Fixture tes membuat skema
  lama yang sungguhan (2 dan 6), jadi cabang migrasi tidak bisa lolos palsu.
- **Backup lama diberi default.** Kolom non-null yang ditambahkan setelah file
  lama dibuat diisi lewat peta default di `backup_service.dart`.
- **Pengaturan perangkat tidak ikut backup.** Hash dan salt kunci aplikasi,
  serta rute notifikasi tertunda, tidak diekspor maupun diimpor.
- **Satu sumber default pengaturan.** `settings_resolver.dart` memegang default
  bernomor versi; perubahan default tidak perlu migrasi data.
- **Tanggal memakai aritmetika kalender.** Pengurangan hari memakai komponen
  tahun/bulan/hari, bukan `Duration(days:)`, agar aman di zona DST.
