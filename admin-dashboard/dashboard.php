<?php
session_start();
if (!isset($_SESSION['token'])) {
  header("Location: login.php");
  exit;
}

require_once 'api_helper.php';

$token = $_SESSION['token'];
$data = api_get('/admin/statistik', $token);

$totalBerat = $data['total_berat'] ?? 0;
$totalUser = $data['total_user'] ?? 0;
$totalTransaksi = $data['total_transaksi'] ?? 0;
?>

<?php include 'includes/header.php'; ?>
<?php include 'includes/sidebar.php'; ?>


<!-- Main Content -->
<div class="main-content" style="margin-left: 220px;">
  <div class="container-fluid py-4">
    <div class="d-flex justify-content-between align-items-center mb-4">
      <h1 class="h3">Dashboard Admin</h1>
      <span class="text-muted">Selamat datang, <strong><?= $_SESSION['admin_email'] ?? 'Admin' ?></strong></span>
    </div>

    <div class="row g-4">
      <!-- Card 1: Total Sampah -->
      <div class="col-md-6 col-lg-4">
        <div class="card shadow-sm border-0 h-100">
          <div class="card-body d-flex align-items-center">
            <div class="bg-success bg-gradient rounded-circle d-flex justify-content-center align-items-center me-3" style="width: 60px; height: 60px;">
              <i class="bi bi-recycle text-white fs-3"></i>
            </div>
            <div>
              <h6 class="text-muted mb-1">Total Sampah Terverifikasi</h6>
              <h4 class="mb-0"><?= number_format($totalBerat, 2) ?> Kg</h4>
            </div>
          </div>
        </div>
      </div>

      <!-- Card 2: Total User -->
      <div class="col-md-6 col-lg-4">
        <div class="card shadow-sm border-0 h-100">
          <div class="card-body d-flex align-items-center">
            <div class="bg-primary bg-gradient rounded-circle d-flex justify-content-center align-items-center me-3" style="width: 60px; height: 60px;">
              <i class="bi bi-people-fill text-white fs-3"></i>
            </div>
            <div>
              <h6 class="text-muted mb-1">Total User Aktif</h6>
              <h4 class="mb-0"><?= $totalUser ?> Orang</h4>
            </div>
          </div>
        </div>
      </div>

      <!-- Card 3: Total Transaksi -->
      <div class="col-md-12 col-lg-4">
        <div class="card shadow-sm border-0 h-100">
          <div class="card-body d-flex align-items-center">
            <div class="bg-warning bg-gradient rounded-circle d-flex justify-content-center align-items-center me-3" style="width: 60px; height: 60px;">
              <i class="bi bi-arrow-left-right text-dark fs-3"></i>
            </div>
            <div>
              <h6 class="text-muted mb-1">Total Transaksi Sampah</h6>
              <h4 class="mb-0"><?= $totalTransaksi ?> Transaksi</h4>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</div>

<?php include 'includes/footer.php'; ?>
