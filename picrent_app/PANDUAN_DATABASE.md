# Panduan Database PicRent

Dokumen ini menjelaskan cara menyiapkan dan memeriksa database yang digunakan project PicRent. Repository memiliki backend Laravel pada folder `picrent-api` dan endpoint PHP yang berada di folder `picrent_app`.

## 1. Database yang digunakan

Endpoint PHP PicRent yang telah didokumentasikan menggunakan database bernama:

```text
db_picrent
```

Konfigurasi koneksi yang digunakan pada endpoint tersebut mengarah ke MySQL lokal. Pada source endpoint yang didokumentasikan, konfigurasi default menggunakan host `localhost`, user `root`, dan password kosong. Pengaturan ini hanya sesuai untuk lingkungan lokal tertentu; sesuaikan dengan konfigurasi MySQL milik masing-masing pengguna.

## 2. Menjalankan MySQL

1. Buka Laragon.
2. Jalankan layanan MySQL.
3. Buka phpMyAdmin atau aplikasi pengelola database yang tersedia.
4. Periksa apakah database `db_picrent` sudah tersedia.
5. Jika belum tersedia, buat database dengan nama tersebut sebelum menjalankan endpoint PHP yang membutuhkannya.

Contoh SQL untuk membuat database:

```sql
CREATE DATABASE db_picrent
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;
```

## 3. Mengatur koneksi database

### Endpoint PHP

Periksa konfigurasi koneksi database pada file PHP yang menggunakan MySQLi atau PDO. Pastikan host, username, password, dan nama database sesuai dengan pengaturan MySQL lokal.

Endpoint PHP yang telah dibahas menggunakan database `db_picrent`, termasuk endpoint katalog dan riwayat rental.

### Backend Laravel

Periksa file `.env` di folder `picrent-api`. Sesuaikan variabel koneksi database seperti `DB_HOST`, `DB_PORT`, `DB_DATABASE`, `DB_USERNAME`, dan `DB_PASSWORD` dengan konfigurasi lokal.

Jangan mengunggah `.env` yang berisi kredensial ke GitHub. Gunakan file contoh tanpa rahasia jika perlu membagikan konfigurasi.

## 4. Struktur data yang perlu diperiksa

Struktur tabel lengkap harus mengikuti file SQL, migration, atau source code database yang benar-benar digunakan oleh project. Jangan membuat tabel baru dengan nama atau kolom perkiraan karena dapat menyebabkan ketidaksesuaian dengan query aplikasi.

Untuk memeriksa struktur database:

1. Buka phpMyAdmin.
2. Pilih database `db_picrent`.
3. Periksa daftar tabel yang tersedia.
4. Pilih setiap tabel untuk melihat kolom, tipe data, primary key, dan relasinya.
5. Bandingkan struktur tersebut dengan query pada endpoint PHP dan migration Laravel.

Endpoint katalog yang telah didokumentasikan dapat membuat tabel `catalog_items` apabila tabel tersebut belum tersedia. Tabel ini menyimpan data item katalog dengan jenis item `FOTOGRAFER`, `VIDEOGRAFER`, `KAMERA`, atau `LENSA`, serta informasi seperti nama, merek, kategori, deskripsi, harga, gambar, stok, status ketersediaan, dan detail tambahan.

Endpoint riwayat rental membaca data pemesanan yang berstatus pembayaran `LUNAS`. Kolom yang dikembalikan mencakup informasi kode booking, pelanggan, item rental, tanggal rental, lokasi pengambilan, nilai transaksi, metode pembayaran, dan waktu pembayaran. Nama tabel serta seluruh relasi database tetap perlu dicocokkan dengan query aktual pada source code.

## 5. Backup dan pemulihan database

Sebelum mengubah struktur atau data:

1. Buat backup database melalui phpMyAdmin atau perintah `mysqldump`.
2. Simpan file backup di lokasi aman di luar folder source code.
3. Lakukan perubahan pada database pengembangan terlebih dahulu.
4. Uji kembali fitur aplikasi setelah perubahan.

Contoh perintah backup (sesuaikan username dan konfigurasi MySQL):

```bash
mysqldump -u root -p db_picrent > db_picrent_backup.sql
```

Jika password MySQL kosong pada lingkungan lokal, opsi `-p` dapat disesuaikan. Jangan menyimpan file backup yang berisi data pribadi atau kredensial ke repository publik.

## 6. Catatan penting

Dokumen ini belum mencantumkan daftar lengkap seluruh tabel dan relasi PicRent karena file ekspor SQL atau seluruh migration database belum disertakan saat dokumentasi disusun. Untuk melengkapi ERD dan kamus data secara akurat, gunakan struktur database aktual dari project.
