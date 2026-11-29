<?php
require 'config.php';
if ($_SERVER['REQUEST_METHOD'] !== 'POST') fail('Method tidak diizinkan', 405);

$b = body();
$id = (int)($b['id'] ?? 0);
$name = trim($b['name'] ?? '');
if ($id <= 0 || $name === '') fail('Data tidak valid');

$pdo->prepare('UPDATE users SET name = ? WHERE id = ?')->execute([$name, $id]);
ok(['name' => $name]);
