import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../constants/app_colors.dart';
import '../constants/app_dimensions.dart';
import 'squircle.dart';

class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.height = 16,
    this.width = double.infinity,
    this.radius = 12,
  });

  final double height;
  final double width;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Shimmer.fromColors(
      baseColor: p.surfaceAlt,
      highlightColor: p.surface,
      period: const Duration(milliseconds: 1100),
      child: Squircle(
        radius: radius,
        color: p.surfaceAlt,
        child: SizedBox(height: height, width: width),
      ),
    );
  }
}

class ProductCardSkeleton extends StatelessWidget {
  const ProductCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Squircle(
      radius: AppDimensions.radiusCard,
      color: p.surface,
      border: Border.all(color: p.border),
      child: const Padding(
        padding: EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: SkeletonBox(radius: AppDimensions.radiusTile),
            ),
            SizedBox(height: 12),
            SkeletonBox(height: 14, width: 130),
            SizedBox(height: 6),
            SkeletonBox(height: 12, width: 90),
            SizedBox(height: 12),
            SkeletonBox(height: 18, width: 60),
          ],
        ),
      ),
    );
  }
}
