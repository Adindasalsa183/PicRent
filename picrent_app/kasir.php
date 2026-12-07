
<?php

// =====================================================
// PENGATURAN TIMEZONE WIB
// =====================================================

date_default_timezone_set('Asia/Jakarta');

ini_set('session.use_strict_mode', '1');
ini_set('session.cookie_httponly', '1');
if (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off') {
    ini_set('session.cookie_secure', '1');
}
session_start();

if (empty($_SESSION['kasir_csrf'])) {
    $_SESSION['kasir_csrf'] = bin2hex(random_bytes(32));
}
function csrf_field() {
    return '<input type="hidden" name="csrf_token" value="' .
        htmlspecialchars($_SESSION['kasir_csrf'] ?? '', ENT_QUOTES, 'UTF-8') . '">';
}
function verify_csrf() {
    $token = (string)($_POST['csrf_token'] ?? '');
    if ($token === '' || empty($_SESSION['kasir_csrf']) ||
        !hash_equals($_SESSION['kasir_csrf'], $token)) {
        http_response_code(403);
        exit('Permintaan ditolak: token keamanan tidak valid. Muat ulang halaman.');
    }
}

/* ==========================================
   KONFIGURASI DATABASE PICRENT
========================================== */

$host = '127.0.0.1';
$db   = 'db_picrent';
$user = 'root';
$pass = '';

$KASIR_PIN = '246810';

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

    // Samakan zona waktu MySQL dengan WIB.
    $pdo->exec("SET time_zone = '+07:00'");

} catch (PDOException $e) {

    http_response_code(500);

    die(
        '<h2>Koneksi Database PicRent Gagal</h2>
        <p>Pastikan MySQL Laragon aktif dan database db_picrent tersedia.</p>
        <p>Detail: ' .
        htmlspecialchars($e->getMessage(), ENT_QUOTES, 'UTF-8') .
        '</p>'
    );
}

/* ==========================================
   FUNGSI BANTUAN
========================================== */

function h($value) {
    return htmlspecialchars((string)$value, ENT_QUOTES, 'UTF-8');
}

function rupiah($value) {
    return 'Rp ' . number_format((int)$value, 0, ',', '.');
}

$message = '';
$messageType = 'info';

/* ==========================================
   MANAJEMEN KATALOG PICRENT
========================================== */
$catalogTypes = [
    'FOTOGRAFER' => 'Fotografer',
    'VIDEOGRAFER' => 'Videografer',
    'KAMERA' => 'Kamera',
    'LENSA' => 'Lensa'
];
$catalogRows = [];
$catalogEdit = null;
$catalogEditDetails = [];

