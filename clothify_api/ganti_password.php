<?php
require 'config.php';
$d = input();
$id   = (int)($d['user_id'] ?? 0);
$lama = $d['password_lama'] ?? '';
$baru = $d['password_baru'] ?? '';

if (!$id || strlen($baru) < 6)
  respond(["success" => false, "message" => "Password baru minimal 6 karakter"], 400);

$s = $conn->prepare("SELECT password FROM users WHERE id=?");
$s->bind_param("i", $id);
$s->execute();
$r = $s->get_result()->fetch_assoc();
if (!$r || !password_verify($lama, $r['password']))
  respond(["success" => false, "message" => "Password lama salah"], 401);

$hash = password_hash($baru, PASSWORD_DEFAULT);
$s = $conn->prepare("UPDATE users SET password=? WHERE id=?");
$s->bind_param("si", $hash, $id);
$s->execute();
respond(["success" => true, "message" => "Password berhasil diganti"]);
