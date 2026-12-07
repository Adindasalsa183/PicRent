
<?php

/**
 * PICRENT BOOKING API
 * Database : db_picrent
 * File     : api_booking.php
 *
 * Mendukung:
 * 1. Membuat booking kamera
 * 2. Mengecek status pembayaran
 * 3. Notifikasi pembayaran QRIS
 * 4. Batas waktu QRIS 5 menit
 * 5. Konfirmasi pembayaran melalui kasir
 */

// =====================================================
// PENGATURAN TIMEZONE WIB
// =====================================================

date_default_timezone_set('Asia/Jakarta');

// =====================================================
// HEADER DAN CORS
// =====================================================

header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization');

// =====================================================
// HANDLE CORS PREFLIGHT
// =====================================================

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}

// =====================================================
// KONFIGURASI DATABASE
// =====================================================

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

    // Samakan zona waktu MySQL dengan WIB.
    $pdo->exec("SET time_zone = '+07:00'");

} catch (PDOException $e) {

    error_log('PicRent DB Error: ' . $e->getMessage());

    http_response_code(500);

    echo json_encode([
        'success' => false,
        'message' => 'Koneksi database gagal. Periksa konfigurasi MySQL dan database db_picrent.'
    ]);

    exit;
}

// =====================================================
// FUNGSI RESPONSE JSON
// =====================================================

function respond(
    $success,
    $message,
    $extra = [],
    $status = 200
) {

    http_response_code($status);

    echo json_encode(
        array_merge(
            [
                'success' => $success,
                'message' => $message
            ],
            $extra
        ),
        JSON_UNESCAPED_UNICODE
    );

    exit;
}

// =====================================================
// FUNGSI VALIDASI TANGGAL
// =====================================================

function validDate($date) {

    if (!is_string($date)) {
        return false;
    }

    $parsed = DateTime::createFromFormat('!Y-m-d', $date);

    return $parsed &&
        $parsed->format('Y-m-d') === $date;
}

// =====================================================
// FUNGSI VALIDASI JAM
// =====================================================

function validPickupTime($time) {

    if (!is_string($time)) {
        return false;
    }

    $time = substr($time, 0, 5);

    if (!preg_match('/^([01]\d|2[0-3]):[0-5]\d$/', $time)) {
        return false;
    }

    return $time >= '09:00' && $time <= '21:00';
}

// =====================================================
// BACA REQUEST
// =====================================================

$method = $_SERVER['REQUEST_METHOD'];

$input = [];
$action = $_GET['action'] ?? '';

if ($method === 'POST') {

    $rawInput = file_get_contents('php://input');

    $input = json_decode($rawInput, true);

    if (!is_array($input)) {
        respond(
            false,
            'Format JSON tidak valid.',
            [],
            400
        );
    }

    $action = $input['action'] ?? '';
}

// =====================================================
// GET: CEK STATUS BOOKING
// =====================================================

