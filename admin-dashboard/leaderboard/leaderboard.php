<?php
session_start();

include('../includes/header.php');
include('../includes/sidebar.php');

require_once('../api_helper.php');

$token = $_SESSION['token'] ?? '';

$leaderboardData = api_get('/admin/leaderboard', $token);

$leaderboard = $leaderboardData['leaderboard'] ?? [];

?>

<div class="main-content" style="margin-left: 250px; padding: 24px; background: #f4f7fb; min-height: 100vh;">

    <div class="container-fluid">

        <!-- HEADER -->
        <div class="d-flex justify-content-between align-items-center mb-4 flex-wrap gap-3">

            <div>

                <h2 class="fw-bold mb-1" style="color:#1b4332;">
                    🏆 Leaderboard Pengguna
                </h2>

                <p class="text-muted mb-0">
                    Ranking pengguna berdasarkan XP season saat ini
                </p>

            </div>

            <button
                id="resetBtn"
                class="btn btn-danger rounded-pill px-4 shadow-sm"
                onclick="resetSeason()"
                disabled>

                <i class="bi bi-arrow-repeat me-1"></i>
                Reset XP Season

            </button>

        </div>

        <!-- SEASON CARD -->
        <div class="card border-0 shadow-sm rounded-4 mb-4 overflow-hidden">

            <div
                class="card-body p-4"
                style="
                    background: linear-gradient(
                        135deg,
                        #2e7d32,
                        #43a047
                    );
                    color: white;
                ">

                <div class="row align-items-center">

                    <div class="col-lg-8">

                        <div class="d-flex align-items-center mb-3">

                            <div
                                class="d-flex justify-content-center align-items-center rounded-circle me-3"
                                style="
                                    width:60px;
                                    height:60px;
                                    background: rgba(255,255,255,0.15);
                                    font-size:28px;
                                ">

                                🏅

                            </div>

                            <div>

                                <div
                                    class="text-white-50 small mb-1">

                                    Season Aktif

                                </div>

                                <h3
                                    id="seasonName"
                                    class="fw-bold mb-0">

                                </h3>

                            </div>

                        </div>

                        <div class="row g-3 mt-2">

                            <div class="col-md-6">

                                <div
                                    class="p-3 rounded-3"
                                    style="
                                        background: rgba(255,255,255,0.12);
                                    ">

                                    <div class="small text-white-50 mb-1">
                                        📅 Tanggal Mulai
                                    </div>

                                    <div
                                        id="seasonStart"
                                        class="fw-semibold">

                                    </div>

                                </div>

                            </div>

                            <div class="col-md-6">

                                <div
                                    class="p-3 rounded-3"
                                    style="
                                        background: rgba(255,255,255,0.12);
                                    ">

                                    <div class="small text-white-50 mb-1">
                                        🏁 Tanggal Berakhir
                                    </div>

                                    <div
                                        id="seasonEnd"
                                        class="fw-semibold">

                                    </div>

                                </div>

                            </div>

                        </div>

                    </div>

                    <div class="col-lg-4 mt-4 mt-lg-0">

                        <div
                            class="p-4 rounded-4 text-center"
                            style="
                                background: rgba(255,255,255,0.14);
                                backdrop-filter: blur(8px);
                            ">

                            <div class="small text-white-50 mb-2">

                                ⏳ Menuju Reset Berikutnya

                            </div>

                            <h4
                                id="countdown"
                                class="fw-bold mb-0">

                                Memuat...

                            </h4>

                        </div>

                    </div>

                </div>

            </div>

        </div>

        <!-- TABLE CARD -->
        <div class="card border-0 shadow-sm rounded-4">

            <div class="card-body p-4">

                <div class="table-responsive">

                    <table class="table align-middle">

                        <thead>

                            <tr style="border-bottom:2px solid #e9ecef;">

                                <th class="py-3 text-muted">Rank</th>
                                <th class="py-3 text-muted">Nama</th>
                                <th class="py-3 text-muted">Email</th>
                                <th class="py-3 text-muted">XP</th>
                                <th class="py-3 text-muted">Level</th>
                                <th class="py-3 text-muted">Poin</th>

                            </tr>

                        </thead>

                        <tbody>

                            <?php if (count($leaderboard) > 0): ?>

                                <?php foreach ($leaderboard as $user): ?>

                                    <?php
                                        $rank = $user['rank'];

                                        $badgeColor = '#adb5bd';

                                        if ($rank == 1) {
                                            $badgeColor = '#f4b400';
                                        } elseif ($rank == 2) {
                                            $badgeColor = '#9e9e9e';
                                        } elseif ($rank == 3) {
                                            $badgeColor = '#cd7f32';
                                        }
                                    ?>

                                    <tr style="border-bottom:1px solid #f1f3f5;">

                                        <td class="py-3">

                                            <div
                                                class="d-inline-flex align-items-center justify-content-center fw-bold text-white"
                                                style="
                                                    width:42px;
                                                    height:42px;
                                                    border-radius:50%;
                                                    background: <?= $badgeColor ?>;
                                                ">

                                                #<?= htmlspecialchars($user['rank']) ?>

                                            </div>

                                        </td>

                                        <td class="py-3 fw-semibold">

                                            <?= htmlspecialchars($user['nama']) ?>

                                        </td>

                                        <td class="py-3 text-muted">

                                            <?= htmlspecialchars($user['email']) ?>

                                        </td>

                                        <td class="py-3">

                                            <span
                                                class="badge rounded-pill bg-success-subtle text-success px-3 py-2">

                                                <?= number_format($user['xp']) ?> XP

                                            </span>

                                        </td>

                                        <td class="py-3">

                                            <span
                                                class="badge rounded-pill bg-primary-subtle text-primary px-3 py-2">

                                                Lv. <?= htmlspecialchars($user['level']) ?>

                                            </span>

                                        </td>

                                        <td class="py-3 fw-semibold text-dark">

                                            <?= number_format($user['poin']) ?>

                                        </td>

                                    </tr>

                                <?php endforeach; ?>

                            <?php else: ?>

                                <tr>

                                    <td
                                        colspan="6"
                                        class="text-center text-muted py-5">

                                        Belum ada data leaderboard.

                                    </td>

                                </tr>

                            <?php endif; ?>

                        </tbody>

                    </table>

                </div>

            </div>

        </div>

    </div>

