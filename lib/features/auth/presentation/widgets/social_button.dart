import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/widgets/squircle.dart';

class SocialButton extends StatelessWidget {
  const SocialButton({
    super.key,
    required this.label,
    required this.iconBuilder,
    required this.onPressed,
  });

  final String label;
  final WidgetBuilder iconBuilder;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onPressed();
      },
      child: Squircle(
        radius: AppDimensions.radiusPill,
        color: p.surface,
        border: Border.all(color: p.border),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              iconBuilder(context),
              const SizedBox(width: 10),
              Text(
                label,
                style: TextStyle(
                  color: p.ink,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Official Google "G" mark — rendered from the bundled PNG asset.
///
/// Caches at 2× the display size so it stays crisp on high-DPR screens
/// without blowing up memory.
class GoogleMark extends StatelessWidget {
  const GoogleMark({super.key, this.size = 18});
  final double size;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return Image.asset(
      'assets/icons/google-logo.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      cacheWidth: (size * dpr).round(),
      filterQuality: FilterQuality.medium,
      semanticLabel: 'Google',
    );
  }
}
