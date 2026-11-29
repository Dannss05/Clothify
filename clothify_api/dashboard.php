<?php
require 'config.php';

$total_produk = $conn->query("SELECT COUNT(*) c FROM products")->fetch_assoc()['c'];
$total_stok   = $conn->query("SELECT COALESCE(SUM(stok),0) c FROM product_variants")->fetch_assoc()['c'];
$menipis = $conn->query("SELECT COUNT(*) c FROM (
  SELECT p.id FROM products p
  LEFT JOIN product_variants v ON v.product_id = p.id
  GROUP BY p.id, p.min_stok
  HAVING COALESCE(SUM(v.stok),0) <= p.min_stok) t")->fetch_assoc()['c'];
$masuk = $conn->query("SELECT COALESCE(SUM(jumlah),0) c FROM stock_transactions WHERE tipe='masuk' AND tanggal=CURDATE()")->fetch_assoc()['c'];

$terbaru = [];
$q = $conn->query("SELECT t.tipe, t.jumlah, t.tanggal, p.nama FROM stock_transactions t
  JOIN products p ON p.id = t.product_id ORDER BY t.id DESC LIMIT 5");
while ($row = $q->fetch_assoc()) $terbaru[] = $row;

respond([
  "success" => true,
  "total_produk" => (int)$total_produk,
  "total_stok" => (int)$total_stok,
  "stok_menipis" => (int)$menipis,
  "masuk_hari_ini" => (int)$masuk,
  "terbaru" => $terbaru
]);
