# Panduan Instalasi PicRent

Dokumen ini menjelaskan gambaran umum persiapan dan menjalankan project PicRent di lingkungan pengembangan lokal. Repository PicRent terdiri dari aplikasi Flutter pada folder `picrent_app`, backend Laravel pada folder `picrent-api`, serta beberapa endpoint PHP yang digunakan aplikasi.

## 1. Struktur project

Pastikan struktur utama repository tetap seperti berikut:

```text
PicRent/
├── picrent-api/       # Backend Laravel
└── picrent_app/       # Aplikasi Flutter dan endpoint PHP
```

Jangan memindahkan atau menghapus folder project yang sudah ada hanya untuk mengikuti panduan ini.

## 2. Perangkat lunak yang diperlukan

Siapkan perangkat berikut sesuai kebutuhan project:

- Flutter SDK dan Dart SDK.
- Android Studio atau perangkat Android untuk menjalankan aplikasi.
- Visual Studio Code (opsional) sebagai editor.
- Laragon untuk menjalankan layanan lokal seperti Apache dan MySQL.
- PHP dan Composer untuk backend Laravel.
- Git untuk mengambil dan mengelola source code.

Pastikan perintah `flutter`, `dart`, `php`, `composer`, dan `git` dapat dijalankan dari terminal. Periksa instalasi Flutter dengan:

```bash
flutter doctor
```

## 3. Menyiapkan database dan layanan lokal

1. Jalankan Laragon.
2. Aktifkan Apache dan MySQL.
3. Siapkan database yang dibutuhkan aplikasi. Endpoint PHP PicRent yang didokumentasikan menggunakan nama database `db_picrent`.
4. Sesuaikan konfigurasi koneksi database pada file konfigurasi PHP dan file `.env` backend Laravel dengan pengaturan komputer masing-masing.
5. Jangan mengunggah file `.env`, password, atau kredensial database ke repository publik.

Detail database dan konfigurasi koneksi dijelaskan lebih lanjut pada `PANDUAN_DATABASE.md`.

## 4. Menyiapkan backend Laravel

Buka terminal pada folder backend:

```powershell
cd C:\laragon\www\PicRent_App\picrent-api
```

Pasang dependensi:

```bash
composer install
```

Jika project menyediakan file `.env.example` dan file `.env` belum tersedia, salin file contoh tersebut menjadi `.env`, lalu sesuaikan konfigurasi database. Setelah itu, jalankan:

```bash
php artisan key:generate
```

Jalankan migrasi hanya jika project memang menyediakan migration yang sesuai dan database sudah disiapkan:

```bash
php artisan migrate
```

Untuk menjalankan backend menggunakan server pengembangan Laravel:

```bash
php artisan serve
```

Jika project dijalankan melalui konfigurasi virtual host Laragon, gunakan alamat lokal yang sesuai dengan konfigurasi Laragon.

## 5. Menyiapkan aplikasi Flutter

Buka terminal pada folder aplikasi:

```powershell
cd C:\laragon\www\PicRent_App\picrent_app
```

Unduh dependensi Flutter:

```bash
flutter pub get
```

Pastikan emulator Android atau perangkat fisik sudah terhubung. Periksa perangkat dengan:

```bash
flutter devices
```

Jalankan aplikasi:

```bash
flutter run
```

## 6. Konfigurasi alamat API

Pastikan alamat API pada source code Flutter mengarah ke server yang benar.

- Android Emulator tidak menggunakan `localhost` komputer sebagai alamat server. Untuk mengakses server lokal komputer, alamat host umumnya menggunakan `10.0.2.2`.
- Perangkat Android fisik perlu menggunakan alamat IP lokal komputer yang satu jaringan.
- Jika menggunakan Laragon, sesuaikan path URL dengan nama folder project dan lokasi endpoint PHP.
- Pastikan Apache, MySQL, dan backend yang diperlukan sedang berjalan.

Jangan mengganti alamat API secara sembarangan sebelum memeriksa konfigurasi endpoint yang digunakan oleh masing-masing fitur.

## 7. Pemeriksaan setelah instalasi

Setelah aplikasi berhasil dijalankan, lakukan pemeriksaan dasar:

1. Aplikasi dapat dibuka tanpa error.
2. Halaman login dan registrasi dapat diakses.
3. Data katalog kamera dan lensa dapat dimuat.
4. Katalog fotografer dan videografer dapat dimuat jika endpoint dan datanya tersedia.
5. Proses pemesanan dan pembayaran dapat diuji menggunakan konfigurasi lokal.
6. Riwayat rental dan chat admin diuji sesuai layanan backend yang aktif.

## 8. Catatan

Panduan ini merupakan panduan instalasi lingkungan pengembangan. Nama file konfigurasi, alamat endpoint, port, dan perintah tambahan dapat berbeda mengikuti kondisi source code serta konfigurasi komputer. Periksa konfigurasi aktual project sebelum menjalankan perintah yang mengubah database.
