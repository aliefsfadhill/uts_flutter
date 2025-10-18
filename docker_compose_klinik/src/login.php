<?php
// File: login.php

// Izinkan akses dari mana saja (CORS)
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, GET, OPTIONS, DELETE, PUT");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json; charset=UTF-8");

// Memasukkan koneksi database
include 'index.php';

// Siapkan array respons
$response = [];

// Pastikan metode request adalah POST
if ($_SERVER['REQUEST_METHOD'] == 'POST') {
    // Ambil data dari request
    $email = isset($_POST['email']) ? trim($_POST['email']) : '';
    $password = isset($_POST['password']) ? trim($_POST['password']) : '';

    // Validasi input dasar
    if (empty($email) || empty($password)) {
        $response = [
            'isSuccess' => false,
            'message' => 'Email dan password wajib diisi!',
            'data' => null
        ];
    } else {
        // Query ambil data user berdasarkan email
        $sql = "SELECT * FROM users WHERE email = ?";
        $stmt = $con->prepare($sql);
        $stmt->bind_param("s", $email);
        $stmt->execute();
        $result = $stmt->get_result();

        // Jika user ditemukan
        if ($result->num_rows > 0) {
            $user = $result->fetch_assoc();

            // Verifikasi password
            if (password_verify($password, $user['password'])) {
                // Hapus password dari hasil agar tidak dikirim ke klien
                unset($user['password']);

                $response = [
                    'isSuccess' => true,
                    'message' => 'Login berhasil!',
                    'data' => $user
                ];
            } else {
                $response = [
                    'isSuccess' => false,
                    'message' => 'Password salah!',
                    'data' => null
                ];
            }
        } else {
            $response = [
                'isSuccess' => false,
                'message' => 'Email tidak ditemukan!',
                'data' => null
            ];
        }

        $stmt->close();
    }
} else {
    $response = [
        'isSuccess' => false,
        'message' => 'Metode request tidak valid! Gunakan POST.',
        'data' => null
    ];
}

// Tutup koneksi dan tampilkan hasil JSON
$con->close();
echo json_encode($response);
?>
