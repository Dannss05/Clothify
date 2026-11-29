<?php
require 'config.php';
$q = $conn->query("SELECT p.id, p.nama, p.gambar, p.min_stok, COALESCE(SUM(v.stok),0) AS stok
  FROM products p LEFT JOIN product_variants v ON v.product_id = p.id
  GROUP BY p.id HAVING stok <= p.min_stok ORDER BY stok ASC");
respond(["success" => true, "data" => $q->fetch_all(MYSQLI_ASSOC)]);
