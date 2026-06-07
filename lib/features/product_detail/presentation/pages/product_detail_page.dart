import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/motion/springs.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/badge_pill.dart';
import '../../../../core/widgets/ember_button.dart';
import '../../../../core/widgets/product_image.dart';
import '../../../../core/widgets/squircle.dart';
import '../../../../core/widgets/toast.dart';
import '../../../cart/presentation/cubit/cart_cubit.dart';
import '../../../shop/domain/product.dart';
import '../../../wishlist/presentation/cubit/wishlist_cubit.dart';
import '../cubit/product_detail_cubit.dart';

class ProductDetailPage extends StatelessWidget {
  const ProductDetailPage({super.key, required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProductDetailCubit(),
      child: _ProductDetailView(product: product),
    );
  }
}

class _ProductDetailView extends StatefulWidget {
  const _ProductDetailView({required this.product});
  final Product product;

  @override
  State<_ProductDetailView> createState() => _ProductDetailViewState();
}

class _ProductDetailViewState extends State<_ProductDetailView> {
  late final ConfettiController _confetti;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(milliseconds: 900));
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  void _addToCart() {
    final qty = context.read<ProductDetailCubit>().state.quantity;
    final cart = context.read<CartCubit>();
    for (var i = 0; i < qty; i++) {
      cart.add(widget.product);
    }
    HapticFeedback.mediumImpact();
    _confetti.play();
    showVerdoreToast(
      context,
      emoji: '🌿',
      message: '${widget.product.name} added to cart',
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final product = widget.product;
    return Scaffold(
      backgroundColor: p.bg,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                backgroundColor: p.bg,
                surfaceTintColor: Colors.transparent,
                elevation: 0,
                leading: _CircleAction(
                  icon: Icons.arrow_back_rounded,
                  onTap: () => Navigator.of(context).maybePop(),
                ),
                actions: [
                  _CircleAction(icon: Icons.ios_share_rounded, onTap: () {
                    showVerdoreToast(context, emoji: '🔗', message: 'Link copied');
                  }),
                  const SizedBox(width: 12),
                ],
                expandedHeight: 320,
                flexibleSpace: FlexibleSpaceBar(
                  background: DecoratedBox(
                    decoration: BoxDecoration(gradient: context.heroWashGradient),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 60, 20, 16),
                      child: Squircle(
                        radius: AppDimensions.radiusTile,
                        color: p.surfaceAlt,
                        child: ProductImage(
                          imageUrl: product.imageUrl,
                          emoji: product.emoji,
                          heroTag: 'product-${product.id}',
                          emojiSize: 140,
                          cacheWidth: 900,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 140),
                sliver: SliverList.list(
                  children: [
                    if (product.badge != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(children: [BadgePill(badge: product.badge!)]),
                      ),
                    Text(product.name, style: Theme.of(context).textTheme.titleLarge),
                    if (product.latin != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          product.latin!,
                          style: TextStyle(
                            color: p.inkSoft,
                            fontStyle: FontStyle.italic,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.star_rounded, color: p.honey, size: 18),
                        const SizedBox(width: 4),
                        Text(
                          '${product.rating}',
                          style: TextStyle(fontWeight: FontWeight.w700, color: p.ink),
                        ),
                        const SizedBox(width: 6),
                        Text('(${product.reviews} reviews)',
                            style: TextStyle(color: p.inkMuted, fontSize: 13)),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Text(inr(product.price),
                            style: AppTypography.price(p.terracotta, size: 24))
                            .animate()
                            .fadeIn(duration: 280.ms)
                            .slideY(begin: 0.1, end: 0, curve: Springs.entry),
                        const SizedBox(width: 8),
                        Text(
                          inr(product.mrp),
                          style: TextStyle(
                            color: p.inkMuted,
                            fontSize: 14,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                        const SizedBox(width: 10),
                        if (product.savingsPercent > 0)
                          Squircle(
                            radius: AppDimensions.radiusPill,
                            color: p.freshGreen,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              child: Text(
                                'Save ${product.savingsPercent}%',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(product.detail,
                        style: TextStyle(color: p.inkSoft, fontSize: 14)),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: product.tags.map((t) => TagPill(label: t)).toList(),
                    ),
                    const SizedBox(height: 24),
                    _PlantCareGrid(product: product),
                    const SizedBox(height: 24),
                    _GrowthTimeline(),
                    const SizedBox(height: 24),
                    _DeliveryCard(),
                    const SizedBox(height: 20),
                    _QuantitySelector(),
                  ],
                ),
              ),
            ],
          ),
          // Sticky bottom action bar.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _StickyBuyBar(
              onAdd: _addToCart,
              productId: widget.product.id,
            ),
          ),
          // Confetti overlay.
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confetti,
              blastDirectionality: BlastDirectionality.explosive,
              numberOfParticles: 20,
              emissionFrequency: 0.05,
              maxBlastForce: 14,
              minBlastForce: 6,
              gravity: 0.4,
              colors: [p.freshGreen, p.honey, p.terracotta, p.fern],
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleAction extends StatelessWidget {
  const _CircleAction({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Material(
        color: p.surface.withValues(alpha: 0.9),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 38,
            height: 38,
            child: Icon(icon, color: p.ink, size: 19),
          ),
        ),
      ),
    );
  }
}

class _PlantCareGrid extends StatelessWidget {
  final Product product;
  const _PlantCareGrid({required this.product});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final items = product.category == ProductCategory.plants ||
            product.category == ProductCategory.saplings
        ? const [
            ('💧', 'Water', 'Twice a week'),
            ('☀️', 'Sunlight', 'Bright indirect'),
            ('🌡️', 'Temp', '18–28°C'),
            ('🌱', 'Fertilizer', 'Monthly'),
            ('🪴', 'Soil', 'Well-drained'),
            ('🌬️', 'Air', 'Good airflow'),
          ]
        : const [
            ('🧊', 'Store', 'Refrigerate'),
            ('🍽️', 'Use within', '5 days'),
            ('🌿', 'Origin', 'Coimbatore'),
            ('🚜', 'Harvested', 'Yesterday'),
            ('🚛', 'Delivery', 'Same day'),
            ('♻️', 'Packaging', 'Compostable'),
          ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          product.category == ProductCategory.plants ||
                  product.category == ProductCategory.saplings
              ? 'Care guide'
              : 'Freshness',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 10),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 3,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.05,
          children: items.map((e) {
            return Squircle(
              radius: AppDimensions.radiusInput,
              color: p.surfaceAlt,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(e.$1, style: const TextStyle(fontSize: 22)),
                    const SizedBox(height: 6),
                    Text(e.$2, style: TextStyle(color: p.inkMuted, fontSize: 11)),
                    Text(
                      e.$3,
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
          }).toList(),
        ),
      ],
    );
  }
}

