<?php
session_start();
include('../includes/header.php');
include('../includes/sidebar.php');
require_once('../api_helper.php');

if (!isset($_GET['id'])) {
    echo "<div class='container mt-4'><div class='alert alert-danger'>ID tidak ditemukan.</div></div>";
    include('../includes/footer.php');
    exit;
}

$id = $_GET['id'];
$token = $_SESSION['token'] ?? '';
$error = '';
$success = '';

// Ambil data user dari API
$response = api_get("/admin/user-detail?id=$id", $token);
$user = $response;

// Cek apakah user ditemukan
if (!isset($user['id'])) {
    echo "<div class='container mt-4'><div class='alert alert-warning'>Data user tidak ditemukan.</div></div>";
    include('../includes/footer.php');
    exit;
}

// Jika form disubmit
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $nama = $_POST['nama'];
    $alamat = $_POST['alamat'];
    $poin = intval($_POST['poin']);

    $data = [
        'id' => $id,
        'nama' => $nama,
        'alamat' => $alamat,
        'poin' => $poin
    ];

    $update = api_update('/admin/update-user', $data, $token);

    if (isset($update['message']) && $update['message'] === 'Data user berhasil diperbarui') {
        $success = '✅ Data berhasil diperbarui.';
        $user = array_merge($user, $data);
    } else {
        $error = $update['message'] ?? '❌ Gagal memperbarui data.';
    }
}
?>

<div class="container py-4">
    <h3 class="fw-bold mb-4"><i class="bi bi-person-lines-fill me-2"></i>Edit Data User</h3>

    <?php if ($success): ?>
        <div class="alert alert-success"><?= htmlspecialchars($success) ?></div>
    <?php elseif ($error): ?>
        <div class="alert alert-danger"><?= htmlspecialchars($error) ?></div>
    <?php endif; ?>

    <form method="POST" class="card shadow-sm p-4">
        <div class="mb-3">
            <label for="nama" class="form-label">Nama</label>
            <input type="text" id="nama" name="nama" class="form-control" value="<?= htmlspecialchars($user['nama']) ?>" required>
        </div>
        <div class="mb-3">
            <label for="alamat" class="form-label">Alamat</label>
            <input type="text" id="alamat" name="alamat" class="form-control" value="<?= htmlspecialchars($user['alamat']) ?>" required>
        </div>
        <div class="mb-3">
            <label for="poin" class="form-label">Poin</label>
            <input type="number" id="poin" name="poin" class="form-control" value="<?= htmlspecialchars($user['poin']) ?>" required>
        </div>
        <div class="d-flex justify-content-between mt-4">
            <button type="submit" class="btn btn-primary"><i class="bi bi-save me-1"></i> Simpan Perubahan</button>
            <a href="users.php" class="btn btn-secondary"><i class="bi bi-arrow-left"></i> Kembali</a>
        </div>
    </form>
</div>

<?php include('../includes/footer.php'); ?>
