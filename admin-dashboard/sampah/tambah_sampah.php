<?php
session_start();

include('../includes/header.php');
include('../includes/sidebar.php');

require_once('../api_helper.php');

$token = $_SESSION['token'] ?? '';

$error = '';
$success = '';

// Jika form disubmit
if ($_SERVER['REQUEST_METHOD'] === 'POST') {

    $jenis = trim($_POST['jenis']);

    $poin_per_kg = intval($_POST['poin_per_kg']);

    if (empty($jenis) || $poin_per_kg <= 0) {

        $error = 'Jenis dan poin per kg wajib diisi dengan benar.';

    } else {

        $data = [
            'jenis' => $jenis,
            'poin_per_kg' => $poin_per_kg
        ];

        $response = api_post(
            '/admin/tambah-sampah',
            $data,
            $token
        );

        if (
            isset($response['success']) &&
            $response['success']
        ) {

            $success =
                'Data jenis sampah berhasil ditambahkan.';

        } else {

            $error =
                $response['message'] ??
                'Gagal menambahkan data.';
        }
    }
}
?>

<style>

body{
    background:#f4f7fb;
}

.page-title{
    font-size:30px;
    font-weight:800;
    color:#111827;
}

.page-subtitle{
    color:#6b7280;
    margin-top:4px;
}

.form-card{
    background:#fff;
    border:none;
    border-radius:28px;
    padding:32px;
    box-shadow:0 10px 30px rgba(0,0,0,0.06);
    max-width:720px;
}

.form-label-modern{
    font-size:14px;
    font-weight:700;
    color:#374151;
    margin-bottom:10px;
}

.modern-input{
    height:56px;
    border-radius:18px;
    border:1px solid #e5e7eb;
    padding:0 18px;
    font-weight:500;
    transition:0.2s;
}

.modern-input:focus{
    border-color:#22c55e;
    box-shadow:0 0 0 4px rgba(34,197,94,0.12);
}

.btn-save{
    border:none;
    border-radius:16px;
    padding:13px 24px;
    font-weight:700;
    background:linear-gradient(
        135deg,
        #22c55e,
        #16a34a
    );
    color:#fff;
    box-shadow:0 10px 20px rgba(34,197,94,0.18);
    transition:0.2s;
}

.btn-save:hover{
    transform:translateY(-1px);
    color:#fff;
}

.btn-back{
    border:none;
    border-radius:16px;
    padding:13px 22px;
    font-weight:700;
    background:#fff;
    color:#111827;
    box-shadow:0 6px 18px rgba(0,0,0,0.06);
    transition:0.2s;
}

.btn-back:hover{
    transform:translateY(-1px);
    color:#111827;
}

.alert-modern{
    border:none;
    border-radius:18px;
    padding:16px 18px;
    font-weight:600;
}
</style>

<div class="main-content" style="margin-left:250px; padding:24px;">

    <div class="container-fluid">

        <!-- HEADER -->
        <div class="mb-4">

            <div class="page-title">
                Tambah Jenis Sampah
            </div>

            <div class="page-subtitle">
                Tambahkan kategori sampah baru beserta poin per kilogram
            </div>

        </div>

        <!-- CARD -->
        <div class="form-card">

            <?php if ($error): ?>

                <div class="alert alert-danger alert-modern mb-4">

                    <i class="bi bi-exclamation-circle-fill me-2"></i>

                    <?= $error ?>

                </div>

            <?php elseif ($success): ?>

                <div class="alert alert-success alert-modern mb-4">

                    <i class="bi bi-check-circle-fill me-2"></i>

                    <?= $success ?>

                </div>

            <?php endif; ?>

            <!-- FORM -->
            <form method="POST">

                <!-- JENIS -->
                <div class="mb-4">

                    <label
                        for="jenis"
                        class="form-label form-label-modern">

                        Jenis Sampah

                    </label>

                    <input
                        type="text"
                        name="jenis"
                        class="form-control modern-input"
                        placeholder="Contoh: Botol Plastik"
                        required>

                </div>

                <!-- POIN -->
                <div class="mb-4">

                    <label
                        for="poin_per_kg"
                        class="form-label form-label-modern">

                        Poin per Kilogram

                    </label>

                    <input
                        type="number"
                        name="poin_per_kg"
                        class="form-control modern-input"
                        min="1"
                        placeholder="Masukkan jumlah poin"
                        required>

                </div>

                <!-- BUTTON -->
                <div class="d-flex gap-3 mt-4">

                    <button
                        type="submit"
                        class="btn btn-save">

                        <i class="bi bi-save-fill me-2"></i>

                        Simpan Data

                    </button>

                    <a
                        href="sampah.php"
                        class="btn btn-back">

                        <i class="bi bi-arrow-left me-2"></i>

                        Kembali

                    </a>

                </div>

            </form>

        </div>

    </div>

</div>

<?php include('../includes/footer.php'); ?>