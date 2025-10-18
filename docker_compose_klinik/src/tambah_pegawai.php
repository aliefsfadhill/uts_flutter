<?php
// --- HEADER WAJIB BIAR GAK KENA CORS & BIAR BALESANNYA JSON ---
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json; charset=UTF-8");

include 'index.php'; // Koneksi ke database

$response = array();

if ($_SERVER['REQUEST_METHOD'] == 'POST') {
    
    // Pake try-catch buat nangkep semua kemungkinan error
    try {
        // Ambil data yang dikirim dari Flutter
        $name       = $_POST['name'] ?? '';
        $role       = $_POST['role'] ?? '';
        $phone      = $_POST['phone'] ?? '';
        $email      = $_POST['email'] ?? '';
        $department = $_POST['department'] ?? '';

        // Validasi simpel, pastiin gak ada yang kosong
        if (empty($name) || empty($role) || empty($phone) || empty($email) || empty($department)) {
            // Kalo ada yang kosong, langsung laporin error
            throw new Exception('Semua field wajib diisi!');
        }
        
        // Siapin query INSERT yang aman
        $sql = "INSERT INTO employees (name, role, phone, email, department) VALUES (?, ?, ?, ?, ?)";
        $stmt = $con->prepare($sql);
        
        // Kalo prepare gagal, laporin juga
        if ($stmt === false) {
            throw new Exception('Prepare statement gagal: ' . $con->error);
        }

        // 'sssss' -> 5 data semuanya string
        $stmt->bind_param("sssss", $name, $role, $phone, $email, $department);

        if ($stmt->execute()) {
            // Kalo berhasil
            $response['isSuccess'] = true;
            $response['message'] = 'Pegawai baru berhasil ditambahkan!';
        } else {
            // Kalo gagal eksekusi
            throw new Exception('Gagal menyimpan data ke database: ' . $stmt->error);
        }
        $stmt->close();
        
    } catch (Exception $e) {
        // SEMUA ERROR (dari validasi, prepare, atau execute) bakal ditangkep di sini
        $response['isSuccess'] = false;
        $response['message'] = $e->getMessage();
    }

} else {
    $response['isSuccess'] = false;
    $response['message'] = 'Metode request tidak valid, harus POST';
}

if(isset($con)) {
    $con->close();
}

// Apapun yang terjadi, balesannya dijamin selalu JSON
echo json_encode($response);
?>