import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/cart/presentation/cubit/cart_cubit.dart';
import '../../features/product_detail/presentation/pages/product_detail_page.dart';
import '../../features/shop/domain/product.dart';
import '../../features/wishlist/presentation/cubit/wishlist_cubit.dart';
import '../constants/app_colors.dart';
import '../constants/app_dimensions.dart';
import '../constants/app_typography.dart';
import '../motion/springs.dart';
import '../utils/currency_formatter.dart';
import 'badge_pill.dart';
import 'product_image.dart';
import 'squircle.dart';

class ProductCard extends StatefulWidget {
  const ProductCard({super.key, required this.product});
  final Product product;

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool _adding = false;

  Future<void> _add() async {
    HapticFeedback.lightImpact();
    context.read<CartCubit>().add(widget.product);
    setState(() => _adding = true);
    await Future<void>.delayed(const Duration(milliseconds: 260));
    if (mounted) setState(() => _adding = false);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final product = widget.product;

    return OpenContainer<void>(
      transitionDuration: Springs.long,
      transitionType: ContainerTransitionType.fadeThrough,
      openColor: p.bg,
      closedColor: p.surface,
      closedElevation: 0,
      openElevation: 0,
      closedShape: squircle(
        radius: AppDimensions.radiusCard,
        borderColor: p.border,
        borderWidth: 1,
      ),
      openBuilder: (_, __) => ProductDetailPage(product: product),
      closedBuilder: (context, openContainer) {
        return InkWell(
          onTap: openContainer,
          onLongPress: () => _showPeek(context, product),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Photo hero tile with emoji fallback.
                Squircle(
                  radius: AppDimensions.radiusTile,
                  color: p.surfaceAlt,
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Stack(
                      children: [
                        ProductImage(
                          imageUrl: product.imageUrl,
                          emoji: product.emoji,
                          heroTag: 'product-${product.id}',
                          emojiSize: 64,
                        ),
                        if (product.badge != null)
                          Positioned(
                              top: 8,
                              left: 8,
                              child: BadgePill(badge: product.badge!)),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: _WishlistHeart(productId: product.id),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(fontSize: 14),
                ),
                const SizedBox(height: 2),
                Text(
                  product.detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(inr(product.price), style: AppTypography.price(p.terracotta, size: 16)),
                    const SizedBox(width: 6),
                    if (product.mrp > product.price)
                      Text(
                        inr(product.mrp),
                        style: TextStyle(
                          color: p.inkMuted,
                          fontSize: 11,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    const Spacer(),
                    _AddButton(adding: _adding, onTap: _add),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.adding, required this.onTap});
  final bool adding;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return RepaintBoundary(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedScale(
          duration: Springs.short,
          curve: Curves.easeOutBack,
          scale: adding ? 1.2 : 1.0,
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: p.evergreen,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: p.evergreen.withValues(alpha: 0.30),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(Icons.add, color: Colors.white, size: 18),
          ),
        ),
      ),
    );
  }
}

void _showPeek(BuildContext context, Product product) {
  final p = context.palette;
  HapticFeedback.mediumImpact();
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (_) => Padding(
      padding: const EdgeInsets.all(16),
      child: Squircle(
        radius: AppDimensions.radiusTile,
        color: p.surface,
        border: Border.all(color: p.border),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Squircle(
                radius: AppDimensions.radiusTile,
                color: p.surfaceAlt,
                child: SizedBox(
                  height: 140,
                  width: double.infinity,
                  child: ProductImage(
                    imageUrl: product.imageUrl,
                    emoji: product.emoji,
                    emojiSize: 72,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(product.name, style: Theme.of(context).textTheme.titleMedium),
              Text(product.detail, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 12),
              Text(inr(product.price), style: AppTypography.price(p.terracotta, size: 20)),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Small heart toggle that lives on the product card's photo tile. Reads
/// from the global [WishlistCubit] so it stays in sync everywhere.
class _WishlistHeart extends StatelessWidget {
  const _WishlistHeart({required this.productId});
  final String productId;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return BlocBuilder<WishlistCubit, Set<String>>(
      builder: (context, ids) {
        final saved = ids.contains(productId);
        return GestureDetector(
          onTap: () {
            HapticFeedback.lightImpact();
            context.read<WishlistCubit>().toggle(productId);
          },
          child: AnimatedContainer(
            duration: Springs.short,
            curve: Curves.easeOutCubic,
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: p.surface.withValues(alpha: 0.92),
              boxShadow: [
                BoxShadow(
                  color: p.ink.withValues(alpha: 0.10),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: AnimatedSwitcher(
              duration: Springs.short,
              transitionBuilder: (child, anim) => ScaleTransition(
                scale: anim,
                child: child,
              ),
              child: Icon(
                saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                key: ValueKey(saved),
                size: 16,
                color: saved ? p.clay : p.inkMuted,
              ),
            ),
          ),
        );
      },
    );
  }
}

