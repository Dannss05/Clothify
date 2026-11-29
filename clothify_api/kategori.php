<?php
require 'config.php';
$data = [];
$q = $conn->query("SELECT id, nama FROM categories ORDER BY nama");
while ($r = $q->fetch_assoc()) $data[] = $r;
respond(["success" => true, "data" => $data]);
