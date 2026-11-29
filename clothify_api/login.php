<?php
require 'config.php';
$d = input();
$u = trim($d['username'] ?? '');
$p = $d['password'] ?? '';

$stmt = $conn->prepare("SELECT id, nama_lengkap, username, email, password FROM users WHERE username=? OR email=? LIMIT 1");
$stmt->bind_param("ss", $u, $u);
$stmt->execute();
$r = $stmt->get_result()->fetch_assoc();

if ($r && password_verify($p, $r['password'])) {
  unset($r['password']);
  respond(["success" => true, "user" => $r]);
}
respond(["success" => false, "message" => "Username atau password salah"], 401);
