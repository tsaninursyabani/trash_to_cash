<?php
session_start();
include('../includes/header.php');
include('../includes/sidebar.php');
require_once('../api_helper.php');

$token = $_SESSION['token'] ?? '';
$error = '';
$success = '';

// Proses form submit
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $nama = $_POST['nama'];
    $email = $_POST['email'];
    $alamat = $_POST['alamat'];
    $poin = intval($_POST['poin']);
    $password = $_POST['password'];

    // Data yang dikirim ke API
    $data = [
        'nama' => $nama,
        'email' => $email,
        'alamat' => $alamat,
        'poin' => $poin,
        'password' => $password
    ];

    $response = api_post('/admin/create-user', $data, $token);

    if (isset($response['success']) && $response['success']) {
        $success = 'User berhasil ditambahkan.';
    } else {
        $error = $response['message'] ?? 'Gagal menambahkan user.';
    }
}
?>

<div class="container mt-4">
    <h2>Tambah User Baru</h2>

    <?php if ($success): ?>
        <div class="alert alert-success"><?= htmlspecialchars($success) ?></div>
    <?php elseif ($error): ?>
        <div class="alert alert-danger"><?= htmlspecialchars($error) ?></div>
    <?php endif; ?>

    <form method="POST">
        <div class="mb-3">
            <label>Nama</label>
            <input type="text" name="nama" class="form-control" required>
        </div>
        <div class="mb-3">
            <label>Email</label>
            <input type="email" name="email" class="form-control" required>
        </div>
        <div class="mb-3">
            <label>Alamat</label>
            <input type="text" name="alamat" class="form-control">
        </div>
        <div class="mb-3">
            <label>Poin</label>
            <input type="number" name="poin" class="form-control" value="0">
        </div>
        <div class="mb-3">
            <label>Password</label>
            <input type="password" name="password" class="form-control" required>
        </div>
        <button type="submit" class="btn btn-primary">Tambah User</button>
        <a href="users.php" class="btn btn-secondary">Kembali</a>
    </form>
</div>

<?php include('../includes/footer.php'); ?>
