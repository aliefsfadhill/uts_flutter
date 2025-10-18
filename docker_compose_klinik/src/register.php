<?php
// File: register.php

// Ganti 'index.php' dengan file koneksi Anda yang sebenarnya, misalnya 'koneksi.php'
// Diasumsikan koneksi.php mendefinisikan variabel $con

header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header("Access-Control-Allow-Methods: POST, GET, OPTIONS, DELETE, PUT");
header("Access-Control-Allow-Headers: Content-Type");
include 'index.php';

// Memeriksa apakah metode request adalah POST
if ($_SERVER['REQUEST_METHOD'] == 'POST') {
    // Mengambil data dari body request
    $username = $_POST['username'];
    $email = $_POST['email'];
    $password = trim($_POST['password']);
    $fullname = $_POST['fullname'];

    // Validasi input dasar
    if (empty($username) || empty($email) || empty($password) || empty($fullname)) {
        $response = [
            'isSuccess' => false,
            'message' => 'Semua field wajib diisi!',
            'data' => null
        ];
    } else {
        // Mengamankan password dengan hashing
        $hashed_password = password_hash($password, PASSWORD_BCRYPT);

        // Menyiapkan query untuk memasukkan data
        $sql = "INSERT INTO users (username, email, password, fullname) VALUES (?, ?, ?, ?)";
        $stmt = $con->prepare($sql);
        $stmt->bind_param("ssss", $username, $email, $hashed_password, $fullname);

        // Menjalankan query dan memberikan response
        if ($stmt->execute()) {
            $registered_data = [
                'username' => $username,
                'email' => $email,
                'password' => $password,
                'fullname' => $fullname
            ];

            // 2. Masukkan array tersebut ke dalam kunci 'data' pada response
            $response = [
                'isSuccess' => true,
                'message' => 'Registrasi berhasil!',
                'data' => $registered_data
            ];

            // =================== PERUBAHAN SELESAI DI SINI ===================
        } else {
            // Cek jika ada duplikasi username/email
            if ($con->errno == 1062) {
                $response = [
                    'isSuccess' => false,
                    'message' => 'Username atau Email sudah terdaftar!',
                    'data' => null
                ];
            } else {
                $response = [
                    'isSuccess' => false,
                    'message' => 'Registrasi gagal: ' . $stmt->error,
                    'data' => null
                ];
            }
        }
        $stmt->close();
    }
} else {
    $response = [
        'isSuccess' => false,
        'message' => 'Metode request tidak valid!',
        'data' => null
    ];
}

$con->close();
echo json_encode($response);
