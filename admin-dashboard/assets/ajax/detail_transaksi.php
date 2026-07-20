<?php
session_start();
require_once('../../api_helper.php');

$token = $_SESSION['token'] ?? '';
$uid = $_GET['uid'] ?? '';

$result = api_get_dynamic('/admin/transaksi/' . $uid, $token);

header('Content-Type: application/json');
echo json_encode($result);