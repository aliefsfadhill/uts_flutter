<?php

// $host ='db';
// $user = 'userku';
// $password = 'passku';
// $database = 'uts_microservices_alief';
// try {
//   $pdo = new PDO("mysql:host=$host;port=3306;dbname=$database;charset=utf8", $user, $password,
//   [
//     PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION
// ]);
//     echo "koneksi berhasil";
// }catch (PDOException $e) {
//   echo "koneksi gagal: " . $e->getMessage();
// }



$host = "db";          // sesuai docker-compose (service name = db)
$db   = "uts_microservices_alief";  // sesuai docker-compose MYSQL_DATABASE
$user = "userku";      // sesuai docker-compose MYSQL_USER
$pass = "passku";      // sesuai docker-compose MYSQL_PASSWORD

$con = new mysqli($host, $user, $pass, $db);

if ($con->connect_error) {
    die("Koneksi gagal: " . $con->connect_error);
}
