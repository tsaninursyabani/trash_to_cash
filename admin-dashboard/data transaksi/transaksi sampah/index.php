<?php
session_start();

include('../../includes/header.php');
include('../../includes/sidebar.php');

require_once('../../api_helper.php');

$page = isset($_GET['page'])
  ? max(1, intval($_GET['page']))
  : 1;

$limit = 10;

$offset = ($page - 1) * $limit;

$token = $_SESSION['token'] ?? '';

$endpoint = "/admin/transaksi-sampah?limit=$limit&offset=$offset";

$response = api_get($endpoint, $token);

$data = $response['data'] ?? [];

date_default_timezone_set('Asia/Jakarta');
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

.modern-card{
    background:#fff;
    border:none;
    border-radius:24px;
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
    color:#ffffff !important;
    color:#fff;
    border:none;
    font-size:13px;
    font-weight:700;
    padding:18px 16px;
    white-space:nowrap;
}

.table-modern tbody tr{
    transition:0.2s;
}

.table-modern tbody tr:hover{
    background:#f9fafb;
}

.table-modern tbody td{
    padding:18px 16px;
    vertical-align:middle;
    border-color:#f1f5f9;
}

.uid-badge{
    background:#eff6ff;
    color:#2563eb;
    padding:8px 12px;
    border-radius:12px;
    font-size:13px;
    font-weight:700;
    display:inline-block;
}

.user-badge{
    background:#f0fdf4;
    color:#16a34a;
    padding:7px 11px;
    border-radius:10px;
    font-size:12px;
    font-weight:700;
    display:inline-block;
}

.total-point{
    font-weight:700;
    color:#111827;
}

.xp-text{
    font-weight:700;
    color:#16a34a;
}

.badge-modern{
    padding:8px 12px;
    border-radius:12px;
    font-size:12px;
    font-weight:700;
}

.btn-detail{
    border:none;
    border-radius:12px;
    padding:8px 16px;
    background:linear-gradient(
        135deg,
        #3b82f6,
        #2563eb
    );
    color:#fff;
    font-weight:600;
    transition:0.2s;
}

.btn-detail:hover{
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
                    Transaksi Sampah
                </div>

                <div class="page-subtitle">
                    Daftar seluruh transaksi sampah pengguna
                </div>

            </div>

        </div>

        <!-- CARD -->
        <div class="modern-card">

            <div class="table-responsive">

                <table class="table table-modern align-middle">

                    <thead>

                        <tr>

                            <th>No</th>

                            <th>UID Transaksi</th>

                            <th>UID User</th>

                            <th>Nama User</th>

                            <th>Total Poin</th>

                            <th>XP Didapat</th>

                            <th>Tanggal</th>

                            <th>Status</th>

                            <th class="text-center">
                                Aksi
                            </th>

                        </tr>

                    </thead>

                    <tbody>

                        <?php if (!empty($data) && is_array($data)): ?>

                            <?php $no = 1; ?>

                            <?php foreach ($data as $transaksi): ?>

                                <tr>

                                    <td>
                                        <?= $no++ ?>
                                    </td>

                                    <td>

                                        <span class="uid-badge">

                                            <?= htmlspecialchars($transaksi['transaksi_uid']) ?>

                                        </span>

                                    </td>

                                    <td>

                                        <span class="user-badge">

                                            <?= htmlspecialchars($transaksi['user_uid']) ?>

                                        </span>

                                    </td>

                                    <td class="fw-semibold">

                                        <?= htmlspecialchars($transaksi['nama']) ?>

                                    </td>

                                    <td>

                                        <span class="total-point">

                                            <?= number_format($transaksi['total_poin'], 0, ',', '.') ?>

                                        </span>

                                    </td>

                                    <td>

                                        <span class="xp-text">

                                            +<?= number_format($transaksi['xp_didapat'], 0, ',', '.') ?> XP

                                        </span>

                                    </td>

                                    <td>

                                        <?= date('d M Y • H:i', strtotime($transaksi['tanggal'])) ?>

                                    </td>

                                    <td>

                                        <?php if ($transaksi['status'] === 'terverifikasi'): ?>

                                            <span class="badge bg-success badge-modern">

                                                Terverifikasi

                                            </span>

                                        <?php elseif ($transaksi['status'] === 'pending'): ?>

                                            <span class="badge bg-warning text-dark badge-modern">

                                                Pending

                                            </span>

                                        <?php elseif ($transaksi['status'] === 'menunggu verifikasi'): ?>

                                            <span class="badge bg-info text-dark badge-modern">

                                                Menunggu Verifikasi

                                            </span>

                                        <?php else: ?>

                                            <span class="badge bg-secondary badge-modern">

                                                <?= htmlspecialchars($transaksi['status']) ?>

                                            </span>

                                        <?php endif; ?>

                                    </td>

                                    <td class="text-center">

                                        <a
                                            href="detail.php?uid=<?= urlencode($transaksi['transaksi_uid']) ?>"
                                            class="btn btn-detail">

                                            <i class="bi bi-eye-fill me-1"></i>

                                            Detail

                                        </a>

                                    </td>

                                </tr>

                            <?php endforeach; ?>

                        <?php else: ?>

                            <tr>

                                <td colspan="9">

                                    <div class="empty-state">

                                        <i class="bi bi-inbox"></i>

                                        <div class="fw-semibold">

                                            Belum ada transaksi sampah

                                        </div>

                                        <div class="small mt-1">

                                            Data transaksi akan muncul di sini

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

<?php include('../../includes/footer.php'); ?>