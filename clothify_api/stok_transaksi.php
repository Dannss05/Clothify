<?php
// Stok masuk / keluar. Stok variasi otomatis bertambah/berkurang.
require 'config.php';
$d = input();
$pid  = (int)($d['product_id'] ?? 0);
$vid  = (int)($d['variant_id'] ?? 0);
$tipe = $d['tipe'] ?? '';
$jml  = (int)($d['jumlah'] ?? 0);
$ket  = $d['keterangan'] ?? '';
$tgl  = $d['tanggal'] ?? date('Y-m-d');
$uid  = (int)($d['user_id'] ?? 0);

if (!in_array($tipe, ['masuk', 'keluar']) || $jml <= 0 || !$pid)
  respond(["success" => false, "message" => "Data tidak valid"], 400);

if (!$vid) { // kalau variasi tidak dipilih, pakai variasi pertama
  $vid = (int)($conn->query("SELECT id FROM product_variants WHERE product_id=$pid ORDER BY id LIMIT 1")->fetch_assoc()['id'] ?? 0);
  if (!$vid) respond(["success" => false, "message" => "Produk belum punya variasi"], 400);
}

$conn->begin_transaction();
try {
  $stok = (int)$conn->query("SELECT stok FROM product_variants WHERE id=$vid FOR UPDATE")->fetch_assoc()['stok'];
  if ($tipe === 'keluar' && $stok < $jml) {
    $conn->rollback();
    respond(["success" => false, "message" => "Stok tidak cukup (sisa $stok)"], 400);
  }
  $delta = $tipe === 'masuk' ? $jml : -$jml;
  $conn->query("UPDATE product_variants SET stok = stok + ($delta) WHERE id=$vid");

  $s = $conn->prepare("INSERT INTO stock_transactions (product_id, variant_id, tipe, jumlah, keterangan, tanggal, user_id) VALUES (?,?,?,?,?,?,?)");
  $s->bind_param("iisissi", $pid, $vid, $tipe, $jml, $ket, $tgl, $uid);
  $s->execute();
  $conn->commit();
  respond(["success" => true, "message" => "Transaksi tersimpan"]);
} catch (Throwable $e) {
  $conn->rollback();
  respond(["success" => false, "message" => "Gagal menyimpan transaksi"], 500);
}
