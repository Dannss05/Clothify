<?php
// Tambah (tanpa id) atau edit (dengan id) produk + variasinya
require 'config.php';
$d = input();
$id    = (int)($d['id'] ?? 0);
$nama  = trim($d['nama'] ?? '');
$cat   = (int)($d['category_id'] ?? 0);
$cat   = $cat ?: null;
$harga = (int)($d['harga'] ?? 0);
$desk  = $d['deskripsi'] ?? '';
$min   = (int)($d['min_stok'] ?? 5);
$gbr   = basename($d['gambar'] ?? '');
$vars  = $d['variasi'] ?? [];

if ($nama === '') respond(["success" => false, "message" => "Nama produk wajib diisi"], 400);

$conn->begin_transaction();
try {
  if ($id) {
    if ($gbr !== '') {
      $s = $conn->prepare("UPDATE products SET nama=?, category_id=?, harga=?, deskripsi=?, min_stok=?, gambar=? WHERE id=?");
      $s->bind_param("siisisi", $nama, $cat, $harga, $desk, $min, $gbr, $id);
    } else {
      $s = $conn->prepare("UPDATE products SET nama=?, category_id=?, harga=?, deskripsi=?, min_stok=? WHERE id=?");
      $s->bind_param("siisii", $nama, $cat, $harga, $desk, $min, $id);
    }
    $s->execute();
  } else {
    $s = $conn->prepare("INSERT INTO products (nama, category_id, harga, deskripsi, min_stok, gambar) VALUES (?,?,?,?,?,?)");
    $s->bind_param("siisis", $nama, $cat, $harga, $desk, $min, $gbr);
    $s->execute();
    $id = $conn->insert_id;
  }
  foreach ($vars as $v) {
    $vid = (int)($v['id'] ?? 0);
    $uk = $v['ukuran']; $wr = $v['warna']; $st = (int)$v['stok'];
    if ($vid) {
      $s = $conn->prepare("UPDATE product_variants SET ukuran=?, warna=?, stok=? WHERE id=? AND product_id=?");
      $s->bind_param("ssiii", $uk, $wr, $st, $vid, $id);
    } else {
      $s = $conn->prepare("INSERT INTO product_variants (product_id, ukuran, warna, stok) VALUES (?,?,?,?)");
      $s->bind_param("issi", $id, $uk, $wr, $st);
    }
    $s->execute();
  }
  $conn->commit();
  respond(["success" => true, "id" => $id, "message" => "Produk tersimpan"]);
} catch (Throwable $e) {
  $conn->rollback();
  respond(["success" => false, "message" => "Gagal menyimpan"], 500);
}
