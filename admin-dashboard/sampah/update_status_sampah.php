<?php
session_start();
require_once('../api_helper.php');

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $id = $_POST['id'] ?? null;
    $status = $_POST['status'] ?? null;
    $token = $_SESSION['token'] ?? '';

    if (!$id || !$status) {
        header('Location: sampah.php');
        exit;
    }

    // Kirim data ke backend
    $response = api_update("/admin/update-status-sampah/$id", [
        'id' => $id,
        'status' => $status
    ], $token);

    // Redirect kembali ke halaman sampah
    header('Location: sampah.php');
    exit;
} else {
    // Akses langsung bukan POST
    header('Location: sampah.php');
    exit;
}