if (!empty($_SESSION['picrent_kasir'])) {
    // Pastikan tabel katalog tersedia (migrasi SQL juga disediakan).
    $pdo->exec("CREATE TABLE IF NOT EXISTS catalog_items (
        id INT AUTO_INCREMENT PRIMARY KEY,
        item_type ENUM('FOTOGRAFER','VIDEOGRAFER','KAMERA','LENSA') NOT NULL,
        name VARCHAR(180) NOT NULL,
        brand VARCHAR(100) DEFAULT '',
        category VARCHAR(120) DEFAULT '',
        description TEXT,
        price INT NOT NULL DEFAULT 0,
        image_url VARCHAR(500) DEFAULT '',
        stock INT NOT NULL DEFAULT 1,
        is_available TINYINT(1) NOT NULL DEFAULT 1,
        details_json LONGTEXT,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        INDEX idx_catalog_type (item_type),
        INDEX idx_catalog_active (is_available)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4");

    if ($_SERVER['REQUEST_METHOD'] === 'POST' &&
        (isset($_POST['catalog_save']) || isset($_POST['catalog_delete']))) {
        verify_csrf();
        $id = (int)($_POST['catalog_id'] ?? 0);

        if (isset($_POST['catalog_delete'])) {
            $st = $pdo->prepare("DELETE FROM catalog_items WHERE id=?");
            $st->execute([$id]);
            $message = 'Data katalog berhasil dihapus.';
            $messageType = 'success';
        } else {
            $type = strtoupper(trim($_POST['item_type'] ?? ''));
            $name = trim($_POST['name'] ?? '');
            $brand = trim($_POST['brand'] ?? '');
            $category = trim($_POST['category'] ?? '');
            $description = trim($_POST['description'] ?? '');
            $price = filter_var($_POST['price'] ?? null, FILTER_VALIDATE_INT);
            $stock = filter_var($_POST['stock'] ?? 1, FILTER_VALIDATE_INT);
            $available = isset($_POST['is_available']) ? 1 : 0;
            $imageUrl = trim($_POST['image_url'] ?? '');
            $details = [
                'specialty' => $category,
                'experience' => trim($_POST['experience'] ?? ''),
                'gear' => trim($_POST['gear'] ?? ''),
                'deliverables' => trim($_POST['deliverables'] ?? ''),
                'duration' => trim($_POST['duration'] ?? ''),
                'spec' => trim($_POST['spec'] ?? ''),
                'sensor' => trim($_POST['sensor'] ?? ''),
                'videoSpec' => trim($_POST['video_spec'] ?? ''),
                'mount' => trim($_POST['mount'] ?? ''),
                'iso' => trim($_POST['iso'] ?? ''),
                'weight' => trim($_POST['weight'] ?? ''),
                'focal' => trim($_POST['focal'] ?? ''),
                'aperture' => trim($_POST['aperture'] ?? ''),
                'filter' => trim($_POST['filter'] ?? ''),
                'usage' => trim($_POST['usage'] ?? ''),
                'badge' => trim($_POST['badge'] ?? ''),
                'rating' => '5.0',
                'jobs' => 0,
                'reviews' => 0
            ];

            if (!in_array($type, array_keys($catalogTypes), true) ||
                $name === '' || $price === false || $price < 0 ||
                $stock === false || $stock < 0) {
                $message = 'Periksa kembali jenis, nama, harga, dan stok katalog.';
                $messageType = 'error';
            } else {
                if (!empty($_FILES['catalog_image']['name']) &&
                    is_uploaded_file($_FILES['catalog_image']['tmp_name'])) {
                    $allowed = ['image/jpeg'=>'jpg','image/png'=>'png','image/webp'=>'webp'];
                    $mime = mime_content_type($_FILES['catalog_image']['tmp_name']);
                    if (isset($allowed[$mime]) && $_FILES['catalog_image']['size'] <= 5*1024*1024) {
                        $uploadDir = __DIR__ . '/uploads/catalog';
                        if (!is_dir($uploadDir)) mkdir($uploadDir, 0755, true);
                        $fileName = bin2hex(random_bytes(12)) . '.' . $allowed[$mime];
                        if (move_uploaded_file($_FILES['catalog_image']['tmp_name'], $uploadDir . '/' . $fileName)) {
                            $imageUrl = 'uploads/catalog/' . $fileName;
                        }
                    } else {
                        $message = 'Foto harus JPG, PNG, atau WEBP dengan ukuran maksimal 5 MB.';
                        $messageType = 'error';
                    }
                }
                if ($messageType !== 'error') {
                    $json = json_encode($details, JSON_UNESCAPED_UNICODE);
                    if ($id > 0) {
                        $st = $pdo->prepare("UPDATE catalog_items SET item_type=?,name=?,brand=?,category=?,description=?,price=?,image_url=?,stock=?,is_available=?,details_json=? WHERE id=?");
                        $st->execute([$type,$name,$brand,$category,$description,$price,$imageUrl,$stock,$available,$json,$id]);
                        $message = 'Data katalog berhasil diperbarui.';
                    } else {
                        $st = $pdo->prepare("INSERT INTO catalog_items (item_type,name,brand,category,description,price,image_url,stock,is_available,details_json) VALUES (?,?,?,?,?,?,?,?,?,?)");
                        $st->execute([$type,$name,$brand,$category,$description,$price,$imageUrl,$stock,$available,$json]);
                        $message = 'Data katalog berhasil ditambahkan dan tersedia melalui API.';
                    }
                    $messageType = 'success';
                }
            }
        }
        if ($messageType === 'success') {
            header('Location: kasir.php#tab-catalog');
            exit;
        }
    }

    if (isset($_GET['edit_catalog'])) {
        $st = $pdo->prepare("SELECT * FROM catalog_items WHERE id=?");
        $st->execute([(int)$_GET['edit_catalog']]);
        $catalogEdit = $st->fetch() ?: null;
        if ($catalogEdit && !empty($catalogEdit['details_json'])) {
            $catalogEditDetails = json_decode($catalogEdit['details_json'], true) ?: [];
        }
    }
    $catalogRows = $pdo->query("SELECT * FROM catalog_items ORDER BY item_type, updated_at DESC")->fetchAll();
}


/* ==========================================
   LOGOUT KASIR
========================================== */

if (isset($_GET['logout'])) {

    $_SESSION = [];

    if (ini_get('session.use_cookies')) {

        $params = session_get_cookie_params();

        setcookie(
            session_name(),
            '',
            time() - 42000,
            $params['path'],
            $params['domain'],
            $params['secure'],
            $params['httponly']
        );
    }

    session_destroy();

    header('Location: kasir.php');
    exit;
}

/* ==========================================
   LOGIN KASIR
========================================== */

if (
    $_SERVER['REQUEST_METHOD'] === 'POST' &&
    isset($_POST['login_pin'])
) {
    verify_csrf();
    $now = time();
    if (empty($_SESSION['login_attempts']) || !is_array($_SESSION['login_attempts'])) {
        $_SESSION['login_attempts'] = [];
    }
    $_SESSION['login_attempts'] = array_values(array_filter(
        $_SESSION['login_attempts'], function ($t) use ($now) { return ($now - $t) < 900; }
    ));
    $inputPin = (string)$_POST['login_pin'];

    if (count($_SESSION['login_attempts']) >= 5) {
        $message = 'Terlalu banyak percobaan login. Coba lagi dalam 15 menit.';
        $messageType = 'error';
    } elseif (hash_equals($KASIR_PIN, $inputPin)) {
        $_SESSION['login_attempts'] = [];

        session_regenerate_id(true);

        $_SESSION['picrent_kasir'] = true;

        header('Location: kasir.php');
        exit;

    } else {
        $_SESSION['login_attempts'][] = $now;
        $message = 'PIN kasir salah. Silakan coba kembali.';
        $messageType = 'error';
    }
}

/* ==========================================
   PROSES SETELAH LOGIN
========================================== */

if (!empty($_SESSION['picrent_kasir'])) {
    if ($_SERVER['REQUEST_METHOD'] === 'POST' &&
        (isset($_POST['mark_paid']) || isset($_POST['send_chat_reply']))) {
        verify_csrf();
    }

    /* ======================================
       OTOMATIS MENGUBAH QRIS KEDALUWARSA
    ====================================== */

    $pdo->exec("
        UPDATE bookings
        SET payment_status = 'KEDALUWARSA'
        WHERE payment_method = 'QRIS'
        AND payment_status IN (
            'MENUNGGU_PEMBAYARAN',
            'MENUNGGU_VERIFIKASI'
        )
        AND expires_at IS NOT NULL
        AND expires_at <= NOW()
    ");

    /* ======================================
       KONFIRMASI PEMBAYARAN
    ====================================== */

    if (
        $_SERVER['REQUEST_METHOD'] === 'POST' &&
        isset($_POST['mark_paid'])
    ) {

        $code = trim($_POST['booking_code'] ?? '');

        if ($code !== '') {

            /*
             * Aturan konfirmasi:
             *
             * TUNAI:
             * MENUNGGU_PEMBAYARAN -> LUNAS
             *
             * QRIS:
             * MENUNGGU_VERIFIKASI -> LUNAS
             *
             * QRIS tidak boleh langsung dikonfirmasi
             * sebelum pelanggan mengirim notifikasi.
             */

            $stmt = $pdo->prepare("
                UPDATE bookings
                SET
                    payment_status = 'LUNAS',
                    paid_at = NOW()
                WHERE booking_code = ?
                AND (
                    (
                        payment_method = 'TUNAI'
                        AND payment_status = 'MENUNGGU_PEMBAYARAN'
                    )
                    OR
                    (
                        payment_method = 'QRIS'
                        AND payment_status = 'MENUNGGU_VERIFIKASI'
                    )
                )
            ");

            $stmt->execute([$code]);

            if ($stmt->rowCount() > 0) {

                $message = "Pembayaran booking $code berhasil dikonfirmasi LUNAS.";
                $messageType = 'success';

            } else {

                $message = 'Booking tidak ditemukan, sudah diproses, kedaluwarsa, atau belum memenuhi syarat konfirmasi.';
                $messageType = 'error';
            }

        } else {

            $message = 'Kode booking tidak boleh kosong.';
            $messageType = 'error';
        }
    }
}

/* ==========================================
   AMBIL DATA PESANAN
========================================== */

$waitingBookings = [];
$paidBookings = [];
$expiredBookings = [];

if (!empty($_SESSION['picrent_kasir'])) {

    // Pesanan menunggu pembayaran atau verifikasi.
    $waitingBookings = $pdo->query("
        SELECT *
        FROM bookings
        WHERE payment_status IN (
            'MENUNGGU_PEMBAYARAN',
            'MENUNGGU_VERIFIKASI'
        )
        ORDER BY created_at DESC
    ")->fetchAll();

    // Riwayat pembayaran lunas.
    $paidBookings = $pdo->query("
        SELECT *
        FROM bookings
        WHERE payment_status = 'LUNAS'
        ORDER BY paid_at DESC
        LIMIT 100
    ")->fetchAll();

    // Riwayat kedaluwarsa dan dibatalkan.
    $expiredBookings = $pdo->query("
        SELECT *
        FROM bookings
        WHERE payment_status IN (
            'KEDALUWARSA',
            'DIBATALKAN'
        )
        ORDER BY created_at DESC
        LIMIT 50
    ")->fetchAll();
}


/* ==========================================
   CHAT ADMIN - DATA DAN KIRIM BALASAN
========================================== */
$chatUsers = [];
$selectedChatUser = null;
$chatMessages = [];
$selectedChatId = isset($_GET['chat_user']) ? (int)$_GET['chat_user'] : 0;

if (!empty($_SESSION['picrent_kasir'])) {
    // Kirim balasan admin. ID user berasal dari daftar percakapan di database.
    if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['send_chat_reply'])) {
        $targetUserId = (int)($_POST['chat_user_id'] ?? 0);
        $reply = trim((string)($_POST['chat_reply'] ?? ''));

        if ($targetUserId > 0 && $reply !== '' && mb_strlen($reply) <= 5000) {
            $checkUser = $pdo->prepare("SELECT id FROM users WHERE id = ? AND role = 'customer' LIMIT 1");
            $checkUser->execute([$targetUserId]);
            if ($checkUser->fetch()) {
                $insert = $pdo->prepare("
                    INSERT INTO chat_messages (user_id, sender, message, created_at, updated_at)
                    VALUES (?, 'admin', ?, NOW(), NOW())
                ");
                $insert->execute([$targetUserId, $reply]);
                header('Location: kasir.php?chat_user=' . $targetUserId . '#chat-admin');
                exit;
            }
        }
        $message = 'Balasan chat gagal dikirim. Pastikan pesan tidak kosong dan maksimal 5.000 karakter.';
        $messageType = 'error';
    }

    // Daftar akun yang pernah mengirim atau menerima pesan, urut pesan terbaru.
    $chatUsers = $pdo->query("
        SELECT u.id, u.name, u.email,
               MAX(m.created_at) AS last_message_at,
               SUM(CASE WHEN m.sender = 'customer' AND m.read_at IS NULL THEN 1 ELSE 0 END) AS unread_count,
               SUBSTRING_INDEX(
                   GROUP_CONCAT(m.message ORDER BY m.id DESC SEPARATOR '|||'),
                   '|||', 1
               ) AS last_message
        FROM users u
        INNER JOIN chat_messages m ON m.user_id = u.id
        WHERE u.role = 'customer'
        GROUP BY u.id, u.name, u.email
        ORDER BY MAX(m.id) DESC
    ")->fetchAll();

    if ($selectedChatId > 0) {
        $stmt = $pdo->prepare("SELECT id, name, email FROM users WHERE id = ? AND role = 'customer' LIMIT 1");
        $stmt->execute([$selectedChatId]);
        $selectedChatUser = $stmt->fetch();

        if ($selectedChatUser) {
            $stmt = $pdo->prepare("
                SELECT id, sender, message, read_at, created_at
                FROM chat_messages
                WHERE user_id = ?
                ORDER BY id ASC
                LIMIT 500
            ");
            $stmt->execute([$selectedChatId]);
            $chatMessages = $stmt->fetchAll();

            // Tandai pesan customer sudah dibaca admin.
            $stmt = $pdo->prepare("
                UPDATE chat_messages
                SET read_at = NOW(), updated_at = NOW()
                WHERE user_id = ? AND sender = 'customer' AND read_at IS NULL
            ");
            $stmt->execute([$selectedChatId]);
        }
    }
}


/* =====================================================
   FITUR TAMBAHAN: PENCARIAN, STOK, LAPORAN, NOTIFIKASI
===================================================== */
$bookingSearch = trim((string)($_GET['booking_search'] ?? ''));
$bookingDetail = null;
$bookingSearchResults = [];
$notifications = [];
$cameraStock = ['available' => [], 'rented' => [], 'returning' => []];
$dailyRevenue = 0;
$monthlyRevenue = 0;
$successfulTransactions = 0;
$revenueChart = [];

if (!empty($_SESSION['picrent_kasir'])) {
    // Pencarian booking dan detail booking menggunakan kolom yang memang tersedia di tabel bookings.
    if ($bookingSearch !== '') {
        $like = '%' . $bookingSearch . '%';
        $st = $pdo->prepare("SELECT * FROM bookings
            WHERE booking_code LIKE ? OR customer_name LIKE ? OR phone LIKE ? OR email LIKE ?
            ORDER BY created_at DESC LIMIT 50");
        $st->execute([$like, $like, $like, $like]);
        $bookingSearchResults = $st->fetchAll();
    }

    if (!empty($_GET['detail_booking'])) {
        $st = $pdo->prepare("SELECT * FROM bookings WHERE booking_code = ? LIMIT 1");
        $st->execute([trim((string)$_GET['detail_booking'])]);
        $bookingDetail = $st->fetch() ?: null;
    }

    // Notifikasi dari booking yang menunggu pembayaran/verifikasi dan booking yang dibuat hari ini.
    $notifications = $pdo->query("
        SELECT booking_code, customer_name, payment_status, created_at, total
        FROM bookings
        WHERE payment_status IN ('MENUNGGU_PEMBAYARAN','MENUNGGU_VERIFIKASI')
        ORDER BY created_at DESC LIMIT 8
    ")->fetchAll();

    // Ringkasan stok berbasis booking lunas. Ini bukan jumlah unit fisik inventaris.
    $today = date('Y-m-d');
    $st = $pdo->prepare("
        SELECT camera_name, camera_brand, booking_code, start_date, return_date, customer_name
        FROM bookings
        WHERE payment_status = 'LUNAS'
          AND start_date <= ? AND return_date >= ?
        ORDER BY return_date ASC
    ");
    $st->execute([$today, $today]);
    $cameraStock['rented'] = $st->fetchAll();

    $st = $pdo->prepare("
        SELECT camera_name, camera_brand, booking_code, start_date, return_date, customer_name
        FROM bookings
        WHERE payment_status = 'LUNAS' AND return_date = ?
        ORDER BY return_date ASC
    ");
    $st->execute([$today]);
    $cameraStock['returning'] = $st->fetchAll();

    // Nama kamera yang tercatat tetapi tidak sedang memiliki booking aktif.
    $allCameras = $pdo->query("
        SELECT camera_name, MAX(camera_brand) AS camera_brand
        FROM bookings
        WHERE camera_name IS NOT NULL AND camera_name <> ''
        GROUP BY camera_name
        ORDER BY camera_name
    ")->fetchAll();
    $activeNames = array_column($cameraStock['rented'], 'camera_name');
    foreach ($allCameras as $cam) {
        if (!in_array($cam['camera_name'], $activeNames, true)) {
            $cameraStock['available'][] = $cam;
        }
    }

    // Laporan hanya menghitung transaksi yang sudah LUNAS.
    $st = $pdo->prepare("SELECT COALESCE(SUM(total),0) FROM bookings WHERE payment_status='LUNAS' AND DATE(paid_at)=?");
    $st->execute([$today]);
    $dailyRevenue = (int)$st->fetchColumn();

    $st = $pdo->query("SELECT COALESCE(SUM(total),0) FROM bookings
        WHERE payment_status='LUNAS' AND YEAR(paid_at)=YEAR(CURDATE()) AND MONTH(paid_at)=MONTH(CURDATE())");
    $monthlyRevenue = (int)$st->fetchColumn();

    $st = $pdo->query("SELECT COUNT(*) FROM bookings WHERE payment_status='LUNAS'");
    $successfulTransactions = (int)$st->fetchColumn();

    $revenueChart = $pdo->query("
        SELECT DATE(paid_at) AS day, SUM(total) AS revenue
        FROM bookings
        WHERE payment_status='LUNAS' AND paid_at >= DATE_SUB(CURDATE(), INTERVAL 6 DAY)
        GROUP BY DATE(paid_at) ORDER BY day ASC
    ")->fetchAll();

    // Ekspor CSV yang kompatibel dengan Excel.
    if (isset($_GET['export']) && $_GET['export'] === 'excel') {
        header('Content-Type: text/csv; charset=UTF-8');
        header('Content-Disposition: attachment; filename="laporan-picrent-' . date('Y-m-d') . '.csv"');
        echo "\xEF\xBB\xBF";
        $out = fopen('php://output', 'w');
        fputcsv($out, ['Kode Booking','Nama Penyewa','Kamera','Tanggal Sewa','Tanggal Kembali','Metode','Total','Waktu Lunas']);
        $rows = $pdo->query("SELECT booking_code, customer_name, camera_name, start_date, return_date, payment_method, total, paid_at
            FROM bookings WHERE payment_status='LUNAS' ORDER BY paid_at DESC")->fetchAll();
        foreach ($rows as $row) {
            foreach ($row as $key => $value) {
                $value = (string)$value;
                if (preg_match('/^[=+@\\-\\t\\r]/', $value)) $value = "'" . $value;
                $row[$key] = $value;
            }
            fputcsv($out, $row);
        }
        fclose($out);
        exit;
    }
}

?>

<!DOCTYPE html>
<html lang="id">

<head>

    <meta charset="UTF-8">

    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Kasir PicRent</title>

    <style>

        * {
            box-sizing: border-box;
        }

        body {
            font-family: Arial, sans-serif;
            background: #f7f5fc;
            margin: 0;
            padding: 25px;
            color: #201b35;
        }

        .wrap {
            max-width: 1250px;
            margin: auto;
        }

        h1 {
            color: #6038e8;
            margin-bottom: 5px;
        }

        h2 {
            color: #281b50;
        }

        .subtitle {
            color: #89859e;
            margin-bottom: 25px;
        }

        .box {
            background: white;
            padding: 22px;
            border-radius: 16px;
            box-shadow: 0 4px 20px rgba(36, 19, 74, 0.07);
            margin: 20px 0;
        }

        .login-box {
            max-width: 420px;
            margin: 70px auto;
        }

        input {
            width: 100%;
            padding: 13px;
            margin: 10px 0;
            border: 1px solid #ddd;
            border-radius: 9px;
            font-size: 15px;
        }

        button {
            padding: 11px 16px;
            border-radius: 9px;
            border: none;
            background: #6038e8;
            color: white;
            cursor: pointer;
            font-weight: bold;
        }

        button:hover {
            background: #4825c7;
        }

        .logout {
            display: inline-block;
            padding: 10px 16px;
            background: #eee8ff;
            color: #6038e8;
            text-decoration: none;
            border-radius: 8px;
            font-weight: bold;
            margin-left: 10px;
        }

        .msg {
            padding: 14px;
            border-radius: 9px;
            margin: 15px 0;
        }

        .success {
            background: #dcfce7;
            color: #166534;
        }

        .error {
            background: #fee2e2;
            color: #991b1b;
        }

        .info {
            background: #eee8ff;
            color: #6038e8;
        }

        .tablewrap {
            width: 100%;
            overflow-x: auto;
        }

        table {
            width: 100%;
            min-width: 950px;
            border-collapse: collapse;
        }

        th,
        td {
            text-align: left;
            padding: 13px 11px;
            border-bottom: 1px solid #eee;
            font-size: 13px;
            vertical-align: top;
        }

        th {
            background: #f0ebff;
            color: #6038e8;
        }

        tr:hover td {
            background: #faf9ff;
        }

        .status {
            display: inline-block;
            padding: 6px 9px;
            border-radius: 20px;
            font-size: 11px;
            font-weight: bold;
        }

        .waiting {
            background: #fff4cc;
            color: #946200;
        }

        .paid {
            background: #dcfce7;
            color: #166534;
        }

        .expired {
            background: #fee2e2;
            color: #991b1b;
        }

        .btn-paid {
            background: #16a34a;
            white-space: nowrap;
        }

        .btn-paid:hover {
            background: #15803d;
        }

        .empty {
            text-align: center;
            color: #89859e;
            padding: 25px;
        }

        .stats {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 15px;
            margin: 20px 0;
        }

        .stat-card {
            background: white;
            border-radius: 14px;
            padding: 20px;
            box-shadow: 0 4px 20px rgba(36, 19, 74, 0.05);
        }

        .stat-card strong {
            display: block;
            font-size: 25px;
            color: #6038e8;
            margin-top: 8px;
        }

        .payment-note {
            background: #f0ebff;
            color: #6038e8;
            padding: 14px;
            border-radius: 10px;
            line-height: 1.6;
            margin: 15px 0;
        }


        .chat-layout { display:grid; grid-template-columns: minmax(240px,  .85fr) minmax(0, 2fr); gap:16px; }
        .chat-list { max-height:560px; overflow:auto; }
        .chat-user { display:block; padding:13px; border-bottom:1px solid #eee; color:#281b50; text-decoration:none; border-radius:9px; }
        .chat-user:hover, .chat-user.active { background:#f0ebff; }
        .chat-user small { display:block; color:#89859e; margin-top:4px; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; }
        .unread { display:inline-block; background:#6038e8; color:white; border-radius:20px; padding:2px 7px; font-size:11px; margin-left:5px; }
        .chat-thread { min-height:350px; max-height:480px; overflow:auto; padding:14px; background:#f8f7fc; border-radius:12px; }
        .chat-bubble { max-width:78%; padding:11px 14px; border-radius:14px; margin:8px 0; line-height:1.45; white-space:pre-wrap; overflow-wrap:anywhere; }
        .chat-bubble.customer { background:white; color:#262238; margin-right:auto; }
        .chat-bubble.admin { background:#6038e8; color:white; margin-left:auto; }
        .chat-time { display:block; font-size:10px; opacity:.7; margin-top:5px; text-align:right; }
        .chat-compose { display:flex; gap:9px; align-items:flex-end; margin-top:12px; }
        .chat-compose textarea { width:100%; min-height:48px; max-height:130px; padding:12px; border:1px solid #ddd; border-radius:10px; font:inherit; resize:vertical; }
        .chat-compose button { min-height:46px; }
        @media(max-width:700px) { .chat-layout { grid-template-columns:1fr; } .chat-list { max-height:230px; } .chat-thread { max-height:420px; } }


        /* Dashboard ringkas: navigasi tab mengurangi scroll panjang */
        .topbar { display:flex; justify-content:space-between; align-items:center; gap:16px; flex-wrap:wrap; margin:10px 0 18px; }
        .topbar p { margin:0; }
        .dashboard-nav { display:flex; gap:8px; flex-wrap:wrap; padding:8px; background:#fff; border:1px solid #eee8ff; border-radius:14px; box-shadow:0 3px 14px rgba(36,19,74,.04); position:sticky; top:8px; z-index:20; }
        .dashboard-nav button { background:#f3efff; color:#6038e8; padding:10px 14px; }
        .dashboard-nav button.active, .dashboard-nav button:hover { background:#6038e8; color:#fff; }
        .dashboard-section { display:none; }
        .dashboard-section.active { display:block; }
        .dashboard-section .box { margin-top:14px; }
        .section-heading { display:flex; align-items:center; justify-content:space-between; gap:12px; flex-wrap:wrap; }
        .section-heading h2 { margin:0 0 8px; }
        .chat-layout { grid-template-columns:minmax(250px, .82fr) minmax(0, 1.8fr); align-items:stretch; }
        .chat-panel { border:1px solid #eeeaf7; border-radius:13px; padding:12px; min-width:0; }
        .chat-list { max-height: min(62vh, 560px); overflow:auto; }
        .chat-thread { height:min(54vh, 490px); min-height:280px; max-height:none; overflow:auto; }
        .chat-search { display:flex; gap:7px; align-items:center; margin:10px 0 12px; }
        .chat-search input { flex:1; min-width:0; margin:0; padding:11px 12px; }
        .chat-search button { display:flex; align-items:center; gap:6px; white-space:nowrap; }
        .chat-user { margin-bottom:5px; border:1px solid transparent; }
        .chat-user.active { border-color:#d9ceff; }
        .chat-user strong { font-size:14px; }
        .chat-compose textarea { min-height:48px; max-height:100px; }
        .chat-empty-search { display:none; text-align:center; padding:20px 8px; color:#89859e; }
        .stats { margin:14px 0; }
        .stat-card { padding:15px 18px; }
        .stat-card strong { font-size:22px; }
        @media(max-width:700px) {
            .dashboard-nav { position:static; display:grid; grid-template-columns:repeat(2,minmax(0,1fr)); }
            .dashboard-nav button { width:100%; }
            .chat-layout { grid-template-columns:1fr; }
            .chat-list { max-height:220px; }
            .chat-thread { height:42vh; min-height:230px; }
            .chat-panel { padding:9px; }
        }

        @media(max-width: 700px) {

            body {
                padding: 12px;
            }

            .stats {
                grid-template-columns: 1fr;
            }

            .box {
                padding: 15px;
            }
        }


        .feature-grid{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:14px}
        .feature-card{background:#fff;border:1px solid #eee8ff;border-radius:13px;padding:16px}
        .feature-card strong{display:block;color:#6038e8;font-size:21px;margin-top:7px}
        .search-row{display:flex;gap:9px;align-items:center;flex-wrap:wrap}
        .search-row input{flex:1;min-width:220px;margin:0}
        .detail-grid{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:12px}
        .detail-item{padding:12px;background:#faf9ff;border-radius:9px;overflow-wrap:anywhere}
        .detail-item small{display:block;color:#89859e;margin-bottom:5px}
        .notice-item{padding:12px;border:1px solid #eee8ff;border-radius:10px;margin:9px 0;display:flex;justify-content:space-between;gap:12px;flex-wrap:wrap}
        .bar-chart{display:flex;align-items:flex-end;gap:12px;height:190px;padding:15px 8px;border-bottom:1px solid #ddd}
        .bar-col{flex:1;min-width:24px;text-align:center;height:100%;display:flex;flex-direction:column;justify-content:flex-end;gap:6px}
        .bar{background:linear-gradient(180deg,#8b6cf0,#6038e8);border-radius:7px 7px 0 0;min-height:3px}
        .bar-col small{font-size:10px;color:#777}
        .muted{color:#89859e;font-size:13px}
        .status-return{background:#dbeafe;color:#1d4ed8}
        .print-only{display:none}
        @media print{body{background:#fff;padding:0}.dashboard-nav,.topbar,.no-print,button,.logout{display:none!important}.dashboard-section{display:block!important}.box,.stat-card{box-shadow:none;border:1px solid #ddd;break-inside:avoid}.print-only{display:block}}
        @media(max-width:700px){.feature-grid,.detail-grid{grid-template-columns:1fr}.search-row button{width:100%}}



        /* =====================================================
           REDESAIN ADMIN PICRENT - SIDEBAR KIRI MODERN
        ===================================================== */
        body:has(.dashboard-nav) {
            background: #f5f6fb;
            padding: 0;
            color: #20243a;
            font-family: Inter, "Segoe UI", Arial, sans-serif;
        }
        body:has(.dashboard-nav) .wrap {
            width: auto;
            max-width: none;
            margin: 0;
            padding: 30px 34px 42px 286px;
        }
        body:has(.dashboard-nav) .wrap > h1,
        body:has(.dashboard-nav) .wrap > .subtitle {
            display: none;
        }
        body:has(.dashboard-nav) .dashboard-nav {
            position: fixed;
            inset: 0 auto 0 0;
            z-index: 100;
            width: 246px;
            height: 100vh;
            overflow-y: auto;
            display: flex;
            flex-direction: column;
            flex-wrap: nowrap;
            align-items: stretch;
            gap: 7px;
            padding: 27px 17px 22px;
            border: 0;
            border-right: 1px solid #ececf4;
            border-radius: 0;
            background: #fff;
            box-shadow: 8px 0 30px rgba(31, 35, 67, .035);
        }
        body:has(.dashboard-nav) .dashboard-nav::before {
            content: "PICRENT";
            display: block;
            color: #6547dc;
            font-size: 23px;
            font-weight: 850;
            letter-spacing: 1.7px;
            padding: 5px 12px 3px;
            margin-bottom: 3px;
        }
        body:has(.dashboard-nav) .dashboard-nav::after {
            content: "ADMINISTRATOR PANEL";
            display: block;
            order: 1;
            color: #a0a2b3;
            font-size: 10px;
            font-weight: 750;
            letter-spacing: 1.4px;
            padding: 18px 12px 0;
            margin-top: 12px;
            border-top: 1px solid #f0f0f5;
        }
        body:has(.dashboard-nav) .dashboard-nav button {
            position: relative;
            display: flex;
            align-items: center;
            width: 100%;
            min-height: 47px;
            padding: 0 14px;
            border: 0;
            border-radius: 12px;
            background: transparent;
            color: #73768b;
            text-align: left;
            font-size: 13px;
            font-weight: 650;
            transition: background .18s ease, color .18s ease, transform .18s ease;
        }
        body:has(.dashboard-nav) .dashboard-nav button::before {
            content: "";
            width: 7px;
            height: 7px;
            border: 2px solid currentColor;
            border-radius: 3px;
            margin-right: 13px;
            opacity: .8;
        }
        body:has(.dashboard-nav) .dashboard-nav button:hover {
            color: #6547dc;
            background: #f5f2ff;
            transform: translateX(2px);
        }
        body:has(.dashboard-nav) .dashboard-nav button.active {
            color: #fff;
            background: linear-gradient(110deg, #7355e8, #6041d2);
            box-shadow: 0 8px 18px rgba(101, 71, 220, .2);
        }
        body:has(.dashboard-nav) .dashboard-nav button.active::before {
            background: #fff;
            border-color: #fff;
        }
        body:has(.dashboard-nav) .topbar {
            min-height: 68px;
            margin: 0 0 24px;
            padding: 0 0 18px;
            border-bottom: 1px solid #e9eaf2;
        }
        body:has(.dashboard-nav) .topbar p {
            color: #252941;
            font-size: 19px;
            font-weight: 750;
        }
        body:has(.dashboard-nav) .logout {
            margin-left: auto;
            padding: 10px 16px;
            border: 1px solid #f1dfe5;
            border-radius: 10px;
            background: #fff6f7;
            color: #c14b68;
            font-size: 12px;
            transition: .2s ease;
        }
        body:has(.dashboard-nav) .logout:hover {
            background: #ffe9ee;
        }
        body:has(.dashboard-nav) .dashboard-section .box,
        body:has(.dashboard-nav) .stat-card {
            border: 1px solid #ececf4;
            border-radius: 17px;
            box-shadow: 0 7px 24px rgba(32, 36, 65, .045);
        }
        body:has(.dashboard-nav) .dashboard-section .box {
            padding: 24px;
            margin: 0 0 20px;
        }
        body:has(.dashboard-nav) h2 {
            color: #252941;
            font-size: 19px;
            font-weight: 750;
            letter-spacing: -.25px;
        }
        body:has(.dashboard-nav) h3 {
            color: #343750;
        }
        body:has(.dashboard-nav) .subtitle,
        body:has(.dashboard-nav) p {
            line-height: 1.65;
        }
        body:has(.dashboard-nav) .stats {
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 17px;
            margin: 18px 0 22px;
        }
        body:has(.dashboard-nav) .stat-card {
            position: relative;
            overflow: hidden;
            padding: 22px;
            color: #77798d;
            font-size: 13px;
            font-weight: 600;
        }
        body:has(.dashboard-nav) .stat-card::after {
            content: "";
            position: absolute;
            right: -19px;
            top: -24px;
            width: 85px;
            height: 85px;
            border-radius: 50%;
            background: #f2efff;
        }
        body:has(.dashboard-nav) .stat-card strong {
            position: relative;
            z-index: 1;
            margin-top: 13px;
            color: #6547dc;
            font-size: 29px;
        }
        body:has(.dashboard-nav) .payment-note {
            border: 1px solid #e5defe;
            border-radius: 14px;
            background: #f7f5ff;
            color: #5d4c9b;
        }
        body:has(.dashboard-nav) table {
            border-collapse: separate;
            border-spacing: 0;
        }
        body:has(.dashboard-nav) th {
            background: #f5f3fc;
            color: #6250a4;
            font-size: 11px;
            letter-spacing: .35px;
            text-transform: uppercase;
        }
        body:has(.dashboard-nav) th:first-child { border-radius: 9px 0 0 9px; }
        body:has(.dashboard-nav) th:last-child { border-radius: 0 9px 9px 0; }
        body:has(.dashboard-nav) td {
            border-bottom: 1px solid #f0f0f5;
            color: #55586d;
            line-height: 1.55;
        }
        body:has(.dashboard-nav) tr:hover td { background: #faf9ff; }
        body:has(.dashboard-nav) input,
        body:has(.dashboard-nav) textarea {
            border: 1px solid #e4e5ee;
            border-radius: 10px;
            background: #fff;
            outline: none;
        }
        body:has(.dashboard-nav) input:focus,
        body:has(.dashboard-nav) textarea:focus {
            border-color: #9b87ee;
            box-shadow: 0 0 0 3px rgba(112, 83, 224, .1);
        }
        body:has(.dashboard-nav) button:not(.dashboard-nav button) {
            border-radius: 10px;
            background: #6849dc;
        }
        body:has(.dashboard-nav) button:not(.dashboard-nav button):hover {
            background: #5436c5;
        }
        body:has(.dashboard-nav) .feature-card {
            border: 1px solid #ececf4;
            border-radius: 14px;
            background: #fff;
        }
        body:has(.dashboard-nav) .feature-card strong { color: #6547dc; }
        body:has(.dashboard-nav) .chat-panel {
            border-color: #ececf4;
            border-radius: 14px;
            background: #fff;
        }
        body:has(.dashboard-nav) .chat-thread {
            border: 1px solid #f0eff6;
            background: #f8f8fc;
        }
        body:has(.dashboard-nav) .chat-bubble.admin {
            background: #6849dc;
        }

        /* Bubble chat dibuat ringkas dan mengikuti ukuran isi pesan */
        body:has(.dashboard-nav) .chat-thread {
            display: flex;
            flex-direction: column;
            align-items: stretch;
            gap: 2px;
        }
        body:has(.dashboard-nav) .chat-thread .chat-bubble {
            display: block;
            flex: 0 0 auto;
            width: fit-content;
            max-width: min(72%, 620px);
            min-height: 0;
            height: auto;
            padding: 10px 14px;
            margin: 5px 0;
            line-height: 1.4;
            font-size: 14px;
            box-sizing: border-box;
        }
        body:has(.dashboard-nav) .chat-thread .chat-bubble.customer {
            align-self: flex-start;
            margin-right: auto;
        }
        body:has(.dashboard-nav) .chat-thread .chat-bubble.admin {
            align-self: flex-end;
            margin-left: auto;
        }
        body:has(.dashboard-nav) .chat-thread .chat-time {
            margin-top: 4px;
            font-size: 10px;
        }
        @media (max-width: 700px) {
            body:has(.dashboard-nav) .chat-thread .chat-bubble {
                max-width: 88%;
            }
        }
        body:has(.dashboard-nav) .dashboard-section.active {
            animation: sectionFade .22s ease;
        }
        @keyframes sectionFade {
            from { opacity: .55; transform: translateY(4px); }
            to { opacity: 1; transform: translateY(0); }
        }
        @media (max-width: 900px) {
            body:has(.dashboard-nav) .wrap { padding-left: 248px; padding-right: 22px; }
            body:has(.dashboard-nav) .dashboard-nav { width: 218px; }
            body:has(.dashboard-nav) .stats { grid-template-columns: repeat(2, minmax(0, 1fr)); }
        }
        @media (max-width: 680px) {
            body:has(.dashboard-nav) .wrap { padding: 16px 13px 30px; }
            body:has(.dashboard-nav) .dashboard-nav {
                position: sticky;
                inset: auto;
                width: 100%;
                height: auto;
                max-height: none;
                flex-direction: row;
                flex-wrap: nowrap;
                overflow-x: auto;
                overflow-y: hidden;
                gap: 6px;
                padding: 12px;
                margin: 0 0 18px;
                border: 1px solid #ececf4;
                border-radius: 14px;
                box-shadow: 0 4px 16px rgba(31,35,67,.04);
            }
            body:has(.dashboard-nav) .dashboard-nav::before,
            body:has(.dashboard-nav) .dashboard-nav::after { display: none; }
            body:has(.dashboard-nav) .dashboard-nav button {
                flex: 0 0 auto;
                width: auto;
                min-height: 40px;
                padding: 0 12px;
                white-space: nowrap;
                font-size: 12px;
            }
            body:has(.dashboard-nav) .dashboard-nav button::before { display: none; }
            body:has(.dashboard-nav) .topbar { min-height: 55px; margin-bottom: 17px; }
            body:has(.dashboard-nav) .topbar p { font-size: 16px; }
            body:has(.dashboard-nav) .dashboard-section .box { padding: 16px; }
            body:has(.dashboard-nav) .stats { grid-template-columns: 1fr; }
            body:has(.dashboard-nav) .chat-layout { grid-template-columns: 1fr; }
        }

    
        .catalog-form{background:#faf9ff;border:1px solid #ece8fb;border-radius:16px;padding:20px}
        .catalog-grid{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:12px}
        .catalog-grid label{display:flex;flex-direction:column;gap:6px;font-size:13px;font-weight:700;color:#4a4560}
        .catalog-grid input,.catalog-grid textarea,.catalog-grid select{width:100%;padding:11px;border:1px solid #e2def0;border-radius:9px;font:inherit;background:#fff}
        .catalog-active{display:flex;align-items:center;gap:8px;margin:15px 0;font-weight:700}
        .catalog-active input{width:auto}
        .catalog-actions{display:flex;gap:10px;align-items:center}
        @media(max-width:700px){.catalog-grid{grid-template-columns:1fr}}

    </style>

</head>

<body>

<div class="wrap">

    <h1>PicRent</h1>

    <p class="subtitle">
        Panel Administrasi dan Kasir Penyewaan Kamera
    </p>

    <?php if ($message): ?>

        <div class="msg <?= h($messageType) ?>">
            <?= h($message) ?>
        </div>

    <?php endif; ?>


    <?php if (empty($_SESSION['picrent_kasir'])): ?>

        <!-- ==================================
             HALAMAN LOGIN KASIR
        =================================== -->

        <div class="box login-box">

            <h2>Login Kasir</h2>

            <p>
                Masukkan PIN untuk mengakses panel kasir PicRent.
            </p>

            <form method="POST" action="kasir.php">\n                <?= csrf_field() ?>

                <label for="login_pin">
                    PIN Kasir
                </label>

                <input
                    type="password"
                    id="login_pin"
                    name="login_pin"
                    placeholder="Masukkan PIN kasir"
                    required
                    autocomplete="current-password"
                >

                <button type="submit" style="width:100%;">
                    Masuk ke Panel Kasir
                </button>

            </form>

        </div>


    <?php else: ?>

        <!-- ==================================
             DASHBOARD KASIR
        =================================== -->

        <div class="topbar">
            <p><strong>Selamat datang, Kasir PicRent!</strong></p>
            <a href="?logout=1" class="logout">Keluar</a>
        </div>

        <nav class="dashboard-nav" aria-label="Navigasi dashboard">
            <button type="button" class="<?= $selectedChatId > 0 ? '' : 'active' ?>" data-tab="overview">Ringkasan</button>
            <button type="button" data-tab="waiting">Menunggu</button>
            <button type="button" data-tab="history">Riwayat</button>
            <button type="button" data-tab="search">Cari Booking</button>
            <button type="button" data-tab="stock">Stok Kamera</button>
            <button type="button" data-tab="catalog">Manajemen Katalog</button>
            <button type="button" data-tab="reports">Laporan</button>
            <button type="button" data-tab="notifications">Notifikasi (<?= count($notifications) ?>)</button>
            <button type="button" class="<?= $selectedChatId > 0 ? 'active' : '' ?>" data-tab="chat">Chat Admin</button>
        </nav>


        <section class="dashboard-section <?= $selectedChatId > 0 ? '' : 'active' ?>" id="tab-overview">
        <div class="payment-note">

            <strong>Informasi konfirmasi pembayaran</strong><br>

            QRIS hanya dapat dikonfirmasi setelah statusnya
            <strong>MENUNGGU_VERIFIKASI</strong> dan transaksi
            benar-benar sudah diperiksa.

            Pembayaran tunai dapat dikonfirmasi setelah uang
            diterima oleh kasir.

        </div>


        <!-- RINGKASAN PESANAN -->

        <div class="stats">

            <div class="stat-card">
                Pesanan Menunggu
                <strong><?= count($waitingBookings) ?></strong>
            </div>

            <div class="stat-card">
                Pembayaran Lunas
                <strong><?= count($paidBookings) ?></strong>
            </div>

            <div class="stat-card">
                Kedaluwarsa / Batal
                <strong><?= count($expiredBookings) ?></strong>
            </div>

        </div>


        </section>

        <section class="dashboard-section" id="tab-waiting">
        <!-- ==================================
             PESANAN MENUNGGU PEMBAYARAN
        =================================== -->

        <div class="box">

            <h2>Pesanan Menunggu Pembayaran</h2>

            <p>
                Periksa pesanan dan pastikan pembayaran benar-benar
                diterima sebelum menekan tombol Konfirmasi Lunas.
            </p>

            <div class="tablewrap">

                <table>

                    <thead>

                        <tr>
                            <th>Kode Booking</th>
                            <th>Data Penyewa</th>
                            <th>Kamera</th>
                            <th>Lokasi Pengambilan</th>
                            <th>Tanggal Sewa</th>
                            <th>Jam</th>
                            <th>Metode</th>
                            <th>Total</th>
                            <th>Status</th>
                            <th>Aksi</th>
                        </tr>

                    </thead>

                    <tbody>

                    <?php if ($waitingBookings): ?>

                        <?php foreach ($waitingBookings as $r): ?>

                            <tr>

                                <td>
                                    <strong>
                                        <?= h($r['booking_code']) ?>
                                    </strong>
                                </td>

                                <td>
                                    <?= h($r['customer_name']) ?>
                                    <br>
                                    <?= h($r['phone']) ?>
                                    <br>
                                    <?= h($r['email']) ?>
                                </td>

                                <td>
                                    <?= h($r['camera_name']) ?>
                                    <br>
                                    <?= h($r['camera_brand'] ?? '-') ?>
                                </td>

                                <td>
                                    <?= h($r['pickup_city']) ?>
                                    <br>
                                    <?= h($r['pickup_address']) ?>
                                </td>

                                <td>
                                    <?= h($r['start_date']) ?>
                                    <br>
                                    s.d.
                                    <?= h($r['return_date']) ?>
                                </td>

                                <td>
                                    <?= h($r['pickup_time']) ?>
                                </td>

                                <td>
                                    <?= h($r['payment_method']) ?>
                                </td>

                                <td>
                                    <strong>
                                        <?= rupiah($r['total']) ?>
                                    </strong>
                                </td>

                                <td>
                                    <span class="status waiting">
                                        <?= h($r['payment_status']) ?>
                                    </span>
                                </td>

                                <td>

                                    <form
                                        method="POST"
                                        action="kasir.php"
                                        onsubmit="return confirm('Pastikan uang sudah benar-benar diterima atau transaksi QRIS telah diverifikasi. Konfirmasi pembayaran ini?')"
                                    >
                                        <?= csrf_field() ?>
                                        <input
                                            type="hidden"
                                            name="booking_code"
                                            value="<?= h($r['booking_code']) ?>"
                                        >

                                        <button
                                            type="submit"
                                            name="mark_paid"
                                            value="1"
                                            class="btn-paid"
                                        >
                                            Konfirmasi Lunas
                                        </button>

                                    </form>

                                </td>

                            </tr>

                        <?php endforeach; ?>

                    <?php else: ?>

                        <tr>
                            <td colspan="10" class="empty">
                                Belum ada pesanan yang menunggu pembayaran.
                            </td>
                        </tr>

                    <?php endif; ?>

                    </tbody>

                </table>

            </div>

        </div>


        </section>

        <section class="dashboard-section" id="tab-history">
        <!-- ==================================
             RIWAYAT PEMBAYARAN LUNAS
        =================================== -->

        <div class="box">

            <h2>Riwayat Pembayaran Lunas</h2>

            <div class="tablewrap">

                <table>

                    <thead>

                        <tr>
                            <th>Kode Booking</th>
                            <th>Nama Penyewa</th>
                            <th>Kamera</th>
                            <th>Jumlah Hari</th>
                            <th>Metode</th>
                            <th>Total Pembayaran</th>
                            <th>Waktu Lunas</th>
                            <th>Status</th>
                        </tr>

                    </thead>

                    <tbody>

                    <?php if ($paidBookings): ?>

                        <?php foreach ($paidBookings as $r): ?>

                            <tr>

                                <td>
                                    <strong>
                                        <?= h($r['booking_code']) ?>
                                    </strong>
                                </td>

                                <td>
                                    <?= h($r['customer_name']) ?>
                                </td>

                                <td>
                                    <?= h($r['camera_name']) ?>
                                </td>

                                <td>
                                    <?= h($r['rental_days']) ?> hari
                                </td>

                                <td>
                                    <?= h($r['payment_method']) ?>
                                </td>

                                <td>
                                    <strong>
                                        <?= rupiah($r['total']) ?>
                                    </strong>
                                </td>

                                <td>
                                    <?= h($r['paid_at']) ?>
                                </td>

                                <td>
                                    <span class="status paid">
                                        LUNAS
                                    </span>
                                </td>

                            </tr>

                        <?php endforeach; ?>

                    <?php else: ?>

                        <tr>
                            <td colspan="8" class="empty">
                                Belum ada pembayaran lunas.
                            </td>
                        </tr>

                    <?php endif; ?>

                    </tbody>

                </table>

            </div>

        </div>


        <!-- ==================================
             RIWAYAT KEDALUWARSA / DIBATALKAN
        =================================== -->

        <div class="box">

            <h2>Pesanan Kedaluwarsa / Dibatalkan</h2>

            <div class="tablewrap">

                <table>

                    <thead>

                        <tr>
                            <th>Kode Booking</th>
                            <th>Nama Penyewa</th>
                            <th>Kamera</th>
                            <th>Metode</th>
                            <th>Total</th>
                            <th>Status</th>
                            <th>Tanggal Pesanan</th>
                        </tr>

                    </thead>

                    <tbody>

                    <?php if ($expiredBookings): ?>

                        <?php foreach ($expiredBookings as $r): ?>

                            <tr>

                                <td>
                                    <?= h($r['booking_code']) ?>
                                </td>

                                <td>
                                    <?= h($r['customer_name']) ?>
                                </td>

                                <td>
                                    <?= h($r['camera_name']) ?>
                                </td>

                                <td>
                                    <?= h($r['payment_method']) ?>
                                </td>

                                <td>
                                    <?= rupiah($r['total']) ?>
                                </td>

                                <td>
                                    <span class="status expired">
                                        <?= h($r['payment_status']) ?>
                                    </span>
                                </td>

                                <td>
                                    <?= h($r['created_at']) ?>
                                </td>

                            </tr>

                        <?php endforeach; ?>

                    <?php else: ?>

                        <tr>
                            <td colspan="7" class="empty">
                                Belum ada pesanan kedaluwarsa atau dibatalkan.
                            </td>
                        </tr>

                    <?php endif; ?>

                    </tbody>

                </table>

            </div>

        </div>


        </section>


        <section class="dashboard-section" id="tab-search">
            <div class="box">
                <h2>Pencarian Booking</h2>
                <p>Cari booking menggunakan kode booking, nama, nomor telepon, atau email penyewa.</p>
                <form method="GET" action="kasir.php" class="search-row">
                    <input type="search" name="booking_search" value="<?= h($bookingSearch) ?>" placeholder="Contoh: BKG001 / nama / nomor telepon / email">
                    <button type="submit">Cari Booking</button>
                </form>
                <?php if ($bookingSearch !== ''): ?>
                    <h3>Hasil pencarian (<?= count($bookingSearchResults) ?>)</h3>
                    <div class="tablewrap"><table>
                        <thead><tr><th>Kode</th><th>Penyewa</th><th>Kamera</th><th>Tanggal Sewa</th><th>Total</th><th>Status</th><th>Detail</th></tr></thead>
                        <tbody>
                        <?php foreach ($bookingSearchResults as $b): ?>
                            <tr>
                                <td><?= h($b['booking_code']) ?></td><td><?= h($b['customer_name']) ?><br><?= h($b['phone']) ?><br><?= h($b['email']) ?></td>
                                <td><?= h($b['camera_name']) ?></td><td><?= h($b['start_date']) ?> s.d. <?= h($b['return_date']) ?></td>
                                <td><?= rupiah($b['total']) ?></td><td><?= h($b['payment_status']) ?></td>
                                <td><a href="kasir.php?detail_booking=<?= rawurlencode($b['booking_code']) ?>&booking_search=<?= rawurlencode($bookingSearch) ?>#tab-search">Lihat detail</a></td>
                            </tr>
                        <?php endforeach; ?>
                        <?php if (!$bookingSearchResults): ?><tr><td colspan="7" class="empty">Booking tidak ditemukan.</td></tr><?php endif; ?>
                        </tbody>
                    </table></div>
                <?php endif; ?>
            </div>
            <?php if ($bookingDetail): ?>
            <div class="box">
                <div class="section-heading"><h2>Detail Booking: <?= h($bookingDetail['booking_code']) ?></h2><a href="kasir.php?booking_search=<?= rawurlencode($bookingSearch) ?>#tab-search">Tutup detail</a></div>
                <div class="detail-grid">
                    <div class="detail-item"><small>Nama penyewa</small><strong><?= h($bookingDetail['customer_name'] ?? '-') ?></strong></div>
                    <div class="detail-item"><small>Nomor telepon</small><strong><?= h($bookingDetail['phone'] ?? '-') ?></strong></div>
                    <div class="detail-item"><small>Email</small><strong><?= h($bookingDetail['email'] ?? '-') ?></strong></div>
                    <div class="detail-item"><small>Kamera</small><strong><?= h($bookingDetail['camera_name'] ?? '-') ?> · <?= h($bookingDetail['camera_brand'] ?? '-') ?></strong></div>
                    <div class="detail-item"><small>Durasi sewa</small><strong><?= h($bookingDetail['rental_days'] ?? '-') ?> hari</strong></div>
                    <div class="detail-item"><small>Tanggal sewa</small><strong><?= h($bookingDetail['start_date'] ?? '-') ?> s.d. <?= h($bookingDetail['return_date'] ?? '-') ?></strong></div>
                    <div class="detail-item"><small>Lokasi pengambilan</small><strong><?= h($bookingDetail['pickup_city'] ?? '-') ?>, <?= h($bookingDetail['pickup_address'] ?? '-') ?></strong></div>
                    <div class="detail-item"><small>Jam pengambilan</small><strong><?= h($bookingDetail['pickup_time'] ?? '-') ?></strong></div>
                    <div class="detail-item"><small>Metode pembayaran</small><strong><?= h($bookingDetail['payment_method'] ?? '-') ?></strong></div>
                    <div class="detail-item"><small>Total</small><strong><?= rupiah($bookingDetail['total'] ?? 0) ?></strong></div>
                    <div class="detail-item"><small>Status pembayaran</small><strong><?= h($bookingDetail['payment_status'] ?? '-') ?></strong></div>
                    <div class="detail-item"><small>Dibuat / dibayar</small><strong><?= h($bookingDetail['created_at'] ?? '-') ?> / <?= h($bookingDetail['paid_at'] ?? '-') ?></strong></div>
                </div>
                <h3>Riwayat status yang tersedia</h3>
                <p class="muted">Status saat ini: <strong><?= h($bookingDetail['payment_status'] ?? '-') ?></strong>. Waktu dibuat: <?= h($bookingDetail['created_at'] ?? '-') ?>. Waktu lunas: <?= h($bookingDetail['paid_at'] ?? 'Belum lunas') ?>.</p>
                <p class="muted">Tabel booking saat ini tidak menyediakan tabel log perubahan status, sehingga riwayat perubahan status terdahulu tidak dapat ditampilkan.</p>
            </div>
            <?php elseif (!empty($_GET['detail_booking'])): ?>
                <div class="box msg error">Detail booking tidak ditemukan.</div>
            <?php endif; ?>
        </section>

        <section class="dashboard-section" id="tab-stock">
            <div class="box">
                <h2>Manajemen Stok Kamera</h2>
                <p class="muted">Status dihitung dari booking berstatus LUNAS yang tanggal sewanya mencakup hari ini. Daftar tersedia berarti nama kamera tersebut tidak memiliki booking aktif, bukan verifikasi jumlah unit fisik.</p>
                <div class="feature-grid">
                    <div class="feature-card">Kamera terdata tidak sedang disewa<strong><?= count($cameraStock['available']) ?></strong></div>
                    <div class="feature-card">Sedang disewa hari ini<strong><?= count($cameraStock['rented']) ?></strong></div>
                    <div class="feature-card">Jadwal pengembalian hari ini<strong><?= count($cameraStock['returning']) ?></strong></div>
                </div>
            </div>
            <?php foreach (['available'=>'Kamera Tersedia (berdasarkan booking)','rented'=>'Kamera Sedang Disewa','returning'=>'Kamera Sedang Dikembalikan'] as $stockKey=>$stockTitle): ?>
            <div class="box">
                <h2><?= h($stockTitle) ?></h2>
                <div class="tablewrap"><table><thead><tr><th>Kamera</th><th>Booking</th><th>Penyewa</th><th>Mulai</th><th>Kembali</th></tr></thead><tbody>
                <?php if ($cameraStock[$stockKey]): foreach ($cameraStock[$stockKey] as $cam): ?>
                    <tr><td><?= h($cam['camera_name'] ?? '-') ?> <?= h($cam['camera_brand'] ?? '') ?></td><td><?= h($cam['booking_code'] ?? '-') ?></td><td><?= h($cam['customer_name'] ?? '-') ?></td><td><?= h($cam['start_date'] ?? '-') ?></td><td><?= h($cam['return_date'] ?? '-') ?></td></tr>
                <?php endforeach; else: ?><tr><td colspan="5" class="empty">Tidak ada data untuk kategori ini.</td></tr><?php endif; ?>
                </tbody></table></div>
            </div>
            <?php endforeach; ?>
            <div class="box"><strong>Pencegahan booking ganda:</strong> pemeriksaan ketersediaan harus diterapkan juga pada proses pembuatan booking pelanggan. Halaman kasir ini hanya membaca data booking yang sudah tersimpan; tanpa ID unit kamera dan tabel inventaris, sistem belum dapat menjamin pencegahan sewa ganda untuk unit fisik yang sama.</div>
        </section>

        <section class="dashboard-section" id="tab-reports">
            <div class="box">
                <div class="section-heading"><h2>Laporan Keuangan</h2><div class="no-print"><a href="kasir.php?export=excel">Unduh Excel (CSV)</a> · <button type="button" onclick="window.print()">Cetak / Simpan PDF</button></div></div>
                <div class="feature-grid">
                    <div class="feature-card">Pendapatan hari ini<strong><?= rupiah($dailyRevenue) ?></strong></div>
                    <div class="feature-card">Pendapatan bulan ini<strong><?= rupiah($monthlyRevenue) ?></strong></div>
                    <div class="feature-card">Transaksi berhasil<strong><?= number_format($successfulTransactions,0,',','.') ?></strong></div>
                </div>
                <h3>Grafik pendapatan 7 hari terakhir</h3>
                <?php $maxRevenue = max(array_map(function($x){return (int)$x['revenue'];}, $revenueChart) ?: [0]); ?>
                <div class="bar-chart">
                    <?php if ($revenueChart): foreach ($revenueChart as $point): $height = $maxRevenue > 0 ? max(3, ((int)$point['revenue'] / $maxRevenue) * 145) : 3; ?>
                        <div class="bar-col"><small><?= rupiah($point['revenue']) ?></small><div class="bar" style="height:<?= (float)$height ?>px"></div><small><?= h(date('d/m',strtotime($point['day']))) ?></small></div>
                    <?php endforeach; else: ?><p class="empty">Belum ada pendapatan lunas dalam 7 hari terakhir.</p><?php endif; ?>
                </div>
                <p class="muted">Laporan menghitung transaksi dengan payment_status LUNAS dan waktu paid_at. Ekspor Excel berupa CSV yang dapat dibuka menggunakan Microsoft Excel. Untuk PDF gunakan Cetak lalu pilih Save as PDF.</p>
            </div>
        </section>

        
        <section class="dashboard-section" id="tab-catalog">
            <div class="box">
                <div class="section-heading"><div><h2>Manajemen Produk & Layanan</h2><p>Tambahkan fotografer, videografer, kamera, dan lensa. Data akan dibaca aplikasi melalui catalog_api.php.</p></div></div>
                <form method="POST" enctype="multipart/form-data" class="catalog-form">
                    <?= csrf_field() ?>
                    <input type="hidden" name="catalog_id" value="<?= (int)($catalogEdit['id'] ?? 0) ?>">
                    <h3><?= $catalogEdit ? 'Edit Katalog' : 'Tambah Katalog Baru' ?></h3>
                    <div class="catalog-grid">
                        <label>Jenis katalog<select name="item_type" required>
                            <?php foreach ($catalogTypes as $key=>$label): ?>
                            <option value="<?= h($key) ?>" <?= (($catalogEdit['item_type'] ?? '')===$key)?'selected':'' ?>><?= h($label) ?></option>
                            <?php endforeach; ?>
                        </select></label>
                        <label>Nama produk / penyedia jasa<input name="name" required value="<?= h($catalogEdit['name'] ?? '') ?>"></label>
                        <label>Merek<input name="brand" value="<?= h($catalogEdit['brand'] ?? '') ?>"></label>
                        <label>Kategori / spesialisasi<input name="category" value="<?= h($catalogEdit['category'] ?? '') ?>"></label>
                        <label>Harga (rupiah)<input type="number" min="0" name="price" required value="<?= h($catalogEdit['price'] ?? '') ?>"></label>
                        <label>Stok / kuota<input type="number" min="0" name="stock" value="<?= h($catalogEdit['stock'] ?? 1) ?>"></label>
                        <label>URL gambar (opsional)<input name="image_url" value="<?= h($catalogEdit['image_url'] ?? '') ?>" placeholder="https://..."></label>
                        <label>Upload foto (JPG/PNG/WEBP, maks. 5 MB)<input type="file" name="catalog_image" accept="image/jpeg,image/png,image/webp"></label>
                        <label>Deskripsi<textarea name="description" rows="3"><?= h($catalogEdit['description'] ?? '') ?></textarea></label>
                        <label>Spesifikasi / perlengkapan<input name="spec" placeholder="Contoh: Full Frame • 4K 60p" value="<?= h($catalogEditDetails['spec'] ?? '') ?>"></label>
                        <label>Pengalaman (jasa)<input name="experience" placeholder="Contoh: 5 Tahun Pengalaman" value="<?= h($catalogEditDetails['experience'] ?? '') ?>"></label>
                        <label>Peralatan (jasa)<input name="gear" placeholder="Kamera dan perlengkapan" value="<?= h($catalogEditDetails['gear'] ?? '') ?>"></label>
                        <label>Hasil yang didapat<input name="deliverables" placeholder="Contoh: 40 foto edit" value="<?= h($catalogEditDetails['deliverables'] ?? '') ?>"></label>
                        <label>Durasi layanan<input name="duration" placeholder="Contoh: 2 Jam Sesi" value="<?= h($catalogEditDetails['duration'] ?? '') ?>"></label>
                        <label>Mount / kompatibilitas<input name="mount" placeholder="Contoh: Sony E-Mount" value="<?= h($catalogEditDetails['mount'] ?? '') ?>"></label>
                        <label>Detail tambahan<input name="sensor" placeholder="Sensor, focal length, aperture, dll." value="<?= h($catalogEditDetails['sensor'] ?? '') ?>"></label>
                        <label>Spesifikasi video<input name="video_spec" value="<?= h($catalogEditDetails['videoSpec'] ?? '') ?>"></label>
                        <label>ISO<input name="iso" value="<?= h($catalogEditDetails['iso'] ?? '') ?>"></label>
                        <label>Berat<input name="weight" value="<?= h($catalogEditDetails['weight'] ?? '') ?>"></label>
                        <label>Focal length<input name="focal" value="<?= h($catalogEditDetails['focal'] ?? '') ?>"></label>
                        <label>Aperture<input name="aperture" value="<?= h($catalogEditDetails['aperture'] ?? '') ?>"></label>
                        <label>Filter diameter<input name="filter" value="<?= h($catalogEditDetails['filter'] ?? '') ?>"></label>
                        <label>Penggunaan<input name="usage" value="<?= h($catalogEditDetails['usage'] ?? '') ?>"></label>
                        <label>Badge / label<input name="badge" value="<?= h($catalogEditDetails['badge'] ?? '') ?>"></label>
                    </div>
                    <label class="catalog-active"><input type="checkbox" name="is_available" value="1" <?= !isset($catalogEdit['is_available']) || (int)$catalogEdit['is_available']===1 ? 'checked':'' ?>> Aktif / tersedia untuk pelanggan</label>
                    <div class="catalog-actions"><button type="submit" name="catalog_save" value="1"><?= $catalogEdit ? 'Simpan Perubahan' : 'Tambah ke Katalog' ?></button>
                    <?php if ($catalogEdit): ?><a class="logout" href="kasir.php#tab-catalog">Batal edit</a><?php endif; ?></div>
                </form>
            </div>
            <div class="box">
                <h2>Daftar Produk & Layanan</h2>
                <div class="tablewrap"><table><thead><tr><th>Jenis</th><th>Nama</th><th>Harga</th><th>Stok</th><th>Status</th><th>Aksi</th></tr></thead><tbody>
                <?php foreach ($catalogRows as $item): ?>
                    <tr><td><?= h($catalogTypes[$item['item_type']] ?? $item['item_type']) ?></td><td><strong><?= h($item['name']) ?></strong><br><small><?= h($item['brand']) ?> · <?= h($item['category']) ?></small></td><td><?= rupiah($item['price']) ?></td><td><?= (int)$item['stock'] ?></td><td><?= (int)$item['is_available']===1?'Tersedia':'Nonaktif' ?></td><td><a href="kasir.php?edit_catalog=<?= (int)$item['id'] ?>#tab-catalog">Edit</a>
                    <form method="POST" style="display:inline" onsubmit="return confirm('Hapus data ini?')"><?= csrf_field() ?><input type="hidden" name="catalog_id" value="<?= (int)$item['id'] ?>"><button type="submit" name="catalog_delete" value="1">Hapus</button></form></td></tr>
                <?php endforeach; ?>
                <?php if (!$catalogRows): ?><tr><td colspan="6">Belum ada katalog tambahan. Data lama di aplikasi tetap tersedia sebagai data bawaan.</td></tr><?php endif; ?>
                </tbody></table></div>
            </div>
        </section>

<section class="dashboard-section" id="tab-notifications">
            <div class="box">
                <h2>Notifikasi Booking</h2>
                <p>Daftar booking terbaru yang masih menunggu pembayaran atau verifikasi.</p>
                <?php if ($notifications): foreach ($notifications as $n): ?>
                    <div class="notice-item"><div><strong><?= h($n['booking_code']) ?></strong> · <?= h($n['customer_name']) ?><br><small><?= h($n['payment_status']) ?> · <?= h($n['created_at']) ?></small></div><div><strong><?= rupiah($n['total']) ?></strong><br><a href="kasir.php?booking_search=<?= rawurlencode($n['booking_code']) ?>#tab-search">Buka booking</a></div></div>
                <?php endforeach; else: ?><div class="empty">Tidak ada notifikasi booking yang menunggu.</div><?php endif; ?>
            </div>
        </section>

        <section class="dashboard-section <?= $selectedChatId > 0 ? 'active' : '' ?>" id="tab-chat">
        <!-- ==================================
             CHAT ADMIN DUA ARAH
        =================================== -->
        <div class="box" id="chat-admin">
            <div class="section-heading">
                <div>
                    <h2>Chat Admin</h2>
                    <p>Kelola dan balas pesan pelanggan tanpa berpindah halaman.</p>
                </div>
                <span class="status paid"><?= count($chatUsers) ?> percakapan</span>
            </div>

            <?php if (!$chatUsers): ?>
                <div class="empty">Belum ada pelanggan yang memulai percakapan.</div>
            <?php else: ?>
                <div class="chat-layout">
                    <div class="chat-panel">
                        <h3>Daftar Percakapan</h3>
                        <form class="chat-search" onsubmit="return false;">
                            <input type="search" id="chatSearchInput" placeholder="Cari nama atau email..." aria-label="Cari percakapan">
                            <button type="button" id="chatSearchButton"><span aria-hidden="true">⌕</span> Cari</button>
                        </form>
                        <div class="chat-list">
                        <?php foreach ($chatUsers as $cu): ?>
                            <a class="chat-user <?= $selectedChatId === (int)$cu['id'] ? 'active' : '' ?>"
                               data-search="<?= h(mb_strtolower(($cu['name'] ?? '') . ' ' . ($cu['email'] ?? '') . ' ' . ($cu['last_message'] ?? ''), 'UTF-8')) ?>"
                               href="kasir.php?chat_user=<?= (int)$cu['id'] ?>#chat-admin">
                                <strong><?= h($cu['name'] ?: 'Pelanggan') ?></strong>
                                <?php if ((int)$cu['unread_count'] > 0): ?>
                                    <span class="unread"><?= (int)$cu['unread_count'] ?> baru</span>
                                <?php endif; ?>
                                <small><?= h($cu['email']) ?></small>
                                <small><?= h($cu['last_message'] ?: '') ?></small>
                                <small><?= h($cu['last_message_at']) ?></small>
                            </a>
                        <?php endforeach; ?>
                        </div>
                        <div class="chat-empty-search" id="chatEmptySearch">Percakapan tidak ditemukan.</div>
                    </div>

                    <div class="chat-panel">
                        <?php if ($selectedChatUser): ?>
                            <h3><?= h($selectedChatUser['name']) ?></h3>
                            <p><?= h($selectedChatUser['email']) ?></p>
                            <div class="chat-thread" id="chat-thread">
                                <?php foreach ($chatMessages as $cm): ?>
                                    <div class="chat-bubble <?= $cm['sender'] === 'admin' ? 'admin' : 'customer' ?>">
                                        <?= nl2br(h($cm['message'])) ?>
                                        <span class="chat-time">
                                            <?= h(date('d/m/Y H:i', strtotime($cm['created_at']))) ?>
                                            · <?= $cm['sender'] === 'admin' ? 'Admin' : 'Pelanggan' ?>
                                        </span>
                                    </div>
                                <?php endforeach; ?>
                            </div>
                            <form method="POST" action="kasir.php?chat_user=<?= (int)$selectedChatId ?>#chat-admin" class="chat-compose">
                                <?= csrf_field() ?>
                                <input type="hidden" name="chat_user_id" value="<?= (int)$selectedChatId ?>">
                                <textarea name="chat_reply" maxlength="5000" placeholder="Tulis balasan untuk pelanggan..." required></textarea>
                                <button type="submit" name="send_chat_reply" value="1">Kirim</button>
                            </form>
                        <?php else: ?>
                            <div class="empty">Pilih pelanggan di sebelah kiri untuk membuka percakapan.</div>
                        <?php endif; ?>
                    </div>
                </div>
            <?php endif; ?>
        </div>
        </section>

    <?php endif; ?>

</div>

<script>
(function () {
    const buttons = document.querySelectorAll('.dashboard-nav [data-tab]');
    const sections = document.querySelectorAll('.dashboard-section');
    const hashTab = (window.location.hash || '').replace('#', '');
    const initialTab = ['overview','waiting','history','search','stock','catalog','reports','notifications','chat'].includes(hashTab)
        ? hashTab : (new URLSearchParams(window.location.search).has('booking_search') || new URLSearchParams(window.location.search).has('detail_booking')
            ? 'search' : (new URLSearchParams(window.location.search).has('chat_user') ? 'chat' : 'overview'));

    function activateTab(target) {
        buttons.forEach((item) => item.classList.toggle('active', item.dataset.tab === target));
        sections.forEach((section) => section.classList.toggle('active', section.id === 'tab-' + target));
        if (target === 'chat') {
            const thread = document.getElementById('chat-thread');
            if (thread) thread.scrollTop = thread.scrollHeight;
        }
    }
    activateTab(initialTab);

    buttons.forEach((button) => {
        button.addEventListener('click', () => {
            const target = button.dataset.tab;
            activateTab(target);
        });
    });

    // Pencarian percakapan: tekan tombol Cari atau Enter.
    const initialThread = document.getElementById('chat-thread');
    if (initialThread) initialThread.scrollTop = initialThread.scrollHeight;

    const searchInput = document.getElementById('chatSearchInput');
    const searchButton = document.getElementById('chatSearchButton');
    const chatItems = Array.from(document.querySelectorAll('.chat-user'));
    const emptySearch = document.getElementById('chatEmptySearch');

    function filterChats() {
        const keyword = (searchInput?.value || '').trim().toLocaleLowerCase('id');
        let visible = 0;
        chatItems.forEach((item) => {
            const match = item.dataset.search.includes(keyword);
            item.style.display = match ? 'block' : 'none';
            if (match) visible++;
        });
        if (emptySearch) emptySearch.style.display = visible === 0 ? 'block' : 'none';
    }

    if (searchButton) searchButton.addEventListener('click', filterChats);
    if (searchInput) {
        searchInput.addEventListener('keydown', (event) => {
            if (event.key === 'Enter') {
                event.preventDefault();
                filterChats();
            }
        });
        searchInput.addEventListener('input', filterChats);
    }
})();
</script>

</body>
</html>
