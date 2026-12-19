<?php
require __DIR__ . '/../config.php';
$act = $_GET['act'] ?? 'me';

if ($act === 'login' && $_SERVER['REQUEST_METHOD'] === 'POST') {
    $b = body();
    $st = db()->prepare('SELECT id_karyawan, nama_karyawan, jabatan, password_hash FROM karyawan_toko WHERE username = ?');
    $st->execute([trim($b['username'] ?? '')]);
    $u = $st->fetch();
    if (!$u || !$u['password_hash'] || !password_verify($b['password'] ?? '', $u['password_hash'])) {
        out(['error' => 'Username atau password salah'], 401);
    }
    session_regenerate_id(true);
    $_SESSION['admin'] = ['id' => $u['id_karyawan'], 'nama' => $u['nama_karyawan'], 'jabatan' => $u['jabatan']];
    $_SESSION['csrf'] = bin2hex(random_bytes(16));
}
need_login();
if ($act === 'logout') {
    need_csrf();
    $_SESSION = [];
    session_destroy();
    out(['ok' => true]);
}
out($_SESSION['admin'] + ['csrf' => $_SESSION['csrf']]);
