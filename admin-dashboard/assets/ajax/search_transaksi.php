<?php

session_start();

header('Content-Type: application/json');

require_once('../../api_helper.php');

$token = $_SESSION['token'] ?? '';

$q = $_GET['q'] ?? '';

$result = api_get_dynamic(
    '/admin/transaksi/search?q=' . urlencode($q),
    $token
);

echo json_encode($result);