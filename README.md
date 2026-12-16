# PicRent – Aplikasi Penyewaan Kamera dan Peralatan Fotografi

PicRent merupakan aplikasi penyewaan kamera dan peralatan fotografi berbasis mobile yang dikembangkan menggunakan Flutter. Aplikasi ini dirancang untuk memudahkan pengguna dalam mencari, memilih, dan melakukan penyewaan kamera, lensa, serta layanan fotografer dan videografer secara praktis melalui satu platform digital.

## Tentang Project

PicRent dikembangkan untuk memberikan kemudahan dalam proses penyewaan peralatan fotografi dan videografi. Aplikasi ini menyediakan informasi katalog produk, detail penyewaan, proses pemesanan, pilihan pembayaran, serta riwayat transaksi pengguna.

Project ini terdiri dari aplikasi mobile berbasis Flutter dan backend berbasis PHP/Laravel yang terhubung dengan database MySQL.

## Fitur Utama

- **Autentikasi Pengguna** – Registrasi dan login pengguna.
- **Penyewaan Kamera** – Menampilkan katalog kamera dari berbagai merek.
- **Penyewaan Lensa** – Menampilkan pilihan lensa berdasarkan merek dan kategori.
- **Layanan Fotografer** – Menyediakan katalog jasa fotografer.
- **Layanan Videografer** – Menyediakan katalog jasa videografer.
- **Detail Produk** – Menampilkan informasi dan harga setiap item.
- **Pemesanan dan Checkout** – Mendukung proses pemesanan layanan penyewaan.
- **Pembayaran** – Menyediakan pilihan pembayaran QRIS dan tunai.
- **Riwayat Rental** – Menampilkan informasi transaksi penyewaan pengguna.
- **Chat Admin** – Memudahkan pengguna berkomunikasi dengan admin.
- **Dashboard Kasir/Admin** – Mendukung pengelolaan data dan transaksi penyewaan.

## Teknologi yang Digunakan

| Teknologi | Kegunaan |
|---|---|
| Flutter | Pengembangan aplikasi mobile |
| Dart | Bahasa pemrograman aplikasi |
| PHP | Pengembangan API |
| Laravel | Backend aplikasi |
| MySQL | Pengelolaan database |
| REST API | Komunikasi aplikasi dan server |
| Git & GitHub | Version control dan pengelolaan source code |

## Struktur Repository

```text
PicRent/
├── .vscode/
├── picrent-api/
│   └── Backend Laravel
├── picrent_app/
│   ├── android/
│   ├── assets/
│   ├── ios/
│   ├── lib/
│   ├── web/
│   ├── windows/
│   ├── api_booking.php
│   ├── api_riwayat_rental.php
│   ├── catalog_api.php
│   ├── kasir.php
│   ├── pubspec.yaml
│   ├── README.md
│   └── DOKUMENTASI_API.md
└── .gitignore
```

## Persyaratan Sistem

Sebelum menjalankan project, pastikan perangkat sudah memiliki:

- Flutter SDK
- Dart SDK
- PHP
- Composer
- MySQL
- Android Studio atau Visual Studio Code
- Laragon atau web server lokal lainnya

## Cara Menjalankan Aplikasi

### 1. Clone Repository

```bash
git clone https://github.com/Adindasalsa183/PicRent.git
```

### 2. Menjalankan Backend Laravel

Masuk ke direktori backend:

```bash
cd picrent-api
```

Instal dependensi:

```bash
composer install
```

Konfigurasikan file `.env` sesuai pengaturan database lokal, kemudian jalankan:

```bash
php artisan key:generate
php artisan migrate
php artisan serve
```

### 3. Menjalankan Aplikasi Flutter

Buka terminal baru dan masuk ke direktori Flutter:

```bash
cd picrent_app
```

Instal dependensi:

```bash
flutter pub get
```

Jalankan aplikasi:

```bash
flutter run
```

Pastikan konfigurasi koneksi API dan database sudah disesuaikan dengan lingkungan pengembangan lokal.

## Dokumentasi API

Dokumentasi API untuk katalog dan riwayat rental tersedia pada file:

`picrent_app/DOKUMENTASI_API.md`

Dokumentasi tersebut menjelaskan endpoint, parameter request, struktur response, dan informasi penggunaan API.

## Tujuan Pengembangan

Pengembangan PicRent bertujuan untuk:

1. Mempermudah proses penyewaan kamera dan perlengkapan fotografi.
2. Menyediakan katalog penyewaan secara digital.
3. Membantu pengelolaan data produk dan layanan.
4. Mempermudah pencatatan transaksi dan riwayat penyewaan.
5. Mengembangkan solusi digital yang praktis bagi penyedia jasa fotografi dan videografi.

## Pengembang

**Adinda Salsabila Putri**

Project Pengembangan Aplikasi – PicRent

GitHub: [Adindasalsa183](https://github.com/Adindasalsa183)

---

*PicRent – Your Creative Needs, One Rental Away.*
