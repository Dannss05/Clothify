<?php
require 'config.php';
$tipe = $_GET['tipe'] ?? '';
$where = in_array($tipe, ['masuk', 'keluar']) ? "WHERE t.tipe='$tipe'" : "";
$q = $conn->query("SELECT t.id, t.tipe, t.jumlah, t.keterangan, t.tanggal, p.nama
  FROM stock_transactions t JOIN products p ON p.id = t.product_id
  $where ORDER BY t.tanggal DESC, t.id DESC");
respond(["success" => true, "data" => $q->fetch_all(MYSQLI_ASSOC)]);
