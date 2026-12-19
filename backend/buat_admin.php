<?php
if (PHP_SAPI !== 'cli' || $argc < 4) exit("Pakai: php backend/buat_admin.php <id_karyawan> <username> <password>\n");
require __DIR__ . '/config.php';
$st = db()->prepare('UPDATE karyawan_toko SET username = ?, password_hash = ? WHERE id_karyawan = ?');
$st->execute([$argv[2], password_hash($argv[3], PASSWORD_DEFAULT), (int)$argv[1]]);
echo $st->rowCount() ? "Akun '{$argv[2]}' aktif untuk karyawan #{$argv[1]}.\n" : "Karyawan tidak ditemukan atau data tidak berubah.\n";