if ($method === 'GET' && $action === 'status') {

    $code = trim($_GET['booking_code'] ?? '');

    if ($code === '') {
        respond(
            false,
            'Kode booking wajib diisi.',
            [],
            400
        );
    }

    try {

        // Periksa QRIS yang sudah melewati batas waktu.
        $expire = $pdo->prepare("
            UPDATE bookings
            SET payment_status = 'KEDALUWARSA'
            WHERE booking_code = ?
            AND payment_method = 'QRIS'
            AND payment_status IN (
                'MENUNGGU_PEMBAYARAN',
                'MENUNGGU_VERIFIKASI'
            )
            AND expires_at IS NOT NULL
            AND expires_at <= NOW()
        ");

        $expire->execute([$code]);

        // Ambil status booking.
        $stmt = $pdo->prepare("
            SELECT
                booking_code,
                payment_status,
                payment_method,
                total,
                created_at,
                paid_at,
                expires_at
            FROM bookings
            WHERE booking_code = ?
            LIMIT 1
        ");

        $stmt->execute([$code]);

        $row = $stmt->fetch();

        if (!$row) {
            respond(
                false,
                'Booking tidak ditemukan.',
                [],
                404
            );
        }

        respond(
            true,
            'Status booking berhasil ditemukan.',
            [
                'booking_code' => $row['booking_code'],
                'payment_status' => $row['payment_status'],
                'payment_method' => $row['payment_method'],
                'total' => (int)$row['total'],
                'created_at' => $row['created_at'],
                'paid_at' => $row['paid_at'],
                'expires_at' => $row['expires_at']
            ]
        );

    } catch (PDOException $e) {

        error_log('Status Error: ' . $e->getMessage());

        respond(
            false,
            'Gagal memeriksa status booking.',
            [],
            500
        );
    }
}

// =====================================================
// VALIDASI METODE REQUEST
// =====================================================

if ($method !== 'POST') {

    respond(
        false,
        'Metode request tidak didukung.',
        [],
        405
    );
}

// =====================================================
// ACTION: CREATE BOOKING
// =====================================================

if ($action === 'create_booking') {

    $b = $input['booking'] ?? [];

    if (!is_array($b)) {
        respond(
            false,
            'Data booking tidak valid.',
            [],
            422
        );
    }


    // =================================================
    // BOOKING JASA FOTOGRAFER / VIDEOGRAFER
    // =================================================
    $itemType = strtoupper(trim((string)($b['item_type'] ?? 'KAMERA')));

    if (in_array($itemType, ['FOTOGRAFER', 'VIDEOGRAFER'], true)) {
        $bookingCode = trim((string)($b['booking_code'] ?? ''));
        $customerName = trim((string)($b['customer_name'] ?? ''));
        $phone = trim((string)($b['phone'] ?? ''));
        $email = trim((string)($b['email'] ?? ''));
        $customerAddress = trim((string)($b['customer_address'] ?? ''));
        $photographerName = trim((string)($b['photographer_name'] ?? $b['camera_name'] ?? ''));
        $sessionDate = (string)($b['session_date'] ?? $b['start_date'] ?? '');
        $sessionTime = substr((string)($b['session_time'] ?? $b['pickup_time'] ?? ''), 0, 5);
        $location = trim((string)($b['service_location'] ?? $b['pickup_city'] ?? ''));
        $serviceAddress = trim((string)($b['service_address'] ?? $b['pickup_address'] ?? ''));
        $paymentMethod = strtoupper(trim((string)($b['payment_method'] ?? '')));
        $subtotal = filter_var($b['subtotal'] ?? null, FILTER_VALIDATE_INT);
        $discount = filter_var($b['discount'] ?? 0, FILTER_VALIDATE_INT);
        $transportFee = filter_var($b['transport_fee'] ?? 0, FILTER_VALIDATE_INT);
        $total = filter_var($b['total'] ?? null, FILTER_VALIDATE_INT);

        if ($bookingCode === '' || strlen($bookingCode) > 40 ||
            $customerName === '' || $phone === '' || $email === '' ||
            $customerAddress === '' || $photographerName === '' ||
            $sessionDate === '' || $sessionTime === '' ||
            $location === '' || $serviceAddress === '') {
            respond(false, 'Data booking fotografer belum lengkap.', [], 422);
        }

        if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
            respond(false, 'Format email tidak valid.', [], 422);
        }
        if (!validDate($sessionDate)) {
            respond(false, 'Format tanggal sesi harus YYYY-MM-DD.', [], 422);
        }
        if (!preg_match('/^([01]\d|2[0-3]):[0-5]\d$/', $sessionTime)) {
            respond(false, 'Format jam sesi tidak valid.', [], 422);
        }
        // Normalisasi label lokasi yang digunakan halaman Fotografer dan Videografer.
        if ($location === 'Luar Surabaya & Sidoarjo') {
            $location = 'Luar Surabaya/Sidoarjo';
        }

        if (!in_array($location, ['Surabaya', 'Sidoarjo', 'Luar Surabaya/Sidoarjo'], true)) {
            respond(false, 'Lokasi layanan tidak valid.', [
                'received_location' => $location
            ], 422);
        }

        // Ongkir dihitung ulang di server agar nominal tidak bisa dimanipulasi dari aplikasi.
        $expectedTransport = ($location === 'Surabaya' || $location === 'Sidoarjo')
            ? 85000 : 150000;

        if ($transportFee === false || $transportFee !== $expectedTransport) {
            respond(false, 'Biaya transport tidak sesuai dengan lokasi yang dipilih.', [
                'expected_transport_fee' => $expectedTransport
            ], 422);
        }

        if (!in_array($paymentMethod, ['QRIS', 'TUNAI'], true)) {
            respond(false, 'Metode pembayaran harus QRIS atau TUNAI.', [], 422);
        }
        if ($subtotal === false || $discount === false || $total === false ||
            $subtotal < 0 || $discount < 0 || $discount > $subtotal ||
            $total !== ($subtotal - $discount + $expectedTransport)) {
            respond(false, 'Perhitungan total booking fotografer tidak valid.', [], 422);
        }

        $expiresAt = $paymentMethod === 'QRIS'
            ? date('Y-m-d H:i:s', time() + (5 * 60))
            : null;
        $initialStatus = 'MENUNGGU_PEMBAYARAN';

        try {
            $sqlPhotographer = "
                INSERT INTO bookings (
                    booking_code, customer_name, phone, email, customer_address,
                    camera_name, camera_brand, rental_days, start_date, return_date,
                    pickup_time, pickup_city, pickup_address, extra_battery, promo_code,
                    subtotal, discount, total, payment_method, payment_status, expires_at,
                    item_type, photographer_name, session_date, session_time,
                    service_location, service_address, transport_fee
                ) VALUES (
                    :booking_code, :customer_name, :phone, :email, :customer_address,
                    :camera_name, '', 1, :start_date, :return_date,
                    :pickup_time, :pickup_city, :pickup_address, 0, '',
                    :subtotal, :discount, :total, :payment_method, :payment_status, :expires_at,
                    :item_type, :photographer_name, :session_date, :session_time,
                    :service_location, :service_address, :transport_fee
                )
            ";
            $stmt = $pdo->prepare($sqlPhotographer);
            $stmt->execute([
                ':booking_code' => $bookingCode,
                ':customer_name' => $customerName,
                ':phone' => $phone,
                ':email' => $email,
                ':customer_address' => $customerAddress,
                ':camera_name' => 'Jasa Fotografer: ' . $photographerName,
                ':start_date' => $sessionDate,
                ':return_date' => $sessionDate,
                ':pickup_time' => $sessionTime . ':00',
                ':pickup_city' => $location,
                ':pickup_address' => $serviceAddress,
                ':subtotal' => $subtotal,
                ':discount' => $discount,
                ':total' => $total,
                ':payment_method' => $paymentMethod,
                ':payment_status' => $initialStatus,
                ':expires_at' => $expiresAt,
                ':item_type' => $itemType,
                ':photographer_name' => $photographerName,
                ':session_date' => $sessionDate,
                ':session_time' => $sessionTime . ':00',
                ':service_location' => $location,
                ':service_address' => $serviceAddress,
                ':transport_fee' => $expectedTransport
            ]);
        } catch (PDOException $e) {
            error_log('Create Service Booking Error (' . $itemType . '): ' . $e->getMessage());
            if ($e->getCode() === '23000') {
                respond(false, 'Kode booking sudah digunakan. Silakan buat kode baru.', [], 409);
            }
            respond(false, 'Gagal menyimpan booking jasa. Periksa struktur tabel bookings dan kolom layanan.', [], 500);
        }

        respond(true, 'Booking ' . strtolower($itemType) . ' berhasil disimpan.', [
            'booking_code' => $bookingCode,
            'item_type' => $itemType,
            'photographer_name' => $photographerName,
            'session_date' => $sessionDate,
            'session_time' => $sessionTime,
            'service_location' => $location,
            'transport_fee' => $expectedTransport,
            'payment_method' => $paymentMethod,
            'payment_status' => $initialStatus,
            'total' => $total,
            'expires_at' => $expiresAt,
            'message_detail' => $paymentMethod === 'QRIS'
                ? 'Silakan lanjutkan pembayaran QRIS dalam waktu 5 menit.'
                : 'Silakan lakukan pembayaran langsung di kasir.'
        ]);
    }

    if (!in_array($itemType, ['KAMERA', 'LENSA'], true)) {
        respond(false, 'Jenis booking tidak dikenal.', [], 422);
    }

    // FIELD WAJIB
    $required = [
        'booking_code',
        'customer_name',
        'phone',
        'email',
        'customer_address',
        'camera_name',
        'rental_days',
        'start_date',
        'return_date',
        'pickup_time',
        'pickup_city',
        'pickup_address',
        'subtotal',
        'discount',
        'total',
        'payment_method'
    ];

    foreach ($required as $field) {

        if (
            !array_key_exists($field, $b) ||
            $b[$field] === null ||
            $b[$field] === ''
        ) {

            respond(
                false,
                "Data $field wajib diisi.",
                [],
                422
            );
        }
    }

    // VALIDASI TEKS

    $bookingCode = trim((string)$b['booking_code']);
    $customerName = trim((string)$b['customer_name']);
    $phone = trim((string)$b['phone']);
    $email = trim((string)$b['email']);
    $customerAddress = trim((string)$b['customer_address']);
    $cameraName = trim((string)$b['camera_name']);
    $cameraBrand = trim((string)($b['camera_brand'] ?? ''));

    if (
        $bookingCode === '' ||
        strlen($bookingCode) > 40
    ) {
        respond(false, 'Kode booking tidak valid.', [], 422);
    }

    if (strlen($customerName) > 120) {
        respond(false, 'Nama penyewa terlalu panjang.', [], 422);
    }

    if (strlen($phone) > 25) {
        respond(false, 'Nomor telepon terlalu panjang.', [], 422);
    }

    if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
        respond(false, 'Format email tidak valid.', [], 422);
    }

    if (strlen($email) > 150) {
        respond(false, 'Email terlalu panjang.', [], 422);
    }

    if ($customerAddress === '' || $cameraName === '') {
        respond(false, 'Alamat dan nama kamera wajib diisi.', [], 422);
    }

    // VALIDASI LOKASI

    $allowedCities = [
        'Sidoarjo',
        'Surabaya'
    ];

    $city = trim((string)$b['pickup_city']);

    if (!in_array($city, $allowedCities, true)) {

        respond(
            false,
            'Lokasi pengambilan tidak valid.',
            [],
            422
        );
    }

    $pickupAddress = trim((string)$b['pickup_address']);

    if ($pickupAddress === '' || strlen($pickupAddress) > 255) {
        respond(
            false,
            'Alamat pengambilan tidak valid.',
            [],
            422
        );
    }

    // VALIDASI TANGGAL

    $startDate = (string)$b['start_date'];
    $returnDate = (string)$b['return_date'];

    if (
        !validDate($startDate) ||
        !validDate($returnDate)
    ) {
        respond(
            false,
            'Format tanggal harus YYYY-MM-DD.',
            [],
            422
        );
    }

    if ($returnDate < $startDate) {
        respond(
            false,
            'Tanggal pengembalian tidak boleh sebelum tanggal mulai.',
            [],
            422
        );
    }

    // VALIDASI JAM PENGAMBILAN

    $pickupTime = substr(
        (string)$b['pickup_time'],
        0,
        5
    );

    if (!validPickupTime($pickupTime)) {

        respond(
            false,
            'Jam pengambilan harus antara pukul 09.00 sampai 21.00.',
            [],
            422
        );
    }

    // VALIDASI DURASI SEWA

    $rentalDays = filter_var(
        $b['rental_days'],
        FILTER_VALIDATE_INT
    );

    if ($rentalDays === false || $rentalDays < 1) {

        respond(
            false,
            'Durasi sewa minimal satu hari.',
            [],
            422
        );
    }

    // VALIDASI METODE PEMBAYARAN

    $paymentMethod = strtoupper(
        trim((string)$b['payment_method'])
    );

    if (!in_array($paymentMethod, ['QRIS', 'TUNAI'], true)) {

        respond(
            false,
            'Metode pembayaran harus QRIS atau TUNAI.',
            [],
            422
        );
    }

    // VALIDASI HARGA

    $subtotal = filter_var(
        $b['subtotal'],
        FILTER_VALIDATE_INT
    );

    $discount = filter_var(
        $b['discount'],
        FILTER_VALIDATE_INT
    );

    $total = filter_var(
        $b['total'],
        FILTER_VALIDATE_INT
    );

    if (
        $subtotal === false ||
        $discount === false ||
        $total === false ||
        $subtotal < 0 ||
        $discount < 0 ||
        $total < 0 ||
        $discount > $subtotal ||
        $total !== ($subtotal - $discount)
    ) {

        respond(
            false,
            'Perhitungan subtotal, diskon, dan total tidak valid.',
            [],
            422
        );
    }

    // PROMO DAN BATERAI TAMBAHAN

    $promoCode = trim((string)($b['promo_code'] ?? ''));

    $extraBattery = !empty($b['extra_battery']) ? 1 : 0;

    // Promo PICRENTPRO hanya memberikan diskon 10%.
    if ($promoCode === 'PICRENTPRO') {

        $expectedDiscount = (int)round($subtotal * 0.10);

        if ($discount !== $expectedDiscount) {

            respond(
                false,
                'Diskon kode promo PICRENTPRO harus sebesar 10%.',
                [],
                422
            );
        }

    } elseif ($discount !== 0) {

        respond(
            false,
            'Diskon tidak valid atau kode promo tidak dikenali.',
            [],
            422
        );
    }

    // SIMPAN BOOKING

    $initialStatus = 'MENUNGGU_PEMBAYARAN';

    $sql = "
        INSERT INTO bookings (

            booking_code,
            customer_name,
            phone,
            email,
            customer_address,
            camera_name,
            camera_brand,
            rental_days,
            start_date,
            return_date,
            pickup_time,
            pickup_city,
            pickup_address,
            extra_battery,
            promo_code,
            subtotal,
            discount,
            total,
            payment_method,
            payment_status,
            expires_at,
            item_type

        ) VALUES (

            :booking_code,
            :customer_name,
            :phone,
            :email,
            :customer_address,
            :camera_name,
            :camera_brand,
            :rental_days,
            :start_date,
            :return_date,
            :pickup_time,
            :pickup_city,
            :pickup_address,
            :extra_battery,
            :promo_code,
            :subtotal,
            :discount,
            :total,
            :payment_method,
            :payment_status,
            :expires_at,
            :item_type

        )
    ";

    try {

        $stmt = $pdo->prepare($sql);

        $expiresAt = null;

        if ($paymentMethod === 'QRIS') {

            // Waktu kedaluwarsa 5 menit berdasarkan WIB.
            $expiresAt = date(
                'Y-m-d H:i:s',
                time() + (5 * 60)
            );
        }

        $stmt->execute([

            ':booking_code' => $bookingCode,
            ':customer_name' => $customerName,
            ':phone' => $phone,
            ':email' => $email,
            ':customer_address' => $customerAddress,
            ':camera_name' => $cameraName,
            ':camera_brand' => $cameraBrand,
            ':rental_days' => $rentalDays,
            ':start_date' => $startDate,
            ':return_date' => $returnDate,
            ':pickup_time' => $pickupTime . ':00',
            ':pickup_city' => $city,
            ':pickup_address' => $pickupAddress,
            ':extra_battery' => $extraBattery,
            ':promo_code' => $promoCode,
            ':subtotal' => $subtotal,
            ':discount' => $discount,
            ':total' => $total,
            ':payment_method' => $paymentMethod,
            ':payment_status' => $initialStatus,
            ':expires_at' => $expiresAt,
            ':item_type' => $itemType

        ]);

    } catch (PDOException $e) {

        error_log('Create Booking Error: ' . $e->getMessage());

        if ($e->getCode() === '23000') {

            respond(
                false,
                'Kode booking sudah digunakan. Silakan buat kode booking baru.',
                [],
                409
            );
        }

        respond(
            false,
            'Gagal menyimpan booking ke database.',
            [],
            500
        );
    }

    respond(
        true,
        'Booking berhasil disimpan.',
        [
            'booking_code' => $bookingCode,
            'payment_method' => $paymentMethod,
            'payment_status' => $initialStatus,
            'total' => $total,
            'expires_at' => $expiresAt,
            'message_detail' => $paymentMethod === 'QRIS'
                ? 'Silakan lanjutkan pembayaran QRIS dalam waktu 5 menit.'
                : 'Silakan lakukan pembayaran langsung di kasir.'
        ]
    );
}

