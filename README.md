# Sistem Pakar Diagnosis Kerusakan Laptop

Aplikasi Flutter dengan forward chaining, certainty factor, dan SQLite. Berjalan offline.

## Cara cepat membuat APK

**Tanpa memasang Flutter (GitHub):** buat repository baru di github.com, unggah semua isi folder ini termasuk folder `.github`, lalu buka tab **Actions**. Setelah prosesnya bercentang hijau, unduh `sispak-laptop-apk` di bagian Artifacts.

**Jika Flutter dan Android SDK sudah terpasang:** klik dua kali `BUAT_APK.bat`.

## Menjalankan secara manual

Butuh Flutter SDK, Android Studio (Android SDK), dan HP Android dengan USB debugging atau emulator.

1. Cek instalasi:
   ```
   flutter doctor
   ```
2. Buka terminal di folder `sispak_laptop` ini, lalu buat folder Android-nya:
   ```
   flutter create --platforms=android .
   ```
   File di `lib` dan `pubspec.yaml` tidak ditimpa. Jika muncul `test/widget_test.dart`, hapus file itu.
3. Unduh paket dan jalankan tes:
   ```
   flutter pub get
   flutter test
   ```
4. Jalankan di HP atau emulator:
   ```
   flutter run
   ```
5. Buat APK:
   ```
   flutter build apk --release
   ```
   Hasilnya di `build/app/outputs/flutter-apk/app-release.apk`.

Jalankan di Android, bukan di Chrome atau Windows, karena paket `sqflite` tidak mendukung keduanya.

## Mengubah gejala, aturan, atau nilai CF

1. Ubah `lib/data/pengetahuan_awal.dart`.
2. Naikkan `versiDatabase` di `lib/data/database_helper.dart`. Tanpa ini, aplikasi yang sudah terpasang tetap memakai data lama.
3. Jalankan `flutter test`. Jika CF diubah, sesuaikan juga angka contoh di file tes dan `RANCANGAN.md`.

Daftar gejala, aturan, dan contoh hitungan ada di `RANCANGAN.md`.
