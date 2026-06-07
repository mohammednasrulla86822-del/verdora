/// Spacing & sizing tokens (4 px base scale).
class AppDimensions {
  AppDimensions._();

  static const double space4 = 4;
  static const double space8 = 8;
  static const double space12 = 12;
  static const double space16 = 16;
  static const double space20 = 20;
  static const double space24 = 24;
  static const double space32 = 32;
  static const double space40 = 40;
  static const double space48 = 48;

  static const double screenPaddingH = 20;
  static const double screenPaddingV = 16;

  // Squircle / superellipse radii.
  static const double radiusInput = 16;
  static const double radiusCard = 24;
  static const double radiusTile = 28;
  static const double radiusPill = 50;

  static const double cornerSmoothing = 0.6;

  // Tap targets.
  static const double tapTargetMin = 48;

  // Floating bottom nav geometry — used by overlays (cart summary, view-cart
  // pill, etc.) that need to dock cleanly above it on every device.
  static const double navPillHeight = 64;
  static const double navOuterPadding = 16;
  static const double navVisualHeight = navPillHeight + navOuterPadding; // 80
}

