<?php
require __DIR__ . '/../config.php';
need_login();
$pdo = db();
$kad = 'FROM batch_stok b JOIN produk p ON p.id_produk = b.id_produk
        WHERE p.aktif = 1 AND b.sisa > 0 AND b.tanggal_kadaluarsa <= CURDATE() + INTERVAL 7 DAY';

$ringkas = $pdo->query('SELECT COUNT(*) AS total_produk, COALESCE(SUM(stok <= stok_minimum), 0) AS menipis FROM v_stok WHERE aktif = 1')->fetch()
        + $pdo->query("SELECT COALESCE(SUM(b.tanggal_kadaluarsa < CURDATE()), 0) AS kadaluarsa,
                        COALESCE(SUM(b.tanggal_kadaluarsa >= CURDATE()), 0) AS segera $kad")->fetch()
        + $pdo->query('SELECT COALESCE(SUM(total_harga), 0) AS penjualan_hari_ini FROM penjualan WHERE DATE(tanggal_transaksi) = CURDATE()')->fetch();

out([
        'ringkas' => $ringkas,
        'stok_menipis' => $pdo->query('SELECT id, nama, satuan, stok, stok_minimum FROM v_stok WHERE aktif = 1 AND stok <= stok_minimum ORDER BY stok, nama')->fetchAll(),
        'kadaluarsa' => $pdo->query("SELECT b.id_batch AS id, p.nama_produk AS nama, p.satuan, b.sisa, b.tanggal_kadaluarsa,
                                 DATEDIFF(b.tanggal_kadaluarsa, CURDATE()) AS sisa_hari $kad ORDER BY b.tanggal_kadaluarsa")->fetchAll(),
        'penjualan_terbaru' => $pdo->query('SELECT s.id_penjualan AS id, s.tanggal_transaksi AS waktu, k.nama_karyawan AS kasir, s.saluran, s.metode_bayar AS metode, s.total_harga AS total
                                        FROM penjualan s JOIN karyawan_toko k ON k.id_karyawan = s.id_karyawan ORDER BY s.id_penjualan DESC LIMIT 6')->fetchAll(),
        'pembelian_terbaru' => $pdo->query('SELECT b.id_pembelian AS id, b.tanggal_pembelian AS tanggal, s.nama_pemasok AS pemasok, b.total_barang, b.total_harga
                                        FROM pembelian b JOIN pemasok s ON s.id_pemasok = b.id_pemasok ORDER BY b.id_pembelian DESC LIMIT 6')->fetchAll(),
]);
