# SQS Store

Aplikasi web pengelolaan stok dan kasir untuk SQS Store. Dibuat untuk tugas mata kuliah Basis Data dan Pemrograman Lanjut.

## Fitur

- Login karyawan (password di-hash, sesi PHP, proteksi CSRF)
- Dashboard: ringkasan produk, stok menipis, batch segera atau sudah kedaluwarsa, penjualan hari ini
- Produk: cari, tambah, ubah, dan nonaktifkan produk
- Kasir: keranjang, metode bayar (Cash/QRIS), saluran (Online/Offline), kembalian
- Pembelian dari pemasok, dengan pencatatan batch dan tanggal kedaluwarsa
- Barang rusak dan kedaluwarsa: stok berkurang otomatis dan tercatat di `barang_rusak`
- Stok berkurang per batch, yang tanggal kedaluwarsanya paling dekat keluar lebih dulu (FEFO)

## Teknologi

- PHP (PDO) sebagai backend
- MySQL, database `db_sqs_store`
- HTML, CSS, dan JavaScript tanpa framework
- Apache dengan `mod_rewrite`

## Struktur Folder

```
sqs-store/
├── index.php              Pintu masuk halaman
├── .htaccess              Rewrite URL dan blokir akses langsung ke folder internal
├── backend/
│   ├── config.php         Koneksi database, sesi, fungsi bantu
│   ├── stok.php           Hitung stok layak jual dan kurangi stok per batch
│   ├── buat_admin.php     Skrip CLI untuk membuat username dan password karyawan
│   └── api/               Endpoint: auth, dashboard, produk, kategori, pemasok,
│                          penjualan, pembelian, rusak, kadaluarsa
├── frontend/
│   ├── login.html, index.html, kasir.html
│   ├── css/style.css
│   └── js/app.js
└── database/
    ├── 01_databaseSQStore.sql   Skema dan data awal
    ├── 02_pengembangan.sql      Tambahan kolom login, tabel batch_stok, view v_stok
    └── sqs-store.sql            Gabungan keduanya
```

## Cara Menjalankan

1. **Letakkan folder** `sqs-store` di folder web server (misalnya `htdocs` pada XAMPP). Pastikan `mod_rewrite` aktif dan `AllowOverride All` diizinkan agar `.htaccess` terbaca.

2. **Impor database** secara berurutan:

   ```bash
   mysql -u root < database/01_databaseSQStore.sql
   mysql -u root < database/02_pengembangan.sql
   ```

   Bisa juga lewat phpMyAdmin atau DBeaver dengan menjalankan kedua berkas itu secara berurutan.

3. **Sesuaikan koneksi** bila perlu di `backend/config.php`:

   ```php
   const DB_HOST = 'localhost', DB_NAME = 'db_sqs_store', DB_USER = 'root', DB_PASS = '';
   ```

4. **Buat akun login** untuk salah satu karyawan:

   ```bash
   php backend/buat_admin.php <id_karyawan> <username> <password>
   # contoh
   php backend/buat_admin.php 1 admin admin123
   ```

5. **Buka aplikasi** di peramban, misalnya `http://localhost/sqs-store/`, lalu login dengan akun tadi.

> Setelah mengganti password contoh, jangan memakai `admin123` di lingkungan sungguhan.

## Halaman

| URL | Fungsi |
|---|---|
| `/login` | Halaman login |
| `/` | Dashboard, produk, pembelian, dan kadaluarsa (berpindah lewat hash URL) |
| `/kasir` | Kasir penjualan |

## Endpoint API

Semua endpoint berada di `/api/<nama>` dan mengembalikan JSON. Permintaan selain GET harus menyertakan header `X-CSRF-Token` (token didapat dari `GET /api/auth` setelah login).

| Endpoint | Metode | Fungsi |
|---|---|---|
| `auth` | GET, POST | Data sesi, login (`?act=login`), logout (`?act=logout`) |
| `dashboard` | GET | Ringkasan dan peringatan |
| `produk` | GET, POST, PUT, DELETE | Kelola produk (hapus = nonaktif) |
| `kategori`, `pemasok` | GET | Data pilihan |
| `penjualan` | POST | Simpan transaksi kasir |
| `pembelian` | GET, POST | Riwayat dan input pembelian |
| `rusak` | GET, POST | Catat barang rusak |
| `kadaluarsa` | GET, POST | Daftar batch dan buang batch kedaluwarsa |

## Catatan

- Folder `backend`, `database`, dan `frontend` tidak bisa diakses langsung lewat URL (diblokir `.htaccess`).
- Produk yang "dihapus" hanya dinonaktifkan (`aktif = 0`) agar riwayat transaksi tetap utuh.
