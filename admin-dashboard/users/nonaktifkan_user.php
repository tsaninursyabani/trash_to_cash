<?php
session_start();
require_once('../api_helper.php');


if (!isset($_POST['id'], $_POST['status'])) {
    header('Location: users.php');
    exit;
}

$id = $_POST['id'];
$status = $_POST['status'];
$token = $_SESSION['token'] ?? '';

$response = api_update("/admin/update-status/$id", [
    'status' => $status
], $token);

// Redirect kembali ke halaman users
header('Location: users.php');
exit;