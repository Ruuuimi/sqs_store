<?php
const DB_HOST = 'localhost', DB_NAME = 'db_sqs_store', DB_USER = 'root', DB_PASS = '';

if (PHP_SAPI !== 'cli') {
    session_name('sqs_stok');
    session_set_cookie_params(['httponly' => true, 'samesite' => 'Lax']);
    session_start();
    header('Content-Type: application/json; charset=utf-8');
}

function db(): PDO
{
    static $pdo;
    return $pdo ??= new PDO('mysql:host=' . DB_HOST . ';dbname=' . DB_NAME . ';charset=utf8mb4', DB_USER, DB_PASS, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_EMULATE_PREPARES => false,
    ]);
}
function out(array $data, int $code = 200): never
{
    http_response_code($code);
    echo json_encode($data, JSON_UNESCAPED_UNICODE);
    exit;
}
function body(): array
{
    return json_decode(file_get_contents('php://input'), true) ?? [];
}
function need_login(): int
{
    if (empty($_SESSION['admin'])) out(['error' => 'Belum login'], 401);
    return (int)$_SESSION['admin']['id'];
}
function need_csrf(): void
{
    if (
        $_SERVER['REQUEST_METHOD'] !== 'GET'
        && !hash_equals($_SESSION['csrf'] ?? '', $_SERVER['HTTP_X_CSRF_TOKEN'] ?? '')
    ) {
        out(['error' => 'Token tidak valid'], 403);
    }
}
set_exception_handler(function (Throwable $e) {
    $dup = $e instanceof PDOException && $e->getCode() === '23000';
    out(['error' => $dup ? 'Data duplikat atau masih dipakai data lain' : 'Kesalahan server'], $dup ? 409 : 500);
});
