<?php
session_start();
require_once 'api_helper.php';
require_once 'captcha_config.php';

$captcha = getCaptchaConfig();

$error = '';
$success = '';

if ($_SERVER["REQUEST_METHOD"] == "POST") {

    $email = $_POST['email'];
    $password = $_POST['password'];
    $captchaToken = $_POST['cf-turnstile-response'] ?? '';

    try {

        $response = api_post('/auth/admin/register', [
            'email' => $email,
            'password' => $password,
            'captchaToken' => $captchaToken
        ]);

        if (isset($response['message'])) {
            $success = $response['message'];
        } else {
            $error = $response['message'] ?? 'Registrasi gagal.';
        }

    } catch (Exception $e) {
        $error = $e->getMessage();
    }
}
?>

<!DOCTYPE html>
<html lang="id">
<head>
<script
  src="https://challenges.cloudflare.com/turnstile/v0/api.js"
  async
  defer>
</script>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Register Admin - Trash2Cash</title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.10.5/font/bootstrap-icons.css" rel="stylesheet">
  <style>
    body {
      background: linear-gradient(to right, #00b09b, #96c93d);
      min-height: 100vh;
      display: flex;
      align-items: center;
      justify-content: center;
    }
    .register-card {
      border-radius: 20px;
      overflow: hidden;
    }
    .card-header,
    .card-footer {
      background-color: #fff;
      border: none;
    }
    .form-control:focus {
      box-shadow: none;
      border-color: #00b09b;
    }
    @media (max-width: 576px) {
      .register-card {
        margin: 0 10px;
      }
    }
  </style>
</head>
<body>
  <div class="container py-5">
    <div class="row justify-content-center align-items-center min-vh-100">
      <div class="col-12 col-sm-10 col-md-8 col-lg-6 col-xl-5">
        <div class="card shadow-lg register-card">
          <div class="card-header text-center">
            <h3 class="fw-bold text-success">Register Admin</h3>
            <p class="text-muted mb-0">Trash2Cash System</p>
          </div>
          <div class="card-body px-4 py-3">
            <?php if ($error): ?>
              <div class="alert alert-danger"><?= htmlspecialchars($error) ?></div>
            <?php endif; ?>
            <?php if ($success): ?>
              <div class="alert alert-success"><?= htmlspecialchars($success) ?></div>
            <?php endif; ?>

            <form method="POST">
              <div class="mb-3">
                <label class="form-label">Email</label>
                <div class="input-group">
                  <span class="input-group-text"><i class="bi bi-envelope-fill"></i></span>
                  <input type="email" name="email" required class="form-control form-control-lg w-100">
                </div>
              </div>
              <div class="mb-3">
                <label class="form-label">Password</label>
                <div class="input-group">
                  <span class="input-group-text"><i class="bi bi-lock-fill"></i></span>
                  <input type="password" name="password" required class="form-control form-control-lg w-100">
                </div>
              </div>
              <?php if ($captcha['enabled']): ?>
                <div class="mb-3 d-flex justify-content-center">
                    <div
                        class="cf-turnstile"
                        data-sitekey="<?= htmlspecialchars($captcha['siteKey']) ?>">
                    </div>
                </div>
              <?php endif; ?>
              <div class="d-grid">
                <button type="submit" class="btn btn-success btn-lg">Register</button>
              </div>
            </form>
          </div>
          <div class="card-footer text-center">
            <small>Sudah punya akun? <a href="login.php" class="text-success">Login</a></small>
          </div>
        </div>
      </div>
    </div>
  </div>
</body>
</html>
