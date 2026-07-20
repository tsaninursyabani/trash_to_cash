<?php
session_start();

include('../../includes/header.php');
include('../../includes/sidebar.php');

require_once('../../api_helper.php');

$token = $_SESSION['token'] ?? '';
?>

<style>
body{
    background:#f4f7fb;
}

.page-title{
    font-size:28px;
    font-weight:800;
    color:#1f2937;
}

.modern-card{
    background:#fff;
    border:none;
    border-radius:24px;
    padding:28px;
    box-shadow:0 10px 30px rgba(0,0,0,0.06);
}

.modern-input{
    height:52px;
    border-radius:16px;
    border:1px solid #e5e7eb;
    padding:0 16px;
    font-weight:500;
    transition:0.2s;
}

.modern-input:focus{
    border-color:#22c55e;
    box-shadow:0 0 0 4px rgba(34,197,94,0.12);
}

.search-dropdown{
    border:none;
    border-radius:18px;
    overflow:hidden;
    margin-top:8px;
}

.search-dropdown .list-group-item{
    border:none;
    padding:14px 16px;
    font-weight:500;
}

.search-dropdown .list-group-item:hover{
    background:#f0fdf4;
}

.sampah-card{
    background:#f9fafb;
    border-radius:20px;
    padding:18px;
    margin-bottom:16px;
    border:1px solid #eef2f7;
}

.btn-modern{
    height:56px;
    border:none;
    border-radius:18px;
    font-weight:700;
    font-size:16px;
    background:linear-gradient(
        135deg,
        #22c55e,
        #16a34a
    );
    box-shadow:0 10px 20px rgba(34,197,94,0.18);
}

.info-box{
    border-radius:18px;
    border:none;
    background:#eff6ff;
    padding:18px;
}
</style>

<div class="main-content">
    <div class="container-fluid py-4">

        <div class="d-flex align-items-center mb-4">

            <div>

                <div class="page-title">
                    Input Transaksi Sampah
                </div>

                <div class="text-muted mt-1">
                    Proses transaksi penimbangan sampah pengguna
                </div>

            </div>

        </div>

        <div id="alert-container"></div>

        <form id="transaksiForm" class="modern-card">

            <!-- SEARCH TRANSAKSI -->
            <div class="mb-3 position-relative">

                <label class="form-label">
                    Cari Transaksi UID
                </label>

                <input
                    type="text"
                    id="searchTransaksi"
                    class="form-control modern-input"
                    placeholder="Contoh: TTC-0001-0001"
                    autocomplete="off">

                <input
                    type="hidden"
                    id="transaksi_uid"
                    name="transaksi_uid">

                <div
                    id="searchResult"
                    class="list-group position-absolute w-100 shadow search-dropdown"
                    style="z-index:1000;">
                </div>

            </div>

            <!-- INFO TRANSAKSI -->
            <div id="draft-info" class="mb-3"></div>

            <!-- DETAIL SAMPAH -->
            <div id="sampah-container"></div>

            <div class="d-grid mt-4">
                <button type="submit" class="btn btn-modern text-white">
                    <i class="bi bi-save me-1"></i>
                    Proses Transaksi
                </button>
            </div>

        </form>

    </div>
</div>

<!-- MODAL VERIFIKASI -->
<div
    class="modal fade"
    id="verifikasiModal"
    tabindex="-1"
    aria-labelledby="verifikasiModalLabel"
    aria-hidden="true">

    <div class="modal-dialog modal-dialog-centered">

        <div class="modal-content border-0 rounded-4 shadow-lg">

            <div class="modal-header bg-success text-white border-0 rounded-top-4">

                <h5 class="modal-title" id="verifikasiModalLabel">
                    Transaksi Berhasil
                </h5>

                <button
                    type="button"
                    class="btn-close"
                    data-bs-dismiss="modal"
                    aria-label="Close">
                </button>

            </div>

            <div class="modal-body text-center">

                <p class="fw-bold mb-2">
                    Kode Verifikasi Anda:
                </p>

                <h3
                    id="kodeVerifikasiText"
                    class="text-primary">
                </h3>

            </div>

            <div class="modal-footer">

                <button
                    type="button"
                    class="btn btn-secondary"
                    data-bs-dismiss="modal">

                    Tutup

                </button>

            </div>

        </div>

    </div>

</div>

<script>

const searchInput = document.getElementById('searchTransaksi');
const searchResult = document.getElementById('searchResult');

const transaksiUidInput = document.getElementById('transaksi_uid');

const sampahContainer = document.getElementById('sampah-container');

const draftInfo = document.getElementById('draft-info');

const alertContainer = document.getElementById('alert-container');

let debounce;


// =========================
// SEARCH TRANSAKSI
// =========================

searchInput.addEventListener('keyup', function () {

    clearTimeout(debounce);

    const keyword = this.value.trim();

    if (keyword.length < 2) {

        searchResult.innerHTML = '';

        return;
    }

    debounce = setTimeout(async () => {

        try {

            const response = await fetch(
                `/assets/ajax/search_transaksi.php?q=${encodeURIComponent(keyword)}`
            );

            const data = await response.json();

            let html = '';

            if (data.success && data.data.length > 0) {

                data.data.forEach(item => {

                    html += `
                        <button
                            type="button"
                            class="list-group-item list-group-item-action pilih-transaksi"
                            data-uid="${item.transaksi_uid}">

                            ${item.transaksi_uid}

                        </button>
                    `;
                });

            } else {

                html = `
                    <div class="list-group-item text-muted">
                        Tidak ditemukan
                    </div>
                `;
            }

            searchResult.innerHTML = html;

        } catch (err) {

            console.error(err);
        }

    }, 300);

});


