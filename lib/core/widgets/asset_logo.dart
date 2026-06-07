import 'package:flutter/material.dart';

/// Bundled-PNG variant of the Verdore mark.
///
/// Use [VerdoreLogoMark] (live `CustomPaint`) when the logo must theme
/// dynamically with the palette. Use [AssetLogo] when you want the pre-rendered
/// sage-badge or cream-bg app-icon look (e.g. About screen, splash credit,
/// share cards).
enum LogoAsset {
  /// Sage badge with the sprout. Transparent square outside the badge.
  badge,

  /// Cream square with subtle sage halo + sprout. Use as a settings logo,
  /// "About this app" hero, etc.
  appIcon,

  /// Tight transparent sprout, no badge. Use over editorial photography.
  glyph,
}

class AssetLogo extends StatelessWidget {
  const AssetLogo({
    super.key,
    this.size = 96,
    this.variant = LogoAsset.badge,
  });

  final double size;
  final LogoAsset variant;

  String _assetFor(double pixelSize) {
    // Pick the smallest bundled size that's >= the requested pixel size,
    // so we never upscale (avoids fuzziness).
    final candidates = switch (variant) {
      LogoAsset.badge => const [
          (32, 'assets/logo/verdore_logo_32.png'),
          (64, 'assets/logo/verdore_logo_64.png'),
          (128, 'assets/logo/verdore_logo_128.png'),
          (192, 'assets/logo/verdore_logo_192.png'),
          (256, 'assets/logo/verdore_logo_256.png'),
          (512, 'assets/logo/verdore_logo_512.png'),
          (1024, 'assets/logo/verdore_logo_1024.png'),
        ],
      LogoAsset.appIcon => const [
          (256, 'assets/logo/verdore_app_icon_256.png'),
          (512, 'assets/logo/verdore_app_icon_512.png'),
          (1024, 'assets/logo/verdore_app_icon_1024.png'),
        ],
      LogoAsset.glyph => const [
          (32, 'assets/logo/verdore_favicon_32.png'),
        ],
    };
    for (final entry in candidates) {
      if (entry.$1 >= pixelSize) return entry.$2;
    }
    return candidates.last.$2;
  }

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final pixelSize = size * dpr;
    return Image.asset(
      _assetFor(pixelSize),
      width: size,
      height: size,
      filterQuality: FilterQuality.medium,
    );
  }
}
