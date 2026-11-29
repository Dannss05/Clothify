<?php
// Jalankan SEKALI lewat browser: http://localhost/clothify_api/buat_admin.php
require 'config.php';
$hash = password_hash("admin123", PASSWORD_DEFAULT);
$stmt = $conn->prepare("INSERT IGNORE INTO users (nama_lengkap, username, email, password) VALUES ('Admin Clothify','admin','admin@clothify.id',?)");
$stmt->bind_param("s", $hash);
$stmt->execute();
respond(["success" => true, "message" => "Admin dibuat. Login: admin / admin123"]);
