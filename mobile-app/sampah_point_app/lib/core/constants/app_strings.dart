class AppStrings {
  // App Info
  static const String appName = 'Trash2Cash';
  static const String appVersion = '1.0.0';

  // Common
  static const String loading = 'Memuat...';
  static const String retry = 'Coba Lagi';
  static const String success = 'Berhasil!';
  static const String error = 'Terjadi Kesalahan';

  // Auth
  static const String loginTitle = 'Masuk ke Akun Anda';
  static const String registerTitle = 'Buat Akun Baru';
  static const String emailHint = 'contoh@email.com';
  static const String passwordHint = 'Masukkan password';

  // Home
  static const String welcome = 'Selamat Datang';
  static const String totalPoints = 'Total Poin Anda';
  static const String exchangeTrash = 'Tukar Sampah';

  // Transaction
  static const String trashType = 'Jenis Sampah';
  static const String weightHint = 'Berat (kg)';
  static const String calculate = 'Hitung Poin';
  static const String pointEarned = 'Poin Didapat';

  // Validation Messages
  static const String emailEmpty = 'Email tidak boleh kosong';
  static const String emailInvalid = 'Format email tidak valid';
  static const String passwordEmpty = 'Password tidak boleh kosong';
  static const String passwordLength = 'Password minimal 6 karakter';

  // API Error Messages
  static const String networkError = 'Koneksi internet bermasalah';
  static const String serverError = 'Server sedang sibuk';

  // Localization Helper
  static String pointDisplay(int points) => '$points Poin';
  static String weightDisplay(double kg) => '${kg.toStringAsFixed(1)} kg';
}