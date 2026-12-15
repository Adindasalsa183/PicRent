# PicRent – Backend API

Direktori ini berisi proyek backend PicRent yang menggunakan Laravel sebagai framework pengembangan sisi server.

## Teknologi

- PHP 8.3
- Laravel 13
- Laravel Sanctum
- Composer
- PHPUnit

## Struktur Direktori

```text
picrent-api/
├── app/
├── bootstrap/
├── config/
├── database/
├── public/
├── resources/
├── routes/
├── storage/
├── tests/
├── artisan
├── composer.json
├── composer.lock
└── README.md
```

## Instalasi

Pastikan PHP, Composer, dan kebutuhan Laravel telah tersedia.

Jalankan:

```bash
composer install
```

Salin konfigurasi lingkungan:

```bash
cp .env.example .env
```

Buat application key:

```bash
php artisan key:generate
```

Sesuaikan konfigurasi database pada file `.env`.

Jalankan migrasi apabila konfigurasi database sudah siap:

```bash
php artisan migrate
```

Jalankan server pengembangan:

```bash
php artisan serve
```

## Pengujian

Untuk menjalankan pengujian backend:

```bash
php artisan test
```

## Catatan

Konfigurasi database, kredensial, dan informasi rahasia tidak boleh dimasukkan ke repository publik. Gunakan file `.env.example` sebagai contoh konfigurasi tanpa nilai rahasia.

