import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/widgets/squircle.dart';
import '../../../shop/domain/product.dart';

/// Each category gets a small editorial photo + emoji fallback.
String _categoryImage(ProductCategory c) {
  final id = switch (c) {
    ProductCategory.vegetables => 'photo-1540420773420-3366772f4999',
    ProductCategory.herbs => 'photo-1592415486689-125cbbfcbee2',
    ProductCategory.plants => 'photo-1485955900006-10f4d324d411',
    ProductCategory.saplings => 'photo-1542601906990-b4d3fb778b09',
    ProductCategory.seeds => 'photo-1471193945509-9ad0617afabf',
    ProductCategory.tools => 'photo-1585351586075-a05de2bf76dd',
    ProductCategory.organics => 'photo-1467453678174-768ec283a940',
  };
  return 'https://images.unsplash.com/$id?w=240&h=240&fit=crop&auto=format&q=70';
}

class CategoryStrip extends StatelessWidget {
  const CategoryStrip({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    const categories = ProductCategory.values;
    return SizedBox(
      height: 110,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final cat = categories[i];
          return GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              context.push('/shop/${cat.name}');
            },
            child: SizedBox(
              width: 76,
              child: Column(
                children: [
                  Squircle(
                    radius: AppDimensions.radiusTile,
                    color: p.surfaceAlt,
                    border: Border.all(color: p.border),
                    child: SizedBox(
                      width: 72,
                      height: 72,
                      child: CachedNetworkImage(
                        imageUrl: _categoryImage(cat),
                        fit: BoxFit.cover,
                        memCacheWidth: 240,
                        errorWidget: (_, __, ___) => Center(
                          child: Text(cat.emoji,
                              style: const TextStyle(fontSize: 28)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    cat.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: p.ink,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
