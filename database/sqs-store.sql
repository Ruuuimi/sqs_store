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

SELECT DATE(tanggal_transaksi) AS tanggal,
       COUNT(*) AS jumlah_transaksi,
       SUM(total_harga) AS total_pendapatan
FROM penjualan
GROUP BY DATE(tanggal_transaksi)
ORDER BY tanggal;

SELECT p.nama_produk,
       SUM(d.jumlah) AS total_terjual,
       SUM(d.jumlah * d.harga_satuan) AS total_penjualan
FROM detail_penjualan d
JOIN produk p ON p.id_produk = d.id_produk
GROUP BY p.id_produk, p.nama_produk
ORDER BY total_penjualan DESC;

SELECT p.nama_produk, k.nama_kategori, p.stok, p.stok_minimum
FROM produk p
JOIN kategori k ON k.id_kategori = p.id_kategori
WHERE p.stok <= p.stok_minimum
ORDER BY p.stok;

SELECT DATE_FORMAT(tanggal_transaksi, '%Y-%m') AS bulan,
       metode_bayar,
       COUNT(*) AS jumlah_transaksi,
       SUM(total_harga) AS total_penjualan
FROM penjualan
GROUP BY DATE_FORMAT(tanggal_transaksi, '%Y-%m'), metode_bayar
ORDER BY bulan, metode_bayar;

SELECT DATE_FORMAT(s.tanggal_transaksi, '%Y-%m') AS bulan,
       SUM(d.jumlah * d.harga_satuan) AS total_penjualan,
       SUM(d.jumlah * (d.harga_satuan - p.harga_beli)) AS laba_kotor
FROM penjualan s
JOIN detail_penjualan d ON d.id_penjualan = s.id_penjualan
JOIN produk p ON p.id_produk = d.id_produk
GROUP BY DATE_FORMAT(s.tanggal_transaksi, '%Y-%m');

UPDATE produk SET harga_jual = 17500 WHERE id_produk = 2;
UPDATE produk SET stok_minimum = 20 WHERE id_produk = 6;

SELECT * FROM produk

DELETE FROM barang_rusak WHERE id_barang_rusak = 2;
SELECT * FROM barang_rusak

SELECT s.id_penjualan, s.tanggal_transaksi, k.nama_karyawan AS kasir,
       s.saluran, s.metode_bayar,
       p.nama_produk, d.jumlah, d.harga_satuan,
       d.jumlah * d.harga_satuan AS subtotal
FROM penjualan s
JOIN karyawan_toko k ON k.id_karyawan = s.id_karyawan
JOIN detail_penjualan d ON d.id_penjualan = s.id_penjualan
JOIN produk p ON p.id_produk = d.id_produk
ORDER BY s.tanggal_transaksi, s.id_penjualan;

UPDATE penjualan s
JOIN (
    SELECT id_penjualan,
           SUM(jumlah * harga_satuan) AS total
    FROM detail_penjualan
    GROUP BY id_penjualan
) d ON s.id_penjualan = d.id_penjualan
SET s.total_harga = d.total;

SELECT * FROM penjualan;

USE db_sqs_store;

ALTER TABLE karyawan_toko
  ADD COLUMN username VARCHAR(50) NULL UNIQUE,
  ADD COLUMN password_hash VARCHAR(255) NULL;

ALTER TABLE produk
  ADD COLUMN kode_produk VARCHAR(30) NULL UNIQUE AFTER id_produk,
  ADD COLUMN aktif TINYINT(1) NOT NULL DEFAULT 1;
UPDATE produk SET kode_produk = CONCAT('SQS-', LPAD(id_produk, 4, '0'));

CREATE TABLE batch_stok (
  id_batch INT AUTO_INCREMENT PRIMARY KEY,
  id_pembelian INT NULL,
  id_produk INT NOT NULL,
  jumlah_awal INT NOT NULL,
  sisa INT NOT NULL,
  tanggal_masuk DATE NOT NULL,
  tanggal_kadaluarsa DATE NOT NULL,
  CONSTRAINT fk_batch_pembelian FOREIGN KEY (id_pembelian) REFERENCES pembelian(id_pembelian),
  CONSTRAINT fk_batch_produk FOREIGN KEY (id_produk) REFERENCES produk(id_produk),
  CONSTRAINT chk_batch CHECK (jumlah_awal > 0 AND sisa >= 0 AND sisa <= jumlah_awal)
);
CREATE INDEX idx_batch_kadaluarsa ON batch_stok (tanggal_kadaluarsa);
CREATE INDEX idx_penjualan_tanggal ON penjualan (tanggal_transaksi);

INSERT INTO batch_stok (id_pembelian, id_produk, jumlah_awal, sisa, tanggal_masuk, tanggal_kadaluarsa) VALUES
(2, 7, 20, 20, CURDATE(), CURDATE() + INTERVAL 5 DAY),
(2, 7, 40, 40, CURDATE(), CURDATE() + INTERVAL 90 DAY),
(1, 2, 10, 10, CURDATE() - INTERVAL 30 DAY, CURDATE() - INTERVAL 3 DAY);

CREATE VIEW v_stok AS
SELECT p.id_produk AS id, p.kode_produk AS kode, p.nama_produk AS nama, p.id_kategori, k.nama_kategori AS kategori,
       p.satuan, p.harga_beli, p.harga_jual, p.stok_minimum, p.aktif, p.stok AS stok_total,
       p.stok - COALESCE(SUM(CASE WHEN b.tanggal_kadaluarsa < CURDATE() THEN b.sisa END), 0) AS stok,
       COALESCE(SUM(CASE WHEN b.tanggal_kadaluarsa < CURDATE() THEN b.sisa END), 0) AS stok_kadaluarsa,
       MIN(CASE WHEN b.sisa > 0 AND b.tanggal_kadaluarsa >= CURDATE() THEN b.tanggal_kadaluarsa END) AS kadaluarsa_terdekat
FROM produk p
JOIN kategori k ON k.id_kategori = p.id_kategori
LEFT JOIN batch_stok b ON b.id_produk = p.id_produk
GROUP BY p.id_produk, p.kode_produk, p.nama_produk, p.id_kategori, k.nama_kategori, p.satuan,
         p.harga_beli, p.harga_jual, p.stok_minimum, p.aktif, p.stok;
