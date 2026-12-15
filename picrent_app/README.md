# PicRent – Aplikasi Penyewaan Kamera

PicRent merupakan aplikasi penyewaan perlengkapan fotografi dan videografi berbasis Flutter. Aplikasi ini dikembangkan untuk memudahkan pengguna dalam mencari dan menyewa kamera, lensa, serta layanan fotografer dan videografer.

## Teknologi yang Digunakan

- Flutter sebagai framework pengembangan aplikasi.
- Dart sebagai bahasa pemrograman.
- HTTP untuk komunikasi dengan API.
- Video Player untuk menampilkan video promosi.
- QR Flutter untuk menampilkan kode QR pembayaran.
- PHP dan Laravel sebagai teknologi backend.

## Fitur Aplikasi

1. Autentikasi pengguna.
2. Halaman utama aplikasi.
3. Katalog penyewaan kamera.
4. Katalog penyewaan lensa.
5. Layanan fotografer dan videografer.
6. Detail produk dan informasi penyewaan.
7. Proses checkout.
8. Pembayaran QRIS dan tunai.
9. Riwayat penyewaan.
10. Komunikasi dengan admin.

## Struktur Direktori

```text
picrent_app/
├── android/
├── assets/
│   ├── images/
│   └── videos/
├── ios/
├── lib/
├── linux/
├── macos/
├── test/
├── web/
├── windows/
├── api_booking.php
├── api_riwayat_rental.php
├── catalog_api.php
├── catalog_items.sql
├── kasir.php
├── pubspec.yaml
└── README.md
```

## Instalasi dan Menjalankan Aplikasi

1. Pastikan Flutter dan Dart sudah terpasang.
2. Buka terminal pada direktori `picrent_app`.
3. Jalankan perintah:

```bash
flutter pub get
```

4. Periksa perangkat yang tersedia:

```bash
flutter devices
```

5. Jalankan aplikasi:

```bash
flutter run
```

## Pengembangan

Aplikasi dikembangkan menggunakan pendekatan pemisahan halaman dan komponen agar pengembangan serta pemeliharaan kode lebih mudah dilakukan.

