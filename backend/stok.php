<?php
function stok_layak(PDO $pdo, int $pid): ?array
{
    $st = $pdo->prepare('SELECT p.nama_produk, p.harga_jual,
        p.stok - COALESCE((SELECT SUM(b.sisa) FROM batch_stok b WHERE b.id_produk = p.id_produk AND b.tanggal_kadaluarsa < CURDATE()), 0) AS layak
        FROM produk p WHERE p.id_produk = ? AND p.aktif = 1 FOR UPDATE');
    $st->execute([$pid]);
    return $st->fetch() ?: null;
}
function kurangi_stok(PDO $pdo, int $pid, int $n): void
{
    $pdo->prepare('UPDATE produk SET stok = stok - ? WHERE id_produk = ?')->execute([$n, $pid]);
    $st = $pdo->prepare('SELECT id_batch, sisa FROM batch_stok
        WHERE id_produk = ? AND sisa > 0 AND tanggal_kadaluarsa >= CURDATE() ORDER BY tanggal_kadaluarsa, id_batch FOR UPDATE');
    $st->execute([$pid]);
    foreach ($st->fetchAll() as $b) {
        if ($n <= 0) break;
        $ambil = min($n, (int)$b['sisa']);
        $pdo->prepare('UPDATE batch_stok SET sisa = sisa - ? WHERE id_batch = ?')->execute([$ambil, $b['id_batch']]);
        $n -= $ambil;
    }
}
