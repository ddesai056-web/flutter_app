/// Central place for all image/icon asset paths.
/// Usage: ImageStrings.logo
class ImageStrings {
  ImageStrings._();

  // ==================== BASE PATHS ====================
  static const String _imagePath = 'assets/images';
  static const String _iconPath = 'assets/icons';

  // ==================== LOGOS ====================
  static const String logo = '$_imagePath/logo.png';
  static const String logoWhite = '$_imagePath/logo_white.png';
  static const String splashLogo = '$_imagePath/splash_logo.png';

  // ==================== ONBOARDING ====================
  static const String onboarding1 = '$_imagePath/onboarding_1.png';
  static const String onboarding2 = '$_imagePath/onboarding_2.png';
  static const String onboarding3 = '$_imagePath/onboarding_3.png';

  // ==================== ILLUSTRATIONS ====================
  static const String emptyState = '$_imagePath/empty_state.png';
  static const String noInternet = '$_imagePath/no_internet.png';
  static const String successIllustration = '$_imagePath/success.png';
  static const String errorIllustration = '$_imagePath/error.png';

  // ==================== PLACEHOLDERS ====================
  static const String profilePlaceholder = '$_imagePath/profile_placeholder.png';
  static const String companyPlaceholder = '$_imagePath/company_placeholder.png';

  // ==================== NETWORK IMAGES ====================
  static const String sampleAvatar = 'https://i.pravatar.cc/150?img=5';
  static const String sampleCompanyLogo = 'https://via.placeholder.com/100';
}