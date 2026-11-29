<?php
// GET  ?user_id=1 -> data profil
// POST {user_id, nama_lengkap, username, email} -> ubah profil
require 'config.php';

if ($_SERVER['REQUEST_METHOD'] === 'GET') {
  $id = (int)($_GET['user_id'] ?? 0);
  $s = $conn->prepare("SELECT id, nama_lengkap, username, email FROM users WHERE id=?");
  $s->bind_param("i", $id);
  $s->execute();
  $r = $s->get_result()->fetch_assoc();
  if (!$r) respond(["success" => false, "message" => "User tidak ditemukan"], 404);
  respond(["success" => true, "user" => $r]);
}

$d = input();
$id   = (int)($d['user_id'] ?? 0);
$nama = trim($d['nama_lengkap'] ?? '');
$user = trim($d['username'] ?? '');
$mail = trim($d['email'] ?? '');

if (!$id || $nama === '' || $user === '' || !filter_var($mail, FILTER_VALIDATE_EMAIL))
  respond(["success" => false, "message" => "Data tidak valid"], 400);

$s = $conn->prepare("UPDATE users SET nama_lengkap=?, username=?, email=? WHERE id=?");
$s->bind_param("sssi", $nama, $user, $mail, $id);
if ($s->execute()) respond(["success" => true, "message" => "Profil diperbarui"]);
respond(["success" => false, "message" => "Username/email sudah dipakai"], 409);
