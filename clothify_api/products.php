<?php
require 'config.php';

function fmt($r) {
    $r['sizes'] = $r['sizes'] === '' ? [] : explode(',', $r['sizes']);
    return $r;
}

function clean($b) {
    $name = trim($b['name'] ?? '');
    $cat = trim($b['category'] ?? '');
    $price = (int)($b['price'] ?? 0);
    $min = (int)($b['min_stock'] ?? 5);
    $sizes = is_array($b['sizes'] ?? null) ? implode(',', $b['sizes']) : '';
    $desc = trim($b['description'] ?? '');
    if ($name === '' || $cat === '' || $price < 0) fail('Data produk tidak valid');
    return [$name, $cat, $price, $min, $sizes, $desc];
}

switch ($_SERVER['REQUEST_METHOD']) {
    case 'GET':
        $rows = $pdo->query('SELECT * FROM products ORDER BY name')->fetchAll();
        ok(array_map('fmt', $rows));

    case 'POST':
        $b = body();
        [$name, $cat, $price, $min, $sizes, $desc] = clean($b);
        $stock = max(0, (int)($b['stock'] ?? 0));
        try {
            $pdo->beginTransaction();
            $pdo->prepare('INSERT INTO products (name, category, description, price, stock, min_stock, sizes) VALUES (?,?,?,?,?,?,?)')
                ->execute([$name, $cat, $desc, $price, $stock, $min, $sizes]);
            $id = (int)$pdo->lastInsertId();
            if ($stock > 0) {
                $pdo->prepare("INSERT INTO transactions (product_id, product_name, type, qty, note, tx_date) VALUES (?,?,'in',?,'Stok awal',CURDATE())")
                    ->execute([$id, $name, $stock]);
            }
            $pdo->commit();
        } catch (Throwable $e) {
            if ($pdo->inTransaction()) $pdo->rollBack();
            fail('Gagal menyimpan produk', 500);
        }
        ok(['id' => $id]);

    case 'PUT':
        $id = (int)($_GET['id'] ?? 0);
        if ($id <= 0) fail('ID tidak valid');
        [$name, $cat, $price, $min, $sizes, $desc] = clean(body());
        $pdo->prepare('UPDATE products SET name=?, category=?, description=?, price=?, min_stock=?, sizes=? WHERE id=?')
            ->execute([$name, $cat, $desc, $price, $min, $sizes, $id]);
        ok(['id' => $id]);

    case 'DELETE':
        $id = (int)($_GET['id'] ?? 0);
        if ($id <= 0) fail('ID tidak valid');
        $pdo->prepare('DELETE FROM products WHERE id = ?')->execute([$id]);
        ok(['id' => $id]);

    default:
        fail('Method tidak diizinkan', 405);
}
