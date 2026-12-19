DROP DATABASE IF EXISTS db_sqs_store;
CREATE DATABASE db_sqs_store;
USE db_sqs_store;

SELECT DATABASE();


CREATE TABLE kategori (
  id_kategori INT AUTO_INCREMENT PRIMARY KEY,
  nama_kategori VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE produk (
  id_produk INT AUTO_INCREMENT PRIMARY KEY,
  id_kategori INT NOT NULL,
  nama_produk VARCHAR(100) NOT NULL,
  satuan VARCHAR(20) NOT NULL,
  harga_beli DECIMAL(12,2) NOT NULL,
  harga_jual DECIMAL(12,2) NOT NULL,
  stok INT NOT NULL DEFAULT 0,
  CONSTRAINT fk_produk_kategori FOREIGN KEY (id_kategori) REFERENCES kategori(id_kategori),
  CONSTRAINT chk_produk_harga CHECK (harga_jual >= harga_beli),
  CONSTRAINT chk_produk_stok CHECK (stok >= 0)
);

CREATE TABLE karyawan_toko (
  id_karyawan INT AUTO_INCREMENT PRIMARY KEY,
  nama_karyawan VARCHAR(100) NOT NULL,
  jabatan VARCHAR(30) NOT NULL
);

CREATE TABLE penjualan (
  id_penjualan INT AUTO_INCREMENT PRIMARY KEY,
  id_karyawan INT NOT NULL,
  tanggal_transaksi DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  saluran ENUM('Offline','Online') NOT NULL DEFAULT 'Offline',
  metode_bayar ENUM('Cash','QRIS') NOT NULL,
  total_harga DECIMAL(12,2) NOT NULL DEFAULT 0,
  CONSTRAINT fk_penjualan_karyawan FOREIGN KEY (id_karyawan) REFERENCES karyawan_toko(id_karyawan)
);

CREATE TABLE detail_penjualan (
  id_penjualan INT NOT NULL,
  id_produk INT NOT NULL,
  jumlah INT NOT NULL,
  harga_satuan DECIMAL(12,2) NOT NULL,
  PRIMARY KEY (id_penjualan, id_produk),
  CONSTRAINT fk_dpj_penjualan FOREIGN KEY (id_penjualan) REFERENCES penjualan(id_penjualan),
  CONSTRAINT fk_dpj_produk FOREIGN KEY (id_produk) REFERENCES produk(id_produk),
  CONSTRAINT chk_dpj_jumlah CHECK (jumlah > 0)
);

CREATE TABLE pemasok (
  id_pemasok INT AUTO_INCREMENT PRIMARY KEY,
  nama_pemasok VARCHAR(100) NOT NULL,
  alamat VARCHAR(150)
);

CREATE TABLE pembelian (
  id_pembelian INT AUTO_INCREMENT PRIMARY KEY,
  id_pemasok INT NOT NULL,
  tanggal_pembelian DATE NOT NULL,
  total_barang INT NOT NULL,
  total_harga DECIMAL(12,2) NOT NULL,
  CONSTRAINT fk_pembelian_pemasok FOREIGN KEY (id_pemasok) REFERENCES pemasok(id_pemasok)
);

CREATE TABLE detail_pembelian (
  id_pembelian INT NOT NULL,
  id_produk INT NOT NULL,
  jumlah INT NOT NULL,
  harga_beli DECIMAL(12,2) NOT NULL,
  PRIMARY KEY (id_pembelian, id_produk),
  CONSTRAINT fk_dpb_pembelian FOREIGN KEY (id_pembelian) REFERENCES pembelian(id_pembelian),
  CONSTRAINT fk_dpb_produk FOREIGN KEY (id_produk) REFERENCES produk(id_produk),
  CONSTRAINT chk_dpb_jumlah CHECK (jumlah > 0)
);

CREATE TABLE barang_rusak (
  id_barang_rusak INT AUTO_INCREMENT PRIMARY KEY,
  id_produk INT NOT NULL,
  tanggal DATE NOT NULL,
  jumlah INT NOT NULL,
  alasan ENUM('Rusak','Kadaluarsa') NOT NULL,
  CONSTRAINT fk_rusak_produk FOREIGN KEY (id_produk) REFERENCES produk(id_produk),
  CONSTRAINT chk_rusak_jumlah CHECK (jumlah > 0)
);


ALTER TABLE produk
  ADD COLUMN stok_minimum INT NOT NULL DEFAULT 10;
DESCRIBE produk;

INSERT INTO kategori (id_kategori, nama_kategori) VALUES
(1,'Sembako'),(2,'Bensin'),(3,'Mainan'),(4,'Rokok'),(5,'Makanan Instan');
SELECT * FROM kategori;


INSERT INTO produk (id_produk, id_kategori, nama_produk, satuan, harga_beli, harga_jual, stok) VALUES
(1,1,'Beras 5 kg','sak',62000,68000,40),
(2,1,'Minyak Goreng 1 L','botol',15500,17000,60),
(3,1,'Gula Pasir','kg',16000,18000,50),
(4,2,'Bensin Eceran','liter',10000,12000,120),
(5,4,'Rokok Filter 12','bungkus',24000,27000,80),
(6,3,'Mobil-mobilan','pcs',12000,20000,15),
(7,5,'Mi Instan','bungkus',2800,3500,200);
SELECT * FROM produk;

INSERT INTO karyawan_toko (id_karyawan, nama_karyawan, jabatan) VALUES
(1,'Karunia Riski','Kasir'),
(2,'Karyawan Toko','Karyawan'),
(3,'Pemilik Toko','Pemilik');
SELECT * FROM karyawan_toko;

INSERT INTO pemasok (id_pemasok, nama_pemasok, alamat) VALUES
(1,'Toko Grosir Makmur','[isi alamat]'),
(2,'Distributor Sembako Jaya','[isi alamat]');
SELECT * FROM pemasok;

INSERT INTO penjualan (id_penjualan, id_karyawan, tanggal_transaksi, saluran, metode_bayar, total_harga) VALUES
(1,1,'2026-10-01 07:15:00','Offline','Cash',102000),
(2,1,'2026-10-01 18:40:00','Offline','QRIS',87000),
(3,1,'2026-10-02 09:05:00','Online','QRIS',71000),
(4,2,'2026-10-02 20:30:00','Offline','Cash',34000),
(5,1,'2026-10-03 06:10:00','Offline','Cash',90000);
SELECT * FROM penjualan;

INSERT INTO detail_penjualan (id_penjualan, id_produk, jumlah, harga_satuan) VALUES
(1,1,1,68000),(1,2,2,17000),
(2,4,5,12000),(2,5,1,27000),
(3,3,2,18000),(3,7,10,3500),
(4,6,1,20000),(4,7,4,3500),
(5,5,2,27000),(5,4,3,12000);
SELECT * FROM detail_penjualan;

INSERT INTO pembelian (id_pembelian, id_pemasok, tanggal_pembelian, total_barang, total_harga) VALUES
(1,1,'2026-09-28',60,1860000),
(2,2,'2026-09-30',130,760000);
SELECT * FROM pembelian;

INSERT INTO detail_pembelian (id_pembelian, id_produk, jumlah, harga_beli) VALUES
(1,1,20,62000),(1,2,40,15500),
(2,7,100,2800),(2,3,30,16000);
SELECT * FROM detail_pembelian;

INSERT INTO barang_rusak (id_barang_rusak, id_produk, tanggal, jumlah, alasan) VALUES
(1,7,'2026-10-02',3,'Kadaluarsa'),
(2,6,'2026-10-03',1,'Rusak');
SELECT * FROM barang_rusak;