</div>

<script>

const token = "<?= $_SESSION['token'] ?? '' ?>";

let countdownInterval = null;

async function loadCountdown() {

    try {

        const res = await fetch(
            'http://192.168.18.218:5000/api/season/current',
            {
                headers: {
                    'Authorization': 'Bearer ' + token
                }
            }
        );

        const result = await res.json();

        if (!result.success) {

            console.error("Gagal mengambil season");

            return;
        }

        const season = result.data;

        if (!season || !season.end_date) return;

        // tampilkan info season
        document.getElementById('seasonName').innerText =
            season.nama_season;

        document.getElementById('seasonStart').innerText =
            season.start_date;

        document.getElementById('seasonEnd').innerText =
            season.end_date;

        const targetDate = new Date(
            season.end_date.replace(' ', 'T')
        );

        if (countdownInterval)
            clearInterval(countdownInterval);

        countdownInterval = setInterval(() => {

            const now = new Date();

            const diff = targetDate - now;

            if (diff <= 0) {

                clearInterval(countdownInterval);

                document.getElementById('countdown').innerText =
                    "Season selesai";

                document.getElementById('resetBtn')
                    .disabled = false;

            } else {

                const days =
                    Math.floor(diff / (1000 * 60 * 60 * 24));

                const hours =
                    Math.floor(
                        (diff / (1000 * 60 * 60)) % 24
                    );

                const minutes =
                    Math.floor(
                        (diff / (1000 * 60)) % 60
                    );

                const seconds =
                    Math.floor(
                        (diff / 1000) % 60
                    );

                document.getElementById('countdown').innerText =
                    `${days}h ${hours}j ${minutes}m ${seconds}s`;

                document.getElementById('resetBtn')
                    .disabled = true;
            }

        }, 1000);

    } catch (error) {

        console.error(
            "Gagal memuat countdown:",
            error
        );

    }

}

async function resetSeason() {

    if (
        !confirm(
            "Yakin ingin reset semua XP user untuk season baru?"
        )
    ) return;

    try {

        const res = await fetch(
            'http://192.168.18.218:5000/api/season/reset',
            {
                method: 'POST',
                headers: {
                    'Authorization': 'Bearer ' + token,
                    'Content-Type': 'application/json'
                }
            }
        );

        const data = await res.json();

        if (!res.ok) {

            alert(
                data.message || "Gagal reset season"
            );

            return;
        }

        alert(
            data.message ||
            "Season berhasil direset!"
        );

        await loadCountdown();

        location.reload();

    } catch (error) {

        alert(
            "Terjadi kesalahan saat mereset season."
        );

        console.error(error);

    }

}

loadCountdown();

</script>

<?php include('../includes/footer.php'); ?>