<?php

session_start();

include('../../includes/header.php');
include('../../includes/sidebar.php');

require_once('../../api_helper.php');

date_default_timezone_set('Asia/Jakarta');

$page = isset($_GET['page'])
    ? max(1, intval($_GET['page']))
    : 1;

$limit = 10;

$offset = ($page - 1) * $limit;

$token = $_SESSION['token'] ?? '';

// endpoint API
$endpoint =
    "/admin/penukaran-poin?limit=$limit&offset=$offset";

// ambil data API
$response = api_get($endpoint, $token);

// ambil isi data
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

.copy-btn{
    border:none;
    background:transparent;
    color:inherit;
    cursor:pointer;
}

.money-text{
    font-weight:700;
    color:#16a34a;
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

.verify-section{
    background:#fff;
    border:none;
    border-radius:24px;
    padding:24px;
    margin-top:28px;
    box-shadow:0 10px 30px rgba(0,0,0,0.06);
}

.section-title{
    font-size:20px;
    font-weight:700;
    color:#111827;
}

.modern-input{
    height:54px;
    border-radius:16px;
    border:1px solid #e5e7eb;
    padding:0 18px;
    font-weight:500;
    transition:0.2s;
}

.modern-input:focus{
    border-color:#22c55e;
    box-shadow:0 0 0 4px rgba(34,197,94,0.12);
}

.btn-modern{
    height:54px;
    border:none;
    border-radius:16px;
    padding:0 22px;
    font-weight:700;
    background:linear-gradient(
        135deg,
        #22c55e,
        #16a34a
    );
    color:#fff;
    box-shadow:0 10px 20px rgba(34,197,94,0.18);
}

.pagination .page-link{
    border:none;
    border-radius:12px;
    margin:0 4px;
    color:#111827;
    font-weight:600;
    padding:10px 16px;
}

.pagination .active .page-link{
    background:#22c55e;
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
                    Penukaran Poin
                </div>

                <div class="page-subtitle">
                    Riwayat transaksi penukaran poin pengguna
                </div>

            </div>

        </div>

        <!-- TABLE CARD -->
        <div class="modern-card">

            <div class="table-responsive">

                <table class="table table-modern align-middle">

                    <thead>

                        <tr>

                            <th>No</th>

                            <th>UID User</th>

                            <th>Nama</th>

                            <th>Email</th>

                            <th>Poin Ditukar</th>

                            <th>Uang Didapat</th>

                            <th>Kode Verifikasi</th>

                            <th>Tanggal</th>

                            <th>Status</th>

                        </tr>

                    </thead>

                    <tbody>

                        <?php if (!empty($data) && is_array($data)): ?>

                            <?php $no = $offset + 1; ?>

                            <?php foreach ($data as $transaksi): ?>

                                <tr>

                                    <td>
                                        <?= $no++ ?>
                                    </td>

                                    <td>

                                        <span class="uid-badge">

                                            <?= htmlspecialchars(
                                                $transaksi['user_uid'] ?? '-'
                                            ) ?>

                                            <button
                                                class="copy-btn"
                                                onclick="copyText('<?= htmlspecialchars($transaksi['user_uid'] ?? '-') ?>')">

                                                <i class="bi bi-copy"></i>

                                            </button>

                                        </span>

                                    </td>

                                    <td class="fw-semibold">

                                        <?= htmlspecialchars(
                                            $transaksi['nama'] ?? '-'
                                        ) ?>

                                    </td>

                                    <td>

                                        <?= htmlspecialchars(
                                            $transaksi['email'] ?? '-'
                                        ) ?>

                                    </td>

                                    <td>

                                        <span class="point-text">

                                            <?= number_format(
                                                $transaksi['poin_ditukar'] ?? 0,
                                                0,
                                                ',',
                                                '.'
                                            ) ?>

                                        </span>

                                    </td>

                                    <td>

                                        <span class="money-text">

                                            Rp
                                            <?= number_format(
                                                $transaksi['uang_didapat'] ?? 0,
                                                0,
                                                ',',
                                                '.'
                                            ) ?>

                                        </span>

                                    </td>

                                    <td>

                                        <span class="uid-badge">

                                            <?= htmlspecialchars(
                                                $transaksi['kode_verifikasi'] ?? '-'
                                            ) ?>

                                            <button
                                                class="copy-btn"
                                                onclick="copyText('<?= htmlspecialchars($transaksi['kode_verifikasi'] ?? '-') ?>')">

                                                <i class="bi bi-copy"></i>

                                            </button>

                                        </span>

                                    </td>

                                    <td>

                                        <?= !empty($transaksi['tanggal'])
                                            ? date(
                                                'd M Y • H:i',
                                                strtotime($transaksi['tanggal'])
                                            )
                                            : '-'
                                        ?>

                                    </td>

                                    <td>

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

                                                <?= htmlspecialchars(
                                                    $transaksi['status'] ?? '-'
                                                ) ?>

                                            </span>

                                        <?php endif; ?>

                                    </td>

                                </tr>

                            <?php endforeach; ?>

                        <?php else: ?>

                            <tr>

                                <td colspan="9">

                                    <div class="empty-state">

                                        <i class="bi bi-inbox"></i>

                                        <div class="fw-semibold">

                                            Belum ada transaksi penukaran poin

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

        <!-- VERIFIKASI -->
        <div class="verify-section">

            <div class="section-title mb-3">

                🔐 Verifikasi Penukaran Poin

            </div>

            <form
                action="verifikasi_kode.php"
                method="POST"
                class="row g-3">

                <div class="col-md-5">

                    <input
                        type="text"
                        name="kode_verifikasi"
                        class="form-control modern-input"
                        placeholder="Masukkan kode verifikasi"
                        required>

                </div>

                <div class="col-auto">

                    <button
                        type="submit"
                        class="btn btn-modern">

                        <i class="bi bi-check-circle-fill me-2"></i>

                        Verifikasi

                    </button>

                </div>

            </form>

        </div>

        <!-- PAGINATION -->
        <nav class="mt-4">

            <ul class="pagination justify-content-center">

                <?php if ($page > 1): ?>

                    <li class="page-item">

                        <a
                            class="page-link"
                            href="?page=<?= $page - 1 ?>">

                            Sebelumnya

                        </a>

                    </li>

                <?php endif; ?>

                <li class="page-item active">

                    <span class="page-link">

                        <?= $page ?>

                    </span>

                </li>

                <?php if (count($data) === $limit): ?>

                    <li class="page-item">

                        <a
                            class="page-link"
                            href="?page=<?= $page + 1 ?>">

                            Selanjutnya

                        </a>

                    </li>

                <?php endif; ?>

            </ul>

        </nav>

    </div>

</div>

<script>
function copyText(text){

    navigator.clipboard.writeText(text);

    alert('Berhasil disalin');
}
</script>

<?php include('../../includes/footer.php'); ?>