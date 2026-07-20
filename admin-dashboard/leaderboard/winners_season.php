<?php
session_start();

include('../includes/header.php');
include('../includes/sidebar.php');

?>

<div
    class="main-content"
    style="
        margin-left:250px;
        padding:24px;
        background:#f4f7fb;
        min-height:100vh;
    ">

    <div class="container-fluid">

        <!-- HEADER -->
        <div class="mb-4">

            <h2
                class="fw-bold mb-1"
                style="color:#1b4332;">

                🏆 Winners Season

            </h2>

            <p class="text-muted mb-0">
                Daftar pemenang leaderboard setiap season
            </p>

        </div>

        <!-- WINNERS TERBARU -->
        <div class="card border-0 shadow-sm rounded-4 mb-4 overflow-hidden">

            <div
                class="card-header border-0 py-3"
                style="
                    background: linear-gradient(
                        135deg,
                        #2e7d32,
                        #43a047
                    );
                    color:white;
                ">

                <h5 class="mb-0 fw-bold">

                    🏅 Winners Season Terakhir

                </h5>

            </div>

            <div class="card-body p-4">

                <div
                    class="row g-4"
                    id="latestWinners">

                    <div class="text-center text-muted">
                        Loading...
                    </div>

                </div>

            </div>

        </div>

        <!-- HISTORY -->
        <div class="card border-0 shadow-sm rounded-4 overflow-hidden">

            <div
                class="card-header bg-white border-0 py-3 px-4 d-flex justify-content-between align-items-center flex-wrap gap-3">

                <div>

                    <h5 class="fw-bold mb-1">

                        📅 History Winners

                    </h5>

                    <small class="text-muted">
                        Riwayat pemenang setiap season
                    </small>

                </div>

                <select
                    id="seasonFilter"
                    class="form-select rounded-pill shadow-sm"
                    style="width:240px;">

                    <option value="">
                        Loading season...
                    </option>

                </select>

            </div>

            <div class="card-body p-4">

                <div class="table-responsive">

                    <table class="table align-middle">

                        <thead>

                            <tr
                                style="
                                    border-bottom:
                                    2px solid #e9ecef;
                                ">

                                <th class="py-3 text-muted">
                                    Rank
                                </th>

                                <th class="py-3 text-muted">
                                    Nama
                                </th>

                                <th class="py-3 text-muted">
                                    Poin
                                </th>

                                <th class="py-3 text-muted">
                                    XP
                                </th>

                            </tr>

                        </thead>

                        <tbody id="winnersTable">

                            <tr>

                                <td
                                    colspan="4"
                                    class="text-center text-muted py-5">

                                    Pilih season terlebih dahulu

                                </td>

                            </tr>

                        </tbody>

                    </table>

                </div>

            </div>

        </div>

    </div>

</div>

<script>

const token = "<?= $_SESSION['token'] ?? '' ?>";


// ==============================
// API BASE
// ==============================

const API_BASE = "http://192.168.18.218:5000";


// ==============================
// LOAD WINNERS TERBARU
// ==============================