// =========================
// PILIH TRANSAKSI
// =========================

document.addEventListener('click', async function(e) {

    if (!e.target.classList.contains('pilih-transaksi')) return;

    const uid = e.target.dataset.uid;

    transaksiUidInput.value = uid;

    searchInput.value = uid;

    searchResult.innerHTML = '';

    try {

        const response = await fetch(
            `/assets/ajax/detail_transaksi.php?uid=${uid}`
        );

        const data = await response.json();

        if (!data.success) {

            alertContainer.innerHTML = `
                <div class="alert alert-danger">
                    ${data.message}
                </div>
            `;

            return;
        }

        const trx = data.data;

        draftInfo.innerHTML = `
            <div class="info-box">

                <div>
                    <strong>UID:</strong>
                    ${trx.transaksi_uid}
                </div>

                <div>
                    <strong>Status:</strong>
                    ${trx.status}
                </div>

                <div>
                    <strong>Tanggal:</strong>
                    ${trx.tanggal}
                </div>

            </div>
        `;

        sampahContainer.innerHTML = '';

        trx.detail.forEach((item, i) => {

            sampahContainer.innerHTML += `
                <div class="sampah-card">
                    <div class="row g-3 align-items-end">

                        <div class="col-md-5">

                            <label class="form-label">
                                Jenis Sampah
                            </label>

                            <input
                                type="text"
                                class="form-control modern-input"
                                value="${item.jenis}"
                                readonly>

                            <input
                                type="hidden"
                                name="items[${i}][detail_id]"
                                value="${item.id}">

                        </div>

                        <div class="col-md-3">

                            <label class="form-label">
                                Poin / Kg
                            </label>

                            <input
                                type="text"
                                class="form-control modern-input"
                                value="${item.poin_per_kg}"
                                readonly>

                        </div>

                        <div class="col-md-4">

                            <label class="form-label">
                                Berat (Kg)
                            </label>

                            <input
                                type="number"
                                step="0.01"
                                min="0"
                                name="items[${i}][berat]"
                                class="form-control modern-input"
                                placeholder="Masukkan berat"
                                required>

                        </div>
                    </div>

                </div>
            `;
        });

    } catch (err) {

        alertContainer.innerHTML = `
            <div class="alert alert-danger">
                ${err.message}
            </div>
        `;
    }

});


// =========================
// HIDE SEARCH RESULT
// =========================

document.addEventListener('click', function(e) {

    if (
        !searchInput.contains(e.target) &&
        !searchResult.contains(e.target)
    ) {

        searchResult.innerHTML = '';
    }

});


// =========================
// SUBMIT TRANSAKSI
// =========================

document.getElementById('transaksiForm')
.addEventListener('submit', async function(e) {

    e.preventDefault();

    alertContainer.innerHTML = '';

    const transaksiUid = transaksiUidInput.value;

    if (!transaksiUid) {

        alertContainer.innerHTML = `
            <div class="alert alert-danger">
                Pilih transaksi terlebih dahulu.
            </div>
        `;

        return;
    }

    const rows = document.querySelectorAll(
        '#sampah-container .row'
    );

    const items = Array.from(rows).map(row => {

        const detailId = row.querySelector(
            'input[name*="[detail_id]"]'
        ).value;

        const berat = row.querySelector(
            'input[name*="[berat]"]'
        ).value;

        return {
            detail_id: parseInt(detailId),
            berat: parseFloat(berat)
        };

    }).filter(item => !isNaN(item.berat));

    if (items.length === 0) {

        alertContainer.innerHTML = `
            <div class="alert alert-danger">
                Masukkan minimal satu berat sampah.
            </div>
        `;

        return;
    }

    const payload = {
        transaksi_uid: transaksiUid,
        items: items
    };

    try {

        const response = await fetch(
            `<?= "http://192.168.18.218:5000/api" ?>/admin/transaksi/process`,
            {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json',
                    'Authorization': 'Bearer <?= $token ?>'
                },
                body: JSON.stringify(payload)
            }
        );

        const data = await response.json();

        if (response.ok && data.success) {

            document.getElementById('kodeVerifikasiText')
                .textContent = data.data.kode_verifikasi;

            const verifikasiModal = new bootstrap.Modal(
                document.getElementById('verifikasiModal')
            );

            verifikasiModal.show();

            // RESET
            document.getElementById('transaksiForm').reset();

            transaksiUidInput.value = '';

            sampahContainer.innerHTML = '';

            draftInfo.innerHTML = '';

            searchResult.innerHTML = '';

        } else {

            alertContainer.innerHTML = `
                <div class="alert alert-danger">
                    ${data.message || 'Gagal memproses transaksi'}
                </div>
            `;
        }

    } catch (err) {

        alertContainer.innerHTML = `
            <div class="alert alert-danger">
                ${err.message}
            </div>
        `;
    }

});
</script>

<?php include('../../includes/footer.php'); ?>