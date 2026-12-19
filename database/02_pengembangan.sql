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
