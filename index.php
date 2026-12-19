<?php
session_name('sqs_stok');
session_set_cookie_params(['httponly' => true, 'samesite' => 'Lax']);
session_start();

$login = !empty($_SESSION['admin']);
$p = in_array($_GET['p'] ?? '', ['login', 'kasir'], true) ? $_GET['p'] : 'home';

if ($p === 'login' && $login) { header('Location: ./'); exit; }
if ($p !== 'login' && !$login) { header('Location: login'); exit; }

header('Content-Type: text/html; charset=utf-8');
header('Cache-Control: no-store');
readfile(__DIR__ . '/frontend/' . ['login' => 'login', 'kasir' => 'kasir', 'home' => 'index'][$p] . '.html');
