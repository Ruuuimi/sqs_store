<?php
require __DIR__ . '/../config.php';
require __DIR__ . '/../stok.php';
need_login();
need_csrf();
$pdo = db();

if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    out($pdo->query('SELECT r.id_barang_rusak AS id, r.tanggal, p.nama_produk AS nama, r.jumlah, r.alasan
        FROM barang_rusak r JOIN produk p ON p.id_produk = r.id_produk ORDER BY r.id_barang_rusak DESC LIMIT 15')->fetchAll());
}
$b = body();
$pid = (int)($b['id_produk'] ?? 0);
$n = (int)($b['jumlah'] ?? 0);
if ($pid < 1 || $n < 1) out(['error' => 'Produk dan jumlah wajib diisi'], 422);

$pdo->beginTransaction();
$p = stok_layak($pdo, $pid);
if (!$p || (int)$p['layak'] < $n) {
    $pdo->rollBack();
    out(['error' => 'Stok layak jual tidak cukup'], 422);
}
$pdo->prepare("INSERT INTO barang_rusak (id_produk, tanggal, jumlah, alasan) VALUES (?, CURDATE(), ?, 'Rusak')")->execute([$pid, $n]);
kurangi_stok($pdo, $pid, $n);
$pdo->commit();
out(['ok' => true], 201);
