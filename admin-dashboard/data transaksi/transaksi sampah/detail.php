<?php

session_start();

include('../../includes/header.php');
include('../../includes/sidebar.php');

require_once('../../api_helper.php');

date_default_timezone_set('Asia/Jakarta');

$token = $_SESSION['token'] ?? '';

// Ambil UID transaksi dari URL
$transaksiUid = $_GET['uid'] ?? null;

// Validasi UID
if (!$transaksiUid) {

    echo "
    <div class='container mt-4'>
        <div class='alert alert-danger'>
            UID transaksi tidak ditemukan.
        </div>
    </div>
    ";

    include('../../includes/footer.php');

    exit;
}

// Ambil data detail transaksi
$response = api_get(
    "/admin/transaksi/detail/$transaksiUid",
    $token
);

// Ambil isi data
$data = $response['data'] ?? [];

// Pisahkan transaksi utama
$transaksi = $data['transaksi'] ?? null;

// Pisahkan detail sampah
$detailSampah = $data['detail_sampah'] ?? [];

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
    border-radius:26px;
    box-shadow:0 10px 30px rgba(0,0,0,0.06);
    overflow:hidden;
}

.section-title{
    font-size:18px;
    font-weight:700;
    color:#111827;
}

.info-item{
    margin-bottom:18px;
}

.info-label{
    font-size:13px;
    color:#6b7280;
    margin-bottom:4px;
}

.info-value{
    font-size:15px;
    font-weight:700;
    color:#111827;
    word-break:break-word;
}

.uid-badge{
    background:#eff6ff;
    color:#2563eb;
    padding:8px 12px;
    border-radius:12px;
    display:inline-flex;
    align-items:center;
    gap:8px;
    font-size:13px;
    font-weight:700;
}

.user-badge{
    background:#f0fdf4;
    color:#16a34a;
    padding:8px 12px;
    border-radius:12px;
    display:inline-block;
    font-size:13px;
    font-weight:700;
}

.verify-badge{
    background:#fef3c7;
    color:#92400e;
    padding:8px 12px;
    border-radius:12px;
    display:inline-flex;
    align-items:center;
    gap:8px;
    font-size:13px;
    font-weight:700;
}

