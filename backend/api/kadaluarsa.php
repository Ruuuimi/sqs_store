<?php
require __DIR__ . '/../config.php';
need_login();
need_csrf();
$pdo = db();

if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    out($pdo->query('SELECT b.id_batch AS id, b.id_produk, p.nama_produk AS nama, p.satuan, b.sisa, b.tanggal_masuk, b.tanggal_kadaluarsa,
            DATEDIFF(b.tanggal_kadaluarsa, CURDATE()) AS sisa_hari
        FROM batch_stok b JOIN produk p ON p.id_produk = b.id_produk
        WHERE b.sisa > 0 AND p.aktif = 1 ORDER BY b.tanggal_kadaluarsa, b.id_batch')->fetchAll());
}
$idb = (int)(body()['id_batch'] ?? 0);
$pdo->beginTransaction();
$st = $pdo->prepare('SELECT id_produk, sisa FROM batch_stok WHERE id_batch = ? AND sisa > 0 AND tanggal_kadaluarsa < CURDATE() FOR UPDATE');
$st->execute([$idb]);
$r = $st->fetch();
if (!$r) {
    $pdo->rollBack();
    out(['error' => 'Batch tidak ditemukan atau belum kadaluarsa'], 404);
}
$pdo->prepare("INSERT INTO barang_rusak (id_produk, tanggal, jumlah, alasan) VALUES (?, CURDATE(), ?, 'Kadaluarsa')")->execute([$r['id_produk'], $r['sisa']]);
$pdo->prepare('UPDATE produk SET stok = stok - ? WHERE id_produk = ?')->execute([$r['sisa'], $r['id_produk']]);
$pdo->prepare('UPDATE batch_stok SET sisa = 0 WHERE id_batch = ?')->execute([$idb]);
$pdo->commit();
out(['ok' => true]);
