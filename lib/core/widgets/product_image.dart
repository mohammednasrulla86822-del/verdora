import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../constants/app_colors.dart';

/// Photo with emoji fallback. Used everywhere a product is visualised.
/// Uses [cacheWidth] sized to ~2x logical width so memory stays bounded.
class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.imageUrl,
    required this.emoji,
    this.emojiSize = 56,
    this.fit = BoxFit.cover,
    this.cacheWidth = 400,
    this.heroTag,
    this.gradientOverlay = false,
  });

  final String? imageUrl;
  final String emoji;
  final double emojiSize;
  final BoxFit fit;
  final int cacheWidth;
  final Object? heroTag;
  final bool gradientOverlay;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final emojiFallback = Center(
      child: Text(emoji, style: TextStyle(fontSize: emojiSize)),
    );

    if (imageUrl == null) {
      final wrapped = heroTag == null
          ? emojiFallback
          : Hero(tag: heroTag!, child: Material(color: Colors.transparent, child: emojiFallback));
      return SizedBox.expand(child: wrapped);
    }

    Widget image = CachedNetworkImage(
      imageUrl: imageUrl!,
      fit: fit,
      memCacheWidth: cacheWidth,
      placeholder: (_, __) => Shimmer.fromColors(
        baseColor: p.surfaceAlt,
        highlightColor: p.surface,
        period: const Duration(milliseconds: 1100),
        child: Container(color: p.surfaceAlt),
      ),
      errorWidget: (_, __, ___) => emojiFallback,
      fadeInDuration: const Duration(milliseconds: 220),
    );

    if (gradientOverlay) {
      image = Stack(
        fit: StackFit.expand,
        children: [
          image,
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0),
                  Colors.black.withValues(alpha: 0.45),
                ],
              ),
            ),
          ),
        ],
      );
    }

    if (heroTag != null) {
      image = Hero(tag: heroTag!, child: Material(color: Colors.transparent, child: image));
    }
    return SizedBox.expand(child: image);
  }
}
