class AppImages {
  // Logo & Branding
  static const String logo = 'assets/images/logo.png';
  static const String logoWhite = 'assets/images/logo_white.png';

  // Icons
  static const String icTrash = 'assets/icons/ic_trash.png';
  static const String icCoin = 'assets/icons/ic_coin.png';
  static const String icProfile = 'assets/icons/ic_profile.png';

  // Ilustrasi
  static const String illEmpty = 'assets/illustrations/empty.png';
  static const String illSuccess = 'assets/illustrations/success.png';

  // Kategori Sampah
  static const String imgPlastic = 'assets/images/plastic.png';
  static const String imgPaper = 'assets/images/paper.png';
  static const String imgMetal = 'assets/images/metal.png';

  // Lottie Animations
  static const String lottieLoading = 'assets/lottie/loading.json';
  static const String lottieSuccess = 'assets/lottie/success.json';

  // Method untuk memuat gambar dengan error handling
  static String getImagePath(String imageName) {
    try {
      return 'assets/images/$imageName.png';
    } catch (e) {
      return illEmpty; // Fallback image
    }
  }
}