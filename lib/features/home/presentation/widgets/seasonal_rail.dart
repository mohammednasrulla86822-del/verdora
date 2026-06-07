import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/data/mock_data.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/product_image.dart';
import '../../../../core/widgets/squircle.dart';

class SeasonalRail extends StatelessWidget {
  const SeasonalRail({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final picks = MockData.seasonalPicks;
    return SizedBox(
      height: 200,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: picks.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final pick = picks[i];
          return Squircle(
            radius: AppDimensions.radiusCard,
            color: p.surface,
            border: Border.all(color: p.border),
            child: SizedBox(
              width: 140,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Squircle(
                      radius: AppDimensions.radiusInput,
                      color: p.surfaceAlt,
                      child: AspectRatio(
                        aspectRatio: 1.1,
                        child: ProductImage(
                          imageUrl: pick.imageUrl,
                          emoji: pick.emoji,
                          emojiSize: 40,
                          cacheWidth: 320,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pick.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: p.ink,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          inr(pick.price),
                          style: AppTypography.price(p.terracotta, size: 15),
                        ),
                      ],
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
