<?php
// --- HEADER WAJIB BUAT CORS & JSON ---
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json; charset=UTF-8");

include 'index.php'; // Koneksi ke database

$response = array();

if ($_SERVER['REQUEST_METHOD'] == 'POST') {
    
    // Gunakan try-catch buat nangkep semua error
    try {
        // Ambil semua data yang dikirim Flutter
        $id         = $_POST['id'] ?? '';
        $name       = $_POST['name'] ?? '';
        $role       = $_POST['role'] ?? '';
        $phone      = $_POST['phone'] ?? '';
        $email      = $_POST['email'] ?? '';
        $department = $_POST['department'] ?? '';

        // Validasi, pastikan semua data ada
        if (empty($id) || empty($name) || empty($role) || empty($phone) || empty($email) || empty($department)) {
            throw new Exception('Data tidak lengkap!');
        }
        
        // Siapin query UPDATE yang aman
        $sql = "UPDATE employees SET 
                    name = ?, 
                    role = ?, 
                    phone = ?, 
                    email = ?, 
                    department = ? 
                WHERE id = ?";
        
        $stmt = $con->prepare($sql);
        
        // Kalo prepare gagal, laporin errornya
        if ($stmt === false) {
            throw new Exception('Prepare statement gagal: ' . $con->error);
        }

        // 'sssssi' -> s = string, i = integer
        $stmt->bind_param("sssssi", $name, $role, $phone, $email, $department, $id);

        if ($stmt->execute()) {
            $response['isSuccess'] = true;
            $response['message'] = "Data pegawai berhasil diupdate";
        } else {
            throw new Exception("Gagal mengupdate data: " . $stmt->error);
        }
        $stmt->close();

    } catch (Exception $e) {
        // KALO ADA ERROR APAPUN, DITANGKEP DI SINI DAN DIJADIIN JSON
        $response['isSuccess'] = false;
        $response['message'] = $e->getMessage();
    }

} else {
    $response['isSuccess'] = false;
    $response['message'] = "Metode request tidak valid, harus POST";
}

if(isset($con)) {
    $con->close();
}

// Balesannya dijamin selalu JSON
echo json_encode($response);
?>