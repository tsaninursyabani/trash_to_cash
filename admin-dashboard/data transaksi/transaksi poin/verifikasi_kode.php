<?php
session_start();
require_once('../../api_helper.php');

$token = $_SESSION['token'] ?? '';

if ($_SERVER['REQUEST_METHOD'] === 'POST' && !empty($_POST['kode_verifikasi'])) {
    $kode = $_POST['kode_verifikasi'];

    $response = api_post('/admin/konfirmasi-penukaran', [
        'kode_verifikasi' => $kode
    ], $token);

    // Cek respon dan redirect
    if (!empty($response['success']) || isset($response['message'])) {
        header('Location: index.php?success=1');
        exit;
    } else {
        header('Location: index.php?error=1');
        exit;
    }
} else {
    header('Location: index.php?error=1');
    exit;
}