async function loadLatestWinners(){

    try{

        const res = await fetch(
            API_BASE + '/api/season/winners-admin/latest',
            {
                headers:{
                    'Authorization':'Bearer '+token
                }
            }
        );

        const result = await res.json();

        if(!result.success) return;

        const winners = result.data.winners;

        const season = result.data.season;

        let html='';

        winners.forEach(w=>{

            let medal="🥉";
            let badgeColor="#cd7f32";

            if(w.rank_position==1){
                medal="🥇";
                badgeColor="#f4b400";
            }

            if(w.rank_position==2){
                medal="🥈";
                badgeColor="#9e9e9e";
            }

            html+=`

            <div class="col-lg-4 col-md-6">

                <div
                    class="card border-0 shadow-sm rounded-4 h-100 overflow-hidden">

                    <div
                        style="
                            height:8px;
                            background:${badgeColor};
                        ">
                    </div>

                    <div class="card-body text-center p-4">

                        <div
                            style="
                                font-size:52px;
                                line-height:1;
                            ">

                            ${medal}

                        </div>

                        <h5 class="fw-bold mt-3 mb-1">

                            ${w.nama}

                        </h5>

                        <div
                            class="text-success fw-semibold mb-2">

                            ${Number(w.poin).toLocaleString()} poin

                        </div>

                        <div class="text-muted small mb-3">

                            ${Number(w.xp).toLocaleString()} XP

                        </div>

                        <span
                            class="badge rounded-pill px-3 py-2"
                            style="
                                background:#eef7ee;
                                color:#2e7d32;
                            ">

                            ${season.nama_season}

                        </span>

                    </div>

                </div>

            </div>

            `;

        });

        document.getElementById(
            "latestWinners"
        ).innerHTML = html;

    }catch(error){

        console.error(error);

    }

}


// ==============================
// LOAD LIST SEASON
// ==============================

async function loadSeasonList(){

    try{

        const res = await fetch(
            API_BASE + '/api/season/list-admin',
            {
                headers:{
                    'Authorization':'Bearer '+token
                }
            }
        );

        const result = await res.json();

        if(!result.success) return;

        const select =
            document.getElementById("seasonFilter");

        select.innerHTML='';

        result.data.forEach(s=>{

            let option =
                document.createElement("option");

            option.value = s.id;

            option.text = s.nama_season;

            select.appendChild(option);

        });

        loadWinnersBySeason(select.value);

    }catch(error){

        console.error(error);

    }

}


// ==============================
// LOAD WINNERS BY SEASON
// ==============================

async function loadWinnersBySeason(seasonId){

    try{

        const res = await fetch(
            `${API_BASE}/api/season/winners-admin?season_id=${seasonId}`,
            {
                headers:{
                    'Authorization':'Bearer '+token
                }
            }
        );

        const result = await res.json();

        if(!result.success) return;

        const winners = result.data.winners;

        let html='';

        winners.forEach(w=>{

            let medal="🥉";

            let badgeColor="#cd7f32";

            if(w.rank_position==1){
                medal="🥇";
                badgeColor="#f4b400";
            }

            if(w.rank_position==2){
                medal="🥈";
                badgeColor="#9e9e9e";
            }

            html += `

            <tr
                style="
                    border-bottom:
                    1px solid #f1f3f5;
                ">

                <td class="py-3">

                    <div
                        class="
                            d-inline-flex
                            align-items-center
                            justify-content-center
                            fw-bold
                            text-white
                        "
                        style="
                            width:42px;
                            height:42px;
                            border-radius:50%;
                            background:${badgeColor};
                        ">

                        ${medal}

                    </div>

                </td>

                <td class="py-3 fw-semibold">

                    ${w.nama}

                </td>

                <td class="py-3">

                    <span
                        class="
                            badge
                            rounded-pill
                            bg-success-subtle
                            text-success
                            px-3
                            py-2
                        ">

                        ${Number(w.poin).toLocaleString()} Poin

                    </span>

                </td>

                <td class="py-3">

                    <span
                        class="
                            badge
                            rounded-pill
                            bg-primary-subtle
                            text-primary
                            px-3
                            py-2
                        ">

                        ${Number(w.xp).toLocaleString()} XP

                    </span>

                </td>

            </tr>

            `;

        });

        document.getElementById(
            "winnersTable"
        ).innerHTML = html;

    }catch(error){

        console.error(error);

    }

}


// ==============================
// EVENT FILTER
// ==============================

document.getElementById(
    "seasonFilter"
).addEventListener(
    "change",
    function(){

        loadWinnersBySeason(this.value);

    }
);


// ==============================
// INIT
// ==============================

loadLatestWinners();

loadSeasonList();

</script>

<?php include('../includes/footer.php'); ?>