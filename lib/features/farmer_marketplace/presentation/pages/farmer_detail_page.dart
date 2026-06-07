import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/data/mock_data.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/product_card.dart';
import '../../../../core/widgets/squircle.dart';

class FarmerDetailPage extends StatelessWidget {
  const FarmerDetailPage({super.key, required this.farmerId});
  final String farmerId;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final farmer = MockData.farmers
        .where((f) => f.id == farmerId)
        .cast<dynamic>()
        .firstOrNull;
    final portrait = MockData.farmerPortraits[farmerId];
    if (farmer == null) {
      return Scaffold(
        backgroundColor: p.bg,
        body: EmptyState(
          title: 'Farmer not found',
          subtitle: 'Try going back to the marketplace.',
          onRetry: () => Navigator.of(context).maybePop(),
          retryLabel: 'Back',
        ),
      );
    }
    final products = MockData.products
        .where((prod) => farmer.products.contains(prod.id))
        .toList();
    return Scaffold(
      backgroundColor: p.bg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 220,
            backgroundColor: const Color(0xFF14352A),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              onPressed: () => Navigator.of(context).maybePop(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: DecoratedBox(
                decoration: const BoxDecoration(gradient: AppColors.forestDeep),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.12),
                            border: Border.all(color: AppColors.honeyDark, width: 2),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: portrait == null
                              ? Center(
                                  child: Text(farmer.emoji as String,
                                      style: const TextStyle(fontSize: 30)),
                                )
                              : CachedNetworkImage(
                                  imageUrl: portrait,
                                  fit: BoxFit.cover,
                                  memCacheWidth: 240,
                                  errorWidget: (_, __, ___) => Center(
                                    child: Text(farmer.emoji as String,
                                        style: const TextStyle(fontSize: 30)),
                                  ),
                                ),
                        ),
                        const SizedBox(height: 10),
                        Text(farmer.name as String,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w800)),
                        Text(farmer.village as String,
                            style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.75),
                                fontSize: 13)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Squircle(
                radius: AppDimensions.radiusCard,
                color: p.surface,
                border: Border.all(color: p.border),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.star_rounded, color: p.honey, size: 18),
                          const SizedBox(width: 4),
                          Text('${farmer.rating}',
                              style: TextStyle(
                                  color: p.ink, fontWeight: FontWeight.w700)),
                          const SizedBox(width: 10),
                          Text('${farmer.years} years farming',
                              style: TextStyle(color: p.inkSoft, fontSize: 13)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(farmer.bio as String,
                          style: TextStyle(color: p.ink, height: 1.5)),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text('Available from this farm',
                  style: Theme.of(context).textTheme.titleMedium),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.66,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, i) => ProductCard(product: products[i]),
                childCount: products.length,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
