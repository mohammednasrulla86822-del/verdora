import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/badge_pill.dart';
import '../../../../core/widgets/ember_button.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/glass_header.dart';
import '../../../../core/widgets/product_image.dart';
import '../../../../core/widgets/squircle.dart';
import '../cubit/cart_cubit.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Scaffold(
      backgroundColor: p.bg,
      body: BlocBuilder<CartCubit, CartState>(
        builder: (context, state) {
          if (state.items.isEmpty) {
            return Column(
              children: [
                _Header(),
                Expanded(
                  child: EmptyState(
                    title: 'Your cart is empty',
                    subtitle:
                        'Tap a product to add it. Fresh produce from Sulur to your door.',
                    emoji: '🧺',
                    onRetry: () => context.go('/shop'),
                    retryLabel: 'Browse shop',
                  ),
                ),
              ],
            );
          }
          return Stack(
            children: [
              CustomScrollView(
                slivers: [
                  GlassSliverAppBar(
                    title: Text('Your basket',
                        style: Theme.of(context).textTheme.titleMedium),
                    subtitle: Text('${state.count} items',
                        style: TextStyle(color: p.inkSoft, fontSize: 11)),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 280),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, i) {
                          final item = state.items[i];
                          return AnimationConfiguration.staggeredList(
                            position: i,
                            duration: const Duration(milliseconds: 320),
                            child: SlideAnimation(
                              verticalOffset: 20,
                              child: FadeInAnimation(
                                child: Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Dismissible(
                                    key: ValueKey(item.product.id),
                                    direction: DismissDirection.endToStart,
                                    background: Squircle(
                                      radius: AppDimensions.radiusCard,
                                      color: p.clay,
                                      child: const Padding(
                                        padding: EdgeInsets.only(right: 22),
                                        child: Align(
                                          alignment: Alignment.centerRight,
                                          child: Icon(Icons.delete_outline_rounded,
                                              color: Colors.white),
                                        ),
                                      ),
                                    ),
                                    onDismissed: (_) => context
                                        .read<CartCubit>()
                                        .remove(item.product.id),
                                    child: Squircle(
                                      radius: AppDimensions.radiusCard,
                                      color: p.surface,
                                      border: Border.all(color: p.border),
                                      child: Padding(
                                        padding: const EdgeInsets.all(12),
                                        child: Row(
                                          children: [
                                            Squircle(
                                              radius: AppDimensions.radiusInput,
                                              color: p.surfaceAlt,
                                              child: SizedBox(
                                                width: 64,
                                                height: 64,
                                                child: ProductImage(
                                                  imageUrl: item.product.imageUrl,
                                                  emoji: item.product.emoji,
                                                  emojiSize: 30,
                                                  cacheWidth: 200,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(item.product.name,
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .titleSmall),
                                                  const SizedBox(height: 2),
                                                  Text(item.product.detail,
                                                      style: TextStyle(
                                                          color: p.inkSoft, fontSize: 12)),
                                                  const SizedBox(height: 6),
                                                  if (item.product.badge != null)
                                                    BadgePill(badge: item.product.badge!),
                                                ],
                                              ),
                                            ),
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.end,
                                              children: [
                                                Text(inr(item.lineTotal),
                                                    style: AppTypography.price(p.terracotta,
                                                        size: 15)),
                                                const SizedBox(height: 8),
                                                _Stepper(
                                                  quantity: item.quantity,
                                                  onMinus: () => context
                                                      .read<CartCubit>()
                                                      .decrement(item.product.id),
                                                  onPlus: () => context
                                                      .read<CartCubit>()
                                                      .increment(item.product.id),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                        childCount: state.items.length,
                      ),
                    ),
                  ),
                ],
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: _SummaryBar(state: state),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context).top + 12;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, padding, 20, 8),
      child: Text('Your basket',
          style: Theme.of(context).textTheme.titleLarge),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.quantity,
    required this.onMinus,
    required this.onPlus,
  });

  final int quantity;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Squircle(
      radius: AppDimensions.radiusPill,
      color: p.surfaceAlt,
      border: Border.all(color: p.border),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: onMinus,
            child: const Padding(
              padding: EdgeInsets.all(6),
              child: Icon(Icons.remove_rounded, size: 16),
            ),
          ),
          SizedBox(
            width: 22,
            child: Text('$quantity',
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.w700, color: p.ink)),
          ),
          InkWell(
            onTap: onPlus,
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Icon(Icons.add_rounded, size: 16, color: p.evergreen),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryBar extends StatelessWidget {
  const _SummaryBar({required this.state});
  final CartState state;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    // With MainShell.extendBody disabled, the Stack ends at the top of the
    // floating nav region, so the summary sits cleanly above it with normal
    // padding — no safe-area math needed.
    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        border: Border(top: BorderSide(color: p.border, width: 0.6)),
        boxShadow: [
          BoxShadow(
            color: p.ink.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _SummaryLine(label: 'Subtotal', value: inr(state.subtotal)),
          const SizedBox(height: 6),
          _SummaryLine(
            label: 'Delivery',
            value: state.delivery == 0 ? 'FREE' : inr(state.delivery),
            highlight: state.delivery == 0,
          ),
          const SizedBox(height: 10),
          Divider(color: p.border, height: 1),
          const SizedBox(height: 10),
          Row(
            children: [
              Text('Total',
                  style: TextStyle(
                      color: p.ink, fontWeight: FontWeight.w700, fontSize: 17)),
              const Spacer(),
              Text(inr(state.total),
                  style: AppTypography.price(p.terracotta, size: 22)),
            ],
          ),
          const SizedBox(height: 14),
          EmberButton(
            label: 'Checkout',
            icon: Icons.lock_outline_rounded,
            onPressed: () => context.push('/checkout'),
          ),
        ],
      ),
    );
  }
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine({
    required this.label,
    required this.value,
    this.highlight = false,
  });
  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        Text(label, style: TextStyle(color: p.inkSoft, fontSize: 14)),
        const Spacer(),
        Text(value,
            style: TextStyle(
              color: highlight ? p.freshGreen : p.ink,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            )),
      ],
    );
  }
}
