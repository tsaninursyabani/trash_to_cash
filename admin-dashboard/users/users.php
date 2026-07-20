<?php

session_start();

include('../includes/header.php');
include('../includes/sidebar.php');

require_once('../api_helper.php');

date_default_timezone_set('Asia/Jakarta');

$token = $_SESSION['token'] ?? '';

$query = $_GET['q'] ?? '';

$endpoint = '/admin/users';

if (!empty($query)) {

    $endpoint .= '?q=' . urlencode($query);
}

// ambil data user
$response = api_get($endpoint, $token);

$data = $response['users'] ?? [];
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

.search-card{
    background:#fff;
    border:none;
    border-radius:24px;
    padding:20px;
    box-shadow:0 10px 30px rgba(0,0,0,0.05);
    margin-bottom:24px;
    max-width:700px;
}

.search-input{
    height:54px;
    border-radius:16px;
    border:1px solid #e5e7eb;
    padding:0 18px;
    font-weight:500;
}

.search-input:focus{
    border-color:#22c55e;
    box-shadow:0 0 0 4px rgba(34,197,94,0.12);
}

.btn-search{
    height:54px;
    border:none;
    border-radius:16px;
    padding:0 22px;
    font-weight:700;
    background:#111827;
    color:#fff;
}

.btn-search:hover{
    color:#fff;
    opacity:0.95;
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
    display:inline-flex;
    align-items:center;
    gap:8px;
    background:#eff6ff;
    color:#2563eb;
    padding:8px 12px;
    border-radius:12px;
    font-size:13px;
    font-weight:700;
}

.user-name{
    font-weight:700;
    color:#111827;
}

.email-text{
    color:#6b7280;
    font-size:14px;
}

.point-badge{
    background:#f0fdf4;
    color:#16a34a;
    padding:8px 12px;
    border-radius:12px;
    font-weight:700;
    font-size:13px;
    display:inline-block;
}

.xp-badge{
    background:#fef3c7;
    color:#b45309;
    padding:8px 12px;
    border-radius:12px;
    font-weight:700;
    font-size:13px;
    display:inline-block;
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

                    <i class="bi bi-people-fill me-2"></i>

                    Data User

                </div>

                <div class="page-subtitle">
                    Kelola seluruh data pengguna aplikasi
                </div>

            </div>

            <a
                href="tambah_user.php"
                class="btn btn-add">

                <i class="bi bi-plus-circle-fill me-2"></i>

                Tambah User

            </a>

        </div>

        <!-- SEARCH -->
        <div class="search-card">

            <form method="GET" class="row g-3">

                <div class="col-md-9">

                    <input
                        type="text"
                        name="q"
                        class="form-control search-input"
                        placeholder="Cari UID, nama, atau email..."
                        value="<?= htmlspecialchars($query) ?>">

                </div>

                <div class="col-md-3">

                    <button
                        type="submit"
                        class="btn btn-search w-100">

                        <i class="bi bi-search me-1"></i>

                        Cari

                    </button>

                </div>

            </form>

        </div>

        <!-- TABLE -->
        <div class="modern-card">

            <div class="table-responsive">

                <table class="table table-modern align-middle">

                    <thead>

                        <tr>

                            <th>No</th>
                            <th>UID</th>
                            <th>Nama</th>
                            <th>Email</th>
                            <th>Alamat</th>
                            <th>Poin</th>
                            <th>XP</th>
                            <th>Tanggal Dibuat</th>
                            <th>Status</th>
                            <th>Aksi</th>

                        </tr>

                    </thead>

                    <tbody>

                        <?php if (!empty($data)): ?>

                            <?php foreach ($data as $index => $user): ?>

                                <tr>

                                    <td>

                                        <?= $index + 1 ?>

                                    </td>

                                    <td>

                                        <span class="uid-badge">

                                            <i class="bi bi-person-badge"></i>

                                            <?= htmlspecialchars(
                                                $user['uid'] ?? '-'
                                            ) ?>

                                        </span>

                                    </td>

                                    <td>

                                        <div class="user-name">

                                            <?= htmlspecialchars(
                                                $user['nama'] ?? '-'
                                            ) ?>

                                        </div>

                                    </td>

                                    <td>

                                        <div class="email-text">

                                            <?= htmlspecialchars(
                                                $user['email'] ?? '-'
                                            ) ?>

                                        </div>

                                    </td>

                                    <td>

                                        <?= htmlspecialchars(
                                            $user['alamat'] ?? '-'
                                        ) ?>

                                    </td>

                                    <td>

                                        <span class="point-badge">

                                            <?= number_format(
                                                $user['poin'] ?? 0,
                                                0,
                                                ',',
                                                '.'
                                            ) ?>

                                            Poin

                                        </span>

                                    </td>

                                    <td>

                                        <span class="xp-badge">

                                            <?= number_format(
                                                $user['xp'] ?? 0,
                                                0,
                                                ',',
                                                '.'
                                            ) ?>

                                            XP

                                        </span>

                                    </td>

                                    <td>

                                        <?= !empty($user['created_at'])
                                            ? date(
                                                'd-m-Y H:i',
                                                strtotime($user['created_at'])
                                            )
                                            : '-'
                                        ?>

                                    </td>

                                    <td>

                                        <span class="badge <?= ($user['status'] ?? '') === 'aktif'
                                            ? 'bg-success'
                                            : 'bg-secondary'
                                        ?> badge-modern">

                                            <?= ucwords(
                                                $user['status'] ?? '-'
                                            ) ?>

                                        </span>

                                    </td>

                                    <td>

                                        <div class="action-group">

                                            <a
                                                href="edit_user.php?id=<?= $user['id'] ?>"
                                                class="btn btn-edit">

                                                <i class="bi bi-pencil-square me-1"></i>

                                                Edit

                                            </a>

                                            <form
                                                action="nonaktifkan_user.php"
                                                method="POST"
                                                onsubmit="return confirm('Yakin ingin mengubah status user ini?')">

                                                <input
                                                    type="hidden"
                                                    name="id"
                                                    value="<?= $user['id'] ?>">

                                                <input
                                                    type="hidden"
                                                    name="status"
                                                    value="<?= ($user['status'] ?? '') === 'aktif'
                                                        ? 'nonaktif'
                                                        : 'aktif'
                                                    ?>">

                                                <button
                                                    type="submit"
                                                    class="btn <?= ($user['status'] ?? '') === 'aktif'
                                                        ? 'btn-status-active'
                                                        : 'btn-status-inactive'
                                                    ?>">

                                                    <i class="bi <?= ($user['status'] ?? '') === 'aktif'
                                                        ? 'bi-person-x-fill'
                                                        : 'bi-person-check-fill'
                                                    ?> me-1"></i>

                                                    <?= ($user['status'] ?? '') === 'aktif'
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

                                <td colspan="10">

                                    <div class="empty-state">

                                        <i class="bi bi-people"></i>

                                        <div class="fw-semibold">

                                            Tidak ada data user

                                        </div>

                                        <div class="small mt-1">

                                            Data pengguna akan muncul di sini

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