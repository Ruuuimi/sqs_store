<?php
require __DIR__ . '/../config.php';
need_login();
need_csrf();
$pdo = db();

if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    out($pdo->query('SELECT b.id_pembelian AS id, b.tanggal_pembelian AS tanggal, s.nama_pemasok AS pemasok, b.total_barang, b.total_harga
        FROM pembelian b JOIN pemasok s ON s.id_pemasok = b.id_pemasok ORDER BY b.id_pembelian DESC LIMIT 15')->fetchAll());
}

$b = body();
$date = fn($v) => (bool)preg_match('/^\d{4}-\d{2}-\d{2}$/', (string)$v);
$items = [];
foreach ($b['items'] ?? [] as $i) {
    $pid = (int)($i['id_produk'] ?? 0);
    $n = (int)($i['jumlah'] ?? 0);
    $h = (float)($i['harga_beli'] ?? -1);
    $exp = ($i['tanggal_kadaluarsa'] ?? '') ?: null;
    if ($pid < 1 || $n < 1 || $h < 0 || isset($items[$pid]) || ($exp !== null && !$date($exp))) {
        out(['error' => 'Data barang tidak valid atau ganda'], 422);
    }
    $items[$pid] = [$n, $h, $exp];
}
$tgl = $b['tanggal'] ?? '';
if (!$items || !$date($tgl)) out(['error' => 'Tanggal atau daftar barang belum benar'], 422);
$idp = (int)($b['id_pemasok'] ?? 0);
$baru = trim($b['pemasok_baru']['nama'] ?? '');
if (!$idp && !$baru) out(['error' => 'Pilih pemasok atau isi nama pemasok baru'], 422);

$pdo->beginTransaction();
if (!$idp) {
    $pdo->prepare('INSERT INTO pemasok (nama_pemasok, alamat) VALUES (?,?)')
        ->execute([$baru, trim($b['pemasok_baru']['alamat'] ?? '') ?: null]);
    $idp = (int)$pdo->lastInsertId();
}
$pdo->prepare('INSERT INTO pembelian (id_pemasok, tanggal_pembelian, total_barang, total_harga) VALUES (?,?,0,0)')->execute([$idp, $tgl]);
$idb = (int)$pdo->lastInsertId();
$tb = 0;
$th = 0;
foreach ($items as $pid => [$n, $h, $exp]) {
    $pdo->prepare('INSERT INTO detail_pembelian (id_pembelian, id_produk, jumlah, harga_beli) VALUES (?,?,?,?)')->execute([$idb, $pid, $n, $h]);
    $pdo->prepare('UPDATE produk SET stok = stok + ? WHERE id_produk = ?')->execute([$n, $pid]);
    if ($exp) {
        $pdo->prepare('INSERT INTO batch_stok (id_pembelian, id_produk, jumlah_awal, sisa, tanggal_masuk, tanggal_kadaluarsa) VALUES (?,?,?,?,?,?)')
            ->execute([$idb, $pid, $n, $n, $tgl, $exp]);
    }
    $tb += $n;
    $th += $n * $h;
}
$pdo->prepare('UPDATE pembelian SET total_barang = ?, total_harga = ? WHERE id_pembelian = ?')->execute([$tb, $th, $idb]);
$pdo->commit();
out(['id' => $idb], 201);
