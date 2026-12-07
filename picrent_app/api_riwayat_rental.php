<?php

date_default_timezone_set('Asia/Jakarta');

header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}

function jsonResponse(bool $success, string $message, array $extra = [], int $status = 200): void
{
    http_response_code($status);
    echo json_encode(
        array_merge([
            'success' => $success,
            'message' => $message
        ], $extra),
        JSON_UNESCAPED_UNICODE
    );
    exit;
}

if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    jsonResponse(false, 'Metode request tidak didukung.', [], 405);
}

$action = $_GET['action'] ?? '';

if ($action !== 'history') {
    jsonResponse(false, 'Action tidak dikenal.', [], 400);
}

$email = trim($_GET['email'] ?? '');
$phone = trim($_GET['phone'] ?? '');

if ($email === '' && $phone === '') {
    jsonResponse(false, 'Email atau nomor HP wajib dikirim.', [], 422);
}

if ($email !== '' && !filter_var($email, FILTER_VALIDATE_EMAIL)) {
    jsonResponse(false, 'Format email tidak valid.', [], 422);
}

$host = '127.0.0.1';
$db   = 'db_picrent';
$user = 'root';
$pass = '';

try {
    $pdo = new PDO(
        "mysql:host=$host;dbname=$db;charset=utf8mb4",
        $user,
        $pass,
        [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES => false
        ]
    );

    $pdo->exec("SET time_zone = '+07:00'");

    // Jika email dan nomor HP tersedia, keduanya harus cocok.
    // Jika hanya salah satu tersedia, pencarian menggunakan identitas tersebut.
    $conditions = ["payment_status = 'LUNAS'"];
    $params = [];

    if ($email !== '') {
        $conditions[] = 'email = :email';
        $params[':email'] = $email;
    }

    if ($phone !== '') {
        $conditions[] = 'phone = :phone';
        $params[':phone'] = $phone;
    }

    $where = implode(' AND ', $conditions);

    $sql = "
        SELECT
            booking_code,
            customer_name,
            phone,
            email,
            camera_name,
            camera_brand,
            rental_days,
            start_date,
            return_date,
            pickup_time,
            pickup_city,
            pickup_address,
            subtotal,
            discount,
            total,
            payment_method,
            payment_status,
            created_at,
            paid_at
        FROM bookings
        WHERE $where
        ORDER BY paid_at DESC, created_at DESC
        LIMIT 100
    ";

    $stmt = $pdo->prepare($sql);
    $stmt->execute($params);
    $rows = $stmt->fetchAll();

    foreach ($rows as &$row) {
        $row['rental_days'] = (int)$row['rental_days'];
        $row['subtotal'] = (int)$row['subtotal'];
        $row['discount'] = (int)$row['discount'];
        $row['total'] = (int)$row['total'];
    }
    unset($row);

    jsonResponse(
        true,
        count($rows) > 0
            ? 'Riwayat rental berhasil dimuat.'
            : 'Belum ada transaksi rental yang lunas.',
        [
            'count' => count($rows),
            'data' => $rows
        ]
    );

} catch (PDOException $e) {
    error_log('PicRent History API Error: ' . $e->getMessage());

    jsonResponse(
        false,
        'Gagal mengambil riwayat rental dari database.',
        [],
        500
    );
}
