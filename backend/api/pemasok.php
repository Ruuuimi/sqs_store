<?php
require __DIR__ . '/../config.php';
need_login();
out(db()->query('SELECT id_pemasok AS id, nama_pemasok AS nama, alamat FROM pemasok ORDER BY nama_pemasok')->fetchAll());
