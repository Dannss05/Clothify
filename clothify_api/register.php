<?php
require 'config.php';
$d = input();
$nama = trim($d['nama_lengkap'] ?? '');
$user = trim($d['username'] ?? '');
$mail = trim($d['email'] ?? '');
$pass = $d['password'] ?? '';

if ($nama === '' || $user === '' || $mail === '' || strlen($pass) < 6)
  respond(["success" => false, "message" => "Data tidak lengkap / password min. 6 karakter"], 400);

$hash = password_hash($pass, PASSWORD_DEFAULT);
$stmt = $conn->prepare("INSERT INTO users (nama_lengkap, username, email, password) VALUES (?,?,?,?)");
$stmt->bind_param("ssss", $nama, $user, $mail, $hash);
if ($stmt->execute()) respond(["success" => true, "message" => "Akun berhasil dibuat"]);
respond(["success" => false, "message" => "Username/email sudah dipakai"], 409);
