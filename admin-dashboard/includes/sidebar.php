<!-- sidebar.php -->
<div class="sidebar d-flex flex-column vh-100 shadow">
  <div class="text-white text-center py-3 border-bottom fw-bold fs-5 bg-dark">
    Trash2Cash
  </div>

  <a href="/dashboard.php" class="nav-link">
    <i class="bi bi-speedometer2 me-2"></i>Dashboard
  </a>

  <a href="/sampah/sampah.php" class="nav-link">
    <i class="bi bi-recycle me-2"></i>Data Sampah
  </a>

  <a href="/users/users.php" class="nav-link">
    <i class="bi bi-people-fill me-2"></i>Data User
  </a>

  <!-- Dropdown Leaderboard -->
  <div class="dropdown-nav">
    <a href="#" class="nav-link dropdown-toggle-custom" onclick="toggleDropdown(event)">
      <i class="bi bi-trophy me-2"></i>Leaderboard
    </a>

    <div class="dropdown-content">
      <a href="/leaderboard/leaderboard.php" class="nav-sublink">
        Leaderboard
      </a>
      <a href="/leaderboard/winners_season.php" class="nav-sublink">
        Winner Season
      </a>
    </div>
  </div>

  <!-- Dropdown Transaksi -->
  <div class="dropdown-nav">
    <a href="#" class="nav-link dropdown-toggle-custom" onclick="toggleDropdown(event)">
      <i class="bi bi-folder2-open me-2"></i>Data Transaksi
    </a>

    <div class="dropdown-content">
      <a href="/data transaksi/transaksi poin/index.php" class="nav-sublink">
        Transaksi Poin
      </a>
      <a href="/data transaksi/transaksi sampah/index.php" class="nav-sublink">
        Transaksi Sampah
      </a>
    </div>
  </div>

  <a href="/data transaksi/transaksi sampah/input_sampah.php" class="nav-link">
    <i class="bi bi-pencil-square me-2"></i>Input Sampah
  </a>

  <a href="/logout.php" class="nav-link text-danger mt-auto border-top">
    <i class="bi bi-box-arrow-right me-2"></i>Logout
  </a>
</div>

<!-- CSS -->
<style>
  .sidebar {
    width: 220px;
    background: #2c3e50;
    position: fixed;
    top: 0;
    left: 0;
    overflow-y: auto;
    z-index: 1000;
  }

  .nav-link {
    display: block;
    color: #ecf0f1;
    padding: 12px 20px;
    text-decoration: none;
    font-size: 15px;
    border-bottom: 1px solid rgba(255,255,255,.05);
    transition: .3s;
  }

  .nav-link:hover {
    background: #3c5d6d;
    padding-left: 24px;
    color: white;
  }

  .dropdown-toggle-custom::after {
    content: "▼";
    float: right;
    font-size: 10px;
    margin-top: 4px;
    transition: transform .3s ease;
  }

  .dropdown-toggle-custom.active::after {
    transform: rotate(180deg);
  }

  .dropdown-content {
    max-height: 0;
    overflow: hidden;
    transition: max-height .35s ease;
    background: #34495e;
  }

  .nav-sublink {
    display: block;
    padding: 10px 36px;
    font-size: 14px;
    color: #bdc3c7;
    text-decoration: none;
    transition: .3s;
  }

  .nav-sublink:hover {
    background: #3c5d6d;
    color: white;
    padding-left: 40px;
  }

  .border-top {
    border-top: 1px solid rgba(255,255,255,.05);
  }
</style>

<!-- JavaScript -->
<script>
  function toggleDropdown(e) {
    e.preventDefault();

    const toggle = e.currentTarget;
    const content = toggle.nextElementSibling;

    toggle.classList.toggle("active");

    if (content.style.maxHeight) {
      content.style.maxHeight = null;
    } else {
      content.style.maxHeight = content.scrollHeight + "px";
    }
  }
</script>

<!-- Bootstrap Icons -->
<link
  href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.10.5/font/bootstrap-icons.css"
  rel="stylesheet"
/>