.copy-btn{
    border:none;
    background:transparent;
    color:inherit;
    cursor:pointer;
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

.table-modern tbody tr:hover{
    background:#f9fafb;
}

.badge-modern{
    padding:8px 12px;
    border-radius:12px;
    font-size:12px;
    font-weight:700;
}

.btn-modern{
    border:none;
    border-radius:16px;
    padding:12px 18px;
    font-weight:700;
    background:#fff;
    box-shadow:0 6px 18px rgba(0,0,0,0.06);
}

.empty-state{
    text-align:center;
    padding:50px 20px;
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
                    Detail Transaksi
                </div>

                <div class="page-subtitle">
                    Informasi lengkap transaksi sampah pengguna
                </div>

            </div>

            <a href="index.php" class="btn btn-modern">

                <i class="bi bi-arrow-left me-2"></i>

                Kembali

            </a>

        </div>

        <?php if (!$transaksi): ?>

            <div class="alert alert-danger rounded-4 border-0 shadow-sm">

                Data transaksi tidak ditemukan.

            </div>

        <?php else: ?>

            <!-- INFORMASI TRANSAKSI -->
            <div class="modern-card p-4 mb-4">

                <div class="section-title mb-4">

                    📄 Informasi Transaksi

                </div>

                <div class="row">

                    <!-- LEFT -->
                    <div class="col-lg-6">

                        <div class="info-item">

                            <div class="info-label">

                                UID Transaksi

                            </div>

                            <div class="uid-badge">

                                <?= htmlspecialchars($transaksi['transaksi_uid'] ?? '-') ?>

                                <button
                                    class="copy-btn"
                                    onclick="copyText('<?= htmlspecialchars($transaksi['transaksi_uid'] ?? '-') ?>')">

                                    <i class="bi bi-copy"></i>

                                </button>

                            </div>

                        </div>

                        <div class="info-item">

                            <div class="info-label">

                                UID User

                            </div>

                            <div class="user-badge">

                                <?= htmlspecialchars($transaksi['user_uid'] ?? '-') ?>

                            </div>

                        </div>

                        <div class="info-item">

                            <div class="info-label">

                                Nama User

                            </div>

                            <div class="info-value">

                                <?= htmlspecialchars($transaksi['nama'] ?? '-') ?>

                            </div>

                        </div>

                        <div class="info-item">

                            <div class="info-label">

                                Email

                            </div>

                            <div class="info-value">

                                <?= htmlspecialchars($transaksi['email'] ?? '-') ?>

                            </div>

                        </div>

                    </div>

                    <!-- RIGHT -->
                    <div class="col-lg-6">

                        <div class="info-item">

                            <div class="info-label">

                                Total Poin

                            </div>

                            <div class="info-value">

                                <?= number_format($transaksi['total_poin'] ?? 0, 0, ',', '.') ?>

                            </div>

                        </div>

                        <div class="info-item">

                            <div class="info-label">

                                XP Didapat

                            </div>

                            <div class="info-value text-success">

                                +<?= number_format($transaksi['xp_didapat'] ?? 0, 0, ',', '.') ?> XP

                            </div>

                        </div>

                        <div class="info-item">

                            <div class="info-label">

                                Kode Verifikasi

                            </div>

                            <div class="verify-badge">

                                <?= htmlspecialchars($transaksi['kode_verifikasi'] ?? '-') ?>

                                <button
                                    class="copy-btn"
                                    onclick="copyText('<?= htmlspecialchars($transaksi['kode_verifikasi'] ?? '-') ?>')">

                                    <i class="bi bi-copy"></i>

                                </button>

                            </div>

                        </div>

                        <div class="info-item">

                            <div class="info-label">

                                Tanggal

                            </div>

                            <div class="info-value">

                                <?= !empty($transaksi['tanggal'])
                                    ? date(
                                        'd M Y • H:i',
                                        strtotime($transaksi['tanggal'])
                                    )
                                    : '-'
                                ?>

                            </div>

                        </div>

                        <div class="info-item">

                            <div class="info-label">

                                Status

                            </div>

                            <div>

                                <?php if (($transaksi['status'] ?? '') === 'verified'): ?>

                                    <span class="badge bg-success badge-modern">

                                        Terverifikasi

                                    </span>

                                <?php elseif (($transaksi['status'] ?? '') === 'pending'): ?>

                                    <span class="badge bg-warning text-dark badge-modern">

                                        Pending

                                    </span>

                                <?php elseif (($transaksi['status'] ?? '') === 'menunggu verifikasi'): ?>

                                    <span class="badge bg-info text-dark badge-modern">

                                        Menunggu Verifikasi

                                    </span>

                                <?php else: ?>

                                    <span class="badge bg-secondary badge-modern">

                                        <?= htmlspecialchars($transaksi['status'] ?? '-') ?>

                                    </span>

                                <?php endif; ?>

                            </div>

                        </div>

                    </div>

                </div>

            </div>

            <!-- DETAIL SAMPAH -->
            <div class="modern-card">

                <div class="p-4 pb-0">

                    <div class="section-title">

                        ♻️ Detail Jenis Sampah

                    </div>

                </div>

                <div class="table-responsive mt-4">

                    <table class="table table-modern align-middle">

                        <thead>

                            <tr>

                                <th>No</th>

                                <th>Jenis Sampah</th>

                                <th>Berat (Kg)</th>

                                <th>Poin per Kg</th>

                                <th>Total Poin</th>

                            </tr>

                        </thead>

                        <tbody>

                            <?php if (!empty($detailSampah)): ?>

                                <?php foreach ($detailSampah as $i => $item): ?>

                                    <tr>

                                        <td>
                                            <?= $i + 1 ?>
                                        </td>

                                        <td class="fw-semibold">

                                            <?= htmlspecialchars($item['jenis'] ?? '-') ?>

                                        </td>

                                        <td>

                                            <?= number_format($item['berat'] ?? 0, 2, ',', '.') ?>

                                        </td>

                                        <td>

                                            <?= number_format($item['poin_per_kg'] ?? 0, 0, ',', '.') ?>

                                        </td>

                                        <td class="fw-bold text-success">

                                            <?= number_format($item['poin'] ?? 0, 0, ',', '.') ?>

                                        </td>

                                    </tr>

                                <?php endforeach; ?>

                            <?php else: ?>

                                <tr>

                                    <td colspan="5">

                                        <div class="empty-state">

                                            <i class="bi bi-inbox"></i>

                                            <div class="fw-semibold">

                                                Tidak ada detail sampah

                                            </div>

                                        </div>

                                    </td>

                                </tr>

                            <?php endif; ?>

                        </tbody>

                    </table>

                </div>

            </div>

        <?php endif; ?>

    </div>

</div>

<script>
function copyText(text){

    navigator.clipboard.writeText(text);

    alert('Berhasil disalin');
}
</script>

<?php include('../../includes/footer.php'); ?>