# DOKUMENTASI API PICRENT

## 1. Pendahuluan

API PicRent merupakan bagian dari sistem backend yang digunakan untuk menghubungkan aplikasi Flutter dengan database MySQL. API ini menangani pertukaran data terkait katalog produk dan riwayat transaksi penyewaan.

Implementasi API menggunakan PHP dengan PDO sebagai mekanisme koneksi database.

## 2. Konfigurasi Database

API menggunakan database MySQL dengan konfigurasi berikut:

| Komponen | Konfigurasi |
|---|---|
| Host | 127.0.0.1 |
| Database | db_picrent |
| Username | root |
| Password | Kosong pada konfigurasi lokal |
| Charset | utf8mb4 |
| Zona waktu | Asia/Jakarta |

Catatan: Konfigurasi tersebut merupakan konfigurasi pengembangan lokal. Untuk penerapan produksi, kredensial database sebaiknya disimpan dalam konfigurasi lingkungan yang aman.

## 3. API Katalog

File: `catalog_api.php`

API katalog digunakan untuk mengambil data barang dan layanan yang tersedia dalam sistem PicRent.

### Jenis katalog

- KAMERA
- LENSA
- FOTOGRAFER
- VIDEOGRAFER

### Metode request

GET

### Parameter

| Parameter | Keterangan |
|---|---|
| type | Filter jenis katalog berdasarkan kategori yang diizinkan |

Jika parameter `type` tidak diberikan, API mengambil seluruh jenis katalog yang tersedia.

### Proses pengambilan data

1. Menghubungkan aplikasi dengan database MySQL.
2. Memastikan tabel `catalog_items` tersedia.
3. Memvalidasi jenis katalog.
4. Mengambil data dengan kondisi `is_available = 1` dan `stock > 0`.
5. Mengubah data JSON tambahan menjadi struktur data yang dapat digunakan aplikasi.
6. Mengirimkan hasil dalam format JSON.

### Struktur tabel katalog

| Kolom | Keterangan |
|---|---|
| id | Identitas katalog |
| item_type | Jenis barang atau layanan |
| name | Nama produk atau layanan |
| brand | Merek |
| category | Kategori |
| description | Deskripsi |
| price | Harga |
| image_url | Lokasi gambar |
| stock | Jumlah stok |
| is_available | Status ketersediaan |
| details_json | Informasi tambahan dalam JSON |

## 4. API Riwayat Rental

File: `api_riwayat_rental.php`

API ini digunakan untuk mengambil riwayat transaksi penyewaan berdasarkan identitas pelanggan.

### Metode request

GET

### Action

`history`

### Parameter request

| Parameter | Keterangan |
|---|---|
| action | Action yang digunakan, yaitu history |
| email | Alamat email pelanggan |
| phone | Nomor telepon pelanggan |

Email atau nomor telepon wajib disertakan. Apabila keduanya dikirim, pencarian menggunakan kedua identitas tersebut.

### Proses pengambilan riwayat

1. Memvalidasi metode request.
2. Memeriksa action yang dikirim.
3. Memvalidasi email apabila tersedia.
4. Menghubungkan API dengan database.
5. Mengambil transaksi dengan status pembayaran LUNAS.
6. Mengurutkan transaksi berdasarkan waktu pembayaran dan pembuatan.
7. Membatasi hasil hingga 100 transaksi.
8. Mengirimkan data transaksi dalam format JSON.

### Informasi transaksi

Data yang dikembalikan meliputi:

- Kode booking.
- Nama pelanggan.
- Nomor telepon dan email.
- Nama dan merek kamera.
- Durasi penyewaan.
- Tanggal mulai dan pengembalian.
- Informasi pengambilan.
- Subtotal, diskon, dan total.
- Metode serta status pembayaran.
- Waktu pembuatan dan pembayaran.

## 5. Format Respons JSON

Kedua API menggunakan JSON sebagai format pertukaran data.

Contoh struktur respons berhasil:

```json
{
  "success": true,
  "message": "Riwayat rental berhasil dimuat.",
  "count": 1,
  "data": []
}
```

Respons tersebut merupakan gambaran struktur data. Isi `data` bergantung pada hasil query database.

## 6. Penanganan Kesalahan

API menyediakan beberapa kode status HTTP:

| Status | Keterangan |
|---|---|
| 200 | Request berhasil |
| 204 | Preflight OPTIONS berhasil |
| 400 | Parameter atau action tidak dikenal |
| 405 | Metode request tidak didukung |
| 422 | Validasi parameter gagal |
| 500 | Terjadi kesalahan server atau database |

## 7. Kesimpulan

API katalog dan riwayat rental mendukung proses pertukaran data antara aplikasi Flutter PicRent dan database MySQL. API katalog menyediakan informasi barang serta layanan yang tersedia, sedangkan API riwayat rental digunakan untuk menampilkan transaksi pelanggan yang telah lunas.