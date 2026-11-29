<?php
require 'config.php';
$id = (int)(input()['id'] ?? 0);
$s = $conn->prepare("DELETE FROM product_variants WHERE id=?");
$s->bind_param("i", $id);
$s->execute();
respond(["success" => true, "message" => "Variasi dihapus"]);
