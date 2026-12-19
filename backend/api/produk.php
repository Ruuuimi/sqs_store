<?php
require __DIR__ . '/../config.php';
need_login();
need_csrf();
$pdo = db();
$m = $_SERVER['REQUEST_METHOD'];
$id = (int)($_GET['id'] ?? 0);

if ($m === 'GET') {
    $q = '%' . ($_GET['q'] ?? '') . '%';
    $st = $pdo->prepare('SELECT * FROM v_stok WHERE aktif = 1 AND (nama LIKE ? OR kode LIKE ?) ORDER BY nama');
    $st->execute([$q, $q]);
    out($st->fetchAll());
}
if ($m === 'DELETE' && $id) {
    $pdo->prepare('UPDATE produk SET aktif = 0 WHERE id_produk = ?')->execute([$id]);
    out(['ok' => true]);
}
$b = body();
$f = [
    trim($b['nama'] ?? ''),
    (int)($b['id_kategori'] ?? 0),
    trim($b['satuan'] ?? ''),
    (float)($b['harga_beli'] ?? 0),
    (float)($b['harga_jual'] ?? 0),
    max(0, (int)($b['stok_minimum'] ?? 10))
];
if (!$f[0] || !$f[1] || !$f[2] || $f[4] <= 0) out(['error' => 'Data produk belum lengkap'], 422);
if ($f[3] < 0 || $f[4] < $f[3]) out(['error' => 'Harga jual tidak boleh lebih kecil dari harga beli'], 422);

if ($m === 'POST') {
    $pdo->prepare('INSERT INTO produk (nama_produk, id_kategori, satuan, harga_beli, harga_jual, stok_minimum) VALUES (?,?,?,?,?,?)')->execute($f);
    $nid = (int)$pdo->lastInsertId();
    $pdo->prepare("UPDATE produk SET kode_produk = CONCAT('SQS-', LPAD(id_produk, 4, '0')) WHERE id_produk = ?")->execute([$nid]);
    out(['id' => $nid], 201);
}
if ($m === 'PUT' && $id) {
    $pdo->prepare('UPDATE produk SET nama_produk=?, id_kategori=?, satuan=?, harga_beli=?, harga_jual=?, stok_minimum=? WHERE id_produk=?')
        ->execute([...$f, $id]);
    out(['ok' => true]);
}
out(['error' => 'Permintaan tidak valid'], 400);
