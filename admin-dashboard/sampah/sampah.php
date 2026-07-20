<?php
session_start();

include('../includes/header.php');
include('../includes/sidebar.php');

require_once('../api_helper.php');

$token = $_SESSION['token'] ?? '';

// Ambil data dari API
$response = api_get('/admin/sampah', $token);

$data = $response['data'] ?? [];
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

.btn-add{
    border:none;
    border-radius:16px;
    padding:12px 18px;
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

.btn-add:hover{
    transform:translateY(-1px);
    color:#fff;
}

.modern-card{
    background:#fff;
    border:none;
    border-radius:26px;
    overflow:hidden;
    box-shadow:0 10px 30px rgba(0,0,0,0.06);
}

.table-modern{
    margin:0;
}

.table-modern thead tr{
    background:#111827;
}

.table-modern thead th{
    background:#111827 !important;
    color:#fff !important;
    border:none;
    padding:18px 16px;
    font-size:13px;
    font-weight:700;
    white-space:nowrap;
}

.table-modern tbody td{
    padding:18px 16px;
    border-color:#f1f5f9;
    vertical-align:middle;
}

.table-modern tbody tr{
    transition:0.2s;
}

.table-modern tbody tr:hover{
    background:#f9fafb;
}

.sampah-badge{
    background:#f0fdf4;
    color:#16a34a;
    padding:8px 12px;
    border-radius:12px;
    display:inline-block;
    font-size:13px;
    font-weight:700;
}

.point-text{
    font-weight:700;
    color:#111827;
}

.badge-modern{
    padding:8px 12px;
    border-radius:12px;
    font-size:12px;
    font-weight:700;
}

.action-group{
    display:flex;
    gap:10px;
    flex-wrap:wrap;
}

.btn-edit{
    border:none;
    border-radius:12px;
    padding:9px 14px;
    background:#facc15;
    color:#111827;
    font-weight:700;
    transition:0.2s;
}

.btn-edit:hover{
    transform:translateY(-1px);
    color:#111827;
}

.btn-status-active{
    border:none;
    border-radius:12px;
    padding:9px 14px;
    background:#ef4444;
    color:#fff;
    font-weight:700;
    transition:0.2s;
}

.btn-status-active:hover{
    transform:translateY(-1px);
    color:#fff;
}

.btn-status-inactive{
    border:none;
    border-radius:12px;
    padding:9px 14px;
    background:#22c55e;
    color:#fff;
    font-weight:700;
    transition:0.2s;
}

.btn-status-inactive:hover{
    transform:translateY(-1px);
    color:#fff;
}

.empty-state{
    padding:50px 20px;
    text-align:center;
    color:#9ca3af;
}

.empty-state i{
    font-size:50px;
    margin-bottom:14px;
}
</style>

<div class="main-content" style="margin-left:250px; padding:24px;">

    <div class="container-fluid">

        <!-- HEADER -->
        <div class="d-flex justify-content-between align-items-center mb-4">

            <div>

                <div class="page-title">
                    Data Jenis Sampah
                </div>

                <div class="page-subtitle">
                    Kelola seluruh jenis sampah dan poin per kilogram
                </div>

            </div>

            <a href="tambah_sampah.php" class="btn btn-add">

                <i class="bi bi-plus-circle-fill me-2"></i>

                Tambah Jenis Sampah

            </a>

        </div>

        <!-- TABLE CARD -->
        <div class="modern-card">

            <div class="table-responsive">

                <table class="table table-modern align-middle">

                    <thead>

                        <tr>

                            <th style="width:5%;">
                                No
                            </th>

                            <th>
                                Jenis Sampah
                            </th>

                            <th>
                                Poin per Kg
                            </th>

                            <th>
                                Status
                            </th>

                            <th style="width:25%;">
                                Aksi
                            </th>

                        </tr>

                    </thead>

                    <tbody>

                        <?php if (!empty($data)): ?>

                            <?php foreach ($data as $index => $sampah): ?>

                                <tr>

                                    <td>

                                        <?= $index + 1 ?>

                                    </td>

                                    <td>

                                        <span class="sampah-badge">

                                            ♻️
                                            <?= htmlspecialchars($sampah['jenis']) ?>

                                        </span>

                                    </td>

                                    <td>

                                        <span class="point-text">

                                            <?= number_format($sampah['poin_per_kg'], 0) ?>

                                            Poin

                                        </span>

                                    </td>

                                    <td>

                                        <?php if ($sampah['status'] === 'aktif'): ?>

                                            <span class="badge bg-success badge-modern">

                                                Aktif

                                            </span>

                                        <?php else: ?>

                                            <span class="badge bg-secondary badge-modern">

                                                Nonaktif

                                            </span>

                                        <?php endif; ?>

                                    </td>

                                    <td>

                                        <div class="action-group">

                                            <a
                                                href="edit_sampah.php?id=<?= $sampah['id'] ?>"
                                                class="btn btn-edit">

                                                <i class="bi bi-pencil-square me-1"></i>

                                                Edit

                                            </a>

                                            <form
                                                action="update_status_sampah.php"
                                                method="POST"
                                                onsubmit="return confirm('Yakin ingin mengubah status?')">

                                                <input
                                                    type="hidden"
                                                    name="id"
                                                    value="<?= $sampah['id'] ?>">

                                                <input
                                                    type="hidden"
                                                    name="status"
                                                    value="<?= $sampah['status'] === 'aktif'
                                                        ? 'nonaktif'
                                                        : 'aktif'
                                                    ?>">

                                                <button
                                                    type="submit"
                                                    class="btn <?= $sampah['status'] === 'aktif'
                                                        ? 'btn-status-active'
                                                        : 'btn-status-inactive'
                                                    ?>">

                                                    <i class="bi <?= $sampah['status'] === 'aktif'
                                                        ? 'bi-x-circle-fill'
                                                        : 'bi-check-circle-fill'
                                                    ?> me-1"></i>

                                                    <?= $sampah['status'] === 'aktif'
                                                        ? 'Nonaktifkan'
                                                        : 'Aktifkan'
                                                    ?>

                                                </button>

                                            </form>

                                        </div>

                                    </td>

                                </tr>

                            <?php endforeach; ?>

                        <?php else: ?>

                            <tr>

                                <td colspan="5">

                                    <div class="empty-state">

                                        <i class="bi bi-inbox"></i>

                                        <div class="fw-semibold">

                                            Belum ada data jenis sampah

                                        </div>

                                        <div class="small mt-1">

                                            Data sampah akan muncul di sini

                                        </div>

                                    </div>

                                </td>

                            </tr>

                        <?php endif; ?>

                    </tbody>

                </table>

            </div>

        </div>

    </div>

</div>

<?php include('../includes/footer.php'); ?>