// =====================================================
// ACTION: NOTIFIKASI QRIS SUDAH DIBAYAR
// =====================================================

if ($action === 'notify_qris_paid') {

    $code = trim((string)($input['booking_code'] ?? ''));

    if ($code === '') {

        respond(
            false,
            'Kode booking wajib diisi.',
            [],
            400
        );
    }

    try {

        // Hanya mengubah status menjadi menunggu verifikasi.
        // Tidak langsung mengubah status menjadi LUNAS.

        $stmt = $pdo->prepare("
            UPDATE bookings

            SET payment_status = 'MENUNGGU_VERIFIKASI'

            WHERE booking_code = ?

            AND payment_method = 'QRIS'

            AND payment_status = 'MENUNGGU_PEMBAYARAN'

            AND expires_at IS NOT NULL

            AND expires_at > NOW()
        ");

        $stmt->execute([$code]);

        if ($stmt->rowCount() < 1) {

            $check = $pdo->prepare("
                SELECT
                    booking_code,
                    payment_status,
                    payment_method,
                    expires_at
                FROM bookings
                WHERE booking_code = ?
                LIMIT 1
            ");

            $check->execute([$code]);

            $row = $check->fetch();

            if (!$row) {

                respond(
                    false,
                    'Booking tidak ditemukan.',
                    [],
                    404
                );
            }

            if ($row['payment_status'] === 'LUNAS') {

                respond(
                    true,
                    'Pembayaran sudah lunas.',
                    [
                        'booking_code' => $code,
                        'payment_status' => 'LUNAS'
                    ]
                );
            }

            if (
                $row['expires_at'] !== null &&
                strtotime($row['expires_at']) <= time() &&
                in_array(
                    $row['payment_status'],
                    [
                        'MENUNGGU_PEMBAYARAN',
                        'MENUNGGU_VERIFIKASI'
                    ],
                    true
                )
            ) {

                $expire = $pdo->prepare("
                    UPDATE bookings
                    SET payment_status = 'KEDALUWARSA'
                    WHERE booking_code = ?
                    AND payment_status IN (
                        'MENUNGGU_PEMBAYARAN',
                        'MENUNGGU_VERIFIKASI'
                    )
                ");

                $expire->execute([$code]);

                respond(
                    false,
                    'Waktu pembayaran QRIS telah habis.',
                    [
                        'booking_code' => $code,
                        'payment_status' => 'KEDALUWARSA'
                    ],
                    409
                );
            }

            respond(
                false,
                'Booking tidak dapat dikirim untuk verifikasi.',
                [
                    'payment_status' => $row['payment_status']
                ],
                409
            );
        }

        respond(
            true,
            'Notifikasi pembayaran berhasil dikirim. Menunggu verifikasi kasir.',
            [
                'booking_code' => $code,
                'payment_status' => 'MENUNGGU_VERIFIKASI'
            ]
        );

    } catch (PDOException $e) {

        error_log('QRIS Notification Error: ' . $e->getMessage());

        respond(
            false,
            'Gagal mengirim notifikasi pembayaran.',
            [],
            500
        );
    }
}

// =====================================================
// ACTION TIDAK DIKENAL
// =====================================================

respond(
    false,
    'Action tidak dikenal atau tidak tersedia.',
    [],
    400
);
