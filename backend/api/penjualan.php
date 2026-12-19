<?php
require __DIR__ . '/../config.php';
require __DIR__ . '/../stok.php';
$kasir = need_login();
need_csrf();
if ($_SERVER['REQUEST_METHOD'] !== 'POST') out(['error' => 'Permintaan tidak valid'], 405);
$pdo = db();
$b = body();

$gabung = [];
foreach ($b['items'] ?? [] as $i) {
    $id = (int)($i['id_produk'] ?? 0);
    $gabung[$id] = ($gabung[$id] ?? 0) + (int)($i['jumlah'] ?? 0);
}
$metode = $b['metode'] ?? '';
$saluran = ($b['saluran'] ?? '') === 'Online' ? 'Online' : 'Offline';
if (!$gabung || isset($gabung[0]) || min($gabung) < 1 || !in_array($metode, ['Cash', 'QRIS'], true)) {
    out(['error' => 'Keranjang kosong atau metode bayar belum dipilih'], 422);
}

$pdo->beginTransaction();
$rows = [];
foreach ($gabung as $pid => $n) {
    $p = stok_layak($pdo, $pid);
    if (!$p) {
        $pdo->rollBack();
        out(['error' => 'Produk tidak ditemukan'], 422);
    }
    if ((int)$p['layak'] < $n) {
        $pdo->rollBack();
        out(['error' => "Stok {$p['nama_produk']} tidak cukup (tersedia {$p['layak']})"], 422);
    }
    $rows[] = [$pid, $n, $p['harga_jual']];
}
$pdo->prepare('INSERT INTO penjualan (id_karyawan, saluran, metode_bayar, total_harga) VALUES (?,?,?,0)')->execute([$kasir, $saluran, $metode]);
$id = (int)$pdo->lastInsertId();
$total = 0;
foreach ($rows as [$pid, $n, $harga]) {
    $pdo->prepare('INSERT INTO detail_penjualan (id_penjualan, id_produk, jumlah, harga_satuan) VALUES (?,?,?,?)')->execute([$id, $pid, $n, $harga]);
    kurangi_stok($pdo, $pid, $n);
    $total += $n * $harga;
}
$pdo->prepare('UPDATE penjualan SET total_harga = ? WHERE id_penjualan = ?')->execute([$total, $id]);
$pdo->commit();
out(['id' => $id, 'total' => $total], 201);
