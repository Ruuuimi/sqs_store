<?php
require __DIR__ . '/../config.php';
need_login();
out(db()->query('SELECT id_kategori AS id, nama_kategori AS nama FROM kategori ORDER BY nama_kategori')->fetchAll());
