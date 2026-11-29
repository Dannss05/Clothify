<?php
require 'config.php';
$cari = '%' . ($_GET['q'] ?? '') . '%';
$kat  = (int)($_GET['category_id'] ?? 0);

$sql = "SELECT p.id, p.nama, p.harga, p.deskripsi, p.gambar, p.min_stok, p.category_id,
               c.nama AS kategori, COALESCE(SUM(v.stok),0) AS stok
        FROM products p
        LEFT JOIN categories c ON c.id = p.category_id
        LEFT JOIN product_variants v ON v.product_id = p.id
        WHERE p.nama LIKE ? " . ($kat ? "AND p.category_id = $kat " : "") . "
        GROUP BY p.id ORDER BY p.id DESC";
$stmt = $conn->prepare($sql);
$stmt->bind_param("s", $cari);
$stmt->execute();
$res = $stmt->get_result();

$data = [];
while ($r = $res->fetch_assoc()) {
  $pid = $r['id'];
  $vs = $conn->query("SELECT id, ukuran, warna, stok FROM product_variants WHERE product_id = $pid");
  $r['variasi'] = $vs->fetch_all(MYSQLI_ASSOC);
  $data[] = $r;
}
respond(["success" => true, "data" => $data]);
