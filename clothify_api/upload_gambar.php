<?php
require 'config.php';

if (!isset($_FILES['gambar']) || $_FILES['gambar']['error'] !== UPLOAD_ERR_OK)
  respond(["success" => false, "message" => "File tidak terkirim"], 400);

$f = $_FILES['gambar'];
if ($f['size'] > 2 * 1024 * 1024)
  respond(["success" => false, "message" => "Ukuran maksimal 2 MB"], 400);

$boleh = ['image/jpeg' => 'jpg', 'image/png' => 'png', 'image/webp' => 'webp'];
$info = @getimagesize($f['tmp_name']);
if (!$info || !isset($boleh[$info['mime']]))
  respond(["success" => false, "message" => "Format harus JPG/PNG/WEBP"], 400);

$dir = __DIR__ . '/uploads';
if (!is_dir($dir)) mkdir($dir, 0777, true);

$nama = bin2hex(random_bytes(8)) . '.' . $boleh[$info['mime']];
if (!move_uploaded_file($f['tmp_name'], "$dir/$nama"))
  respond(["success" => false, "message" => "Gagal menyimpan file"], 500);

respond(["success" => true, "file" => $nama]);