class _GrowthTimeline extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    const steps = [
      ('Seeded', true),
      ('Sprouted', true),
      ('Growing', false),
      ('Ready', false),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Growth timeline', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 12),
        Row(
          children: List.generate(steps.length, (i) {
            final (label, done) = steps[i];
            final current = i == 2;
            return Expanded(
              child: Column(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: done ? p.fern : (current ? p.honey : p.surfaceAlt),
                      border: current ? Border.all(color: p.honey, width: 2.5) : null,
                    ),
                    child: done
                        ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
                        : Center(
                            child: Text(
                              '${i + 1}',
                              style: TextStyle(
                                color: current ? Colors.white : p.inkMuted,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    label,
                    style: TextStyle(
                      color: done || current ? p.ink : p.inkMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _DeliveryCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Squircle(
      radius: AppDimensions.radiusCard,
      color: p.surfaceAlt,
      border: Border.all(color: p.border),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: p.fern.withValues(alpha: 0.18),
              child: Icon(Icons.local_shipping_rounded, color: p.fern),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Delivered today by 6:00 PM',
                      style: TextStyle(color: p.ink, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text('Free delivery for orders ₹299+',
                      style: TextStyle(color: p.inkSoft, fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuantitySelector extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return BlocBuilder<ProductDetailCubit, ProductDetailState>(
      builder: (context, state) {
        return Row(
          children: [
            Text('Quantity', style: Theme.of(context).textTheme.titleSmall),
            const Spacer(),
            Squircle(
              radius: AppDimensions.radiusPill,
              color: p.surfaceAlt,
              border: Border.all(color: p.border),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove_rounded),
                      color: p.ink,
                      onPressed: () => context.read<ProductDetailCubit>().decrement(),
                    ),
                    SizedBox(
                      width: 22,
                      child: Text('${state.quantity}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_rounded),
                      color: p.ink,
                      onPressed: () => context.read<ProductDetailCubit>().increment(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StickyBuyBar extends StatelessWidget {
  const _StickyBuyBar({required this.onAdd, required this.productId});
  final VoidCallback onAdd;
  final String productId;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return BlocBuilder<ProductDetailCubit, ProductDetailState>(
      builder: (context, state) {
        return Container(
          decoration: BoxDecoration(
            color: p.surface,
            border: Border(top: BorderSide(color: p.border, width: 0.6)),
            boxShadow: [
              BoxShadow(
                color: p.ink.withValues(alpha: 0.06),
                blurRadius: 16,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          padding: EdgeInsets.fromLTRB(
              16, 12, 16, MediaQuery.paddingOf(context).bottom + 12),
          child: Row(
            children: [
              BlocBuilder<WishlistCubit, Set<String>>(
                builder: (context, ids) {
                  final saved = ids.contains(productId);
                  return Squircle(
                    radius: AppDimensions.radiusPill,
                    color: p.surfaceAlt,
                    border: Border.all(color: p.border),
                    child: IconButton(
                      icon: Icon(
                        saved
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: saved ? p.clay : p.ink,
                      ),
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        context.read<WishlistCubit>().toggle(productId);
                        showVerdoreToast(
                          context,
                          emoji: saved ? '💔' : '💚',
                          message: saved
                              ? 'Removed from wishlist'
                              : 'Saved to wishlist',
                        );
                      },
                    ),
                  );
                },
              ),
              const SizedBox(width: 12),
              Expanded(
                child: EmberButton(
                  label:
                      'Add ${state.quantity > 1 ? "${state.quantity} " : ""}to Cart',
                  icon: Icons.add_shopping_cart_rounded,
                  onPressed: onAdd,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
