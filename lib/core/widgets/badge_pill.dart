import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_dimensions.dart';
import '../../features/shop/domain/product.dart';
import 'squircle.dart';

class BadgePill extends StatelessWidget {
  const BadgePill({super.key, required this.badge});
  final ProductBadge badge;

  Color _bg(BuildContext context) {
    final p = context.palette;
    return switch (badge) {
      ProductBadge.fresh || ProductBadge.organic || ProductBadge.eco => p.freshGreen,
      ProductBadge.sale => p.clay,
      ProductBadge.newItem || ProductBadge.rare => p.evergreen,
      ProductBadge.premium || ProductBadge.bestseller || ProductBadge.seasonal => p.honey,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Squircle(
      radius: AppDimensions.radiusPill,
      color: _bg(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        child: Text(
          badge.label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
        ),
      ),
    );
  }
}

class TagPill extends StatelessWidget {
  const TagPill({super.key, required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Squircle(
      radius: AppDimensions.radiusPill,
      color: p.sage,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Text(
          label,
          style: TextStyle(
            color: p.evergreen,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
