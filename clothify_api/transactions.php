<?php
require 'config.php';

if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    $rows = $pdo->query('SELECT id, product_id, product_name, type, qty, note, tx_date
                         FROM transactions ORDER BY tx_date DESC, id DESC LIMIT 500')->fetchAll();
    ok($rows);
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') fail('Method tidak diizinkan', 405);

$b = body();
$pid = (int)($b['product_id'] ?? 0);
$type = $b['type'] ?? '';
$qty = (int)($b['qty'] ?? 0);
$note = trim($b['note'] ?? '');
$date = $b['date'] ?? date('Y-m-d');

if ($pid <= 0 || !in_array($type, ['in', 'out'], true) || $qty <= 0) fail('Data transaksi tidak valid');
if (!preg_match('/^\d{4}-\d{2}-\d{2}$/', $date)) fail('Format tanggal tidak valid');

try {
    $pdo->beginTransaction();
    $s = $pdo->prepare('SELECT id, name, stock FROM products WHERE id = ? FOR UPDATE');
    $s->execute([$pid]);
    $p = $s->fetch();
    if (!$p) { $pdo->rollBack(); fail('Produk tidak ditemukan', 404); }

    if ($type === 'out' && $qty > (int)$p['stock']) {
        $pdo->rollBack();
        fail('Stok tidak cukup (tersedia ' . $p['stock'] . ')');
    }
    $new = $type === 'in' ? (int)$p['stock'] + $qty : (int)$p['stock'] - $qty;

    $pdo->prepare('UPDATE products SET stock = ? WHERE id = ?')->execute([$new, $pid]);
    $pdo->prepare('INSERT INTO transactions (product_id, product_name, type, qty, note, tx_date) VALUES (?,?,?,?,?,?)')
        ->execute([$pid, $p['name'], $type, $qty, $note, $date]);
    $pdo->commit();
} catch (Throwable $e) {
    if ($pdo->inTransaction()) $pdo->rollBack();
    fail('Gagal menyimpan transaksi', 500);
}
ok(['stock' => $new]);
