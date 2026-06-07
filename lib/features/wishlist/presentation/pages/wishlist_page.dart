import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/data/mock_data.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/product_card.dart';
import '../../../../core/widgets/squircle.dart';
import '../../../../core/widgets/toast.dart';
import '../../../cart/presentation/cubit/cart_cubit.dart';
import '../cubit/wishlist_cubit.dart';

class WishlistPage extends StatelessWidget {
  const WishlistPage({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Scaffold(
      backgroundColor: p.bg,
      appBar: AppBar(
        backgroundColor: p.bg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: const Text('Your wishlist'),
        actions: [
          BlocBuilder<WishlistCubit, Set<String>>(
            builder: (context, ids) => ids.isEmpty
                ? const SizedBox.shrink()
                : TextButton(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      context.read<WishlistCubit>().clearAll();
                      showVerdoreToast(context,
                          emoji: '🧺', message: 'Wishlist cleared');
                    },
                    child: Text(
                      'Clear',
                      style: TextStyle(
                        color: p.clay,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
          ),
        ],
      ),
      body: BlocBuilder<WishlistCubit, Set<String>>(
        builder: (context, ids) {
          final items = MockData.products
              .where((prod) => ids.contains(prod.id))
              .toList();

          if (items.isEmpty) {
            return EmptyState(
              title: 'No wishlisted items yet',
              subtitle:
                  'Tap the heart on any product to save it for later — the list lives across devices.',
              emoji: '💚',
              onRetry: () => context.go('/shop'),
              retryLabel: 'Browse shop',
            );
          }

          final total =
              items.fold<double>(0, (s, p) => s + p.price).round();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Squircle(
                  radius: AppDimensions.radiusCard,
                  color: p.surfaceAlt,
                  border: Border.all(color: p.border),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Icon(Icons.favorite_rounded, color: p.clay, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '${items.length} saved · ${inr(total)} total',
                            style: TextStyle(
                              color: p.ink,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () {
                            final cart = context.read<CartCubit>();
                            for (final prod in items) {
                              cart.add(prod);
                            }
                            HapticFeedback.mediumImpact();
                            showVerdoreToast(context,
                                emoji: '🛒',
                                message:
                                    '${items.length} items added to cart');
                          },
                          icon: Icon(Icons.add_shopping_cart_rounded,
                              size: 16, color: p.evergreen),
                          label: Text(
                            'Add all',
                            style: TextStyle(
                                color: p.evergreen,
                                fontWeight: FontWeight.w700,
                                fontSize: 12.5),
                          ),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 0),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.62,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, i) {
                    return AnimationConfiguration.staggeredGrid(
                      position: i,
                      duration: const Duration(milliseconds: 320),
                      columnCount: 2,
                      child: ScaleAnimation(
                        scale: 0.96,
                        child: FadeInAnimation(
                          child: Stack(
                            children: [
                              ProductCard(product: items[i]),
                              Positioned(
                                top: 14,
                                right: 14,
                                child: GestureDetector(
                                  onTap: () {
                                    HapticFeedback.lightImpact();
                                    context
                                        .read<WishlistCubit>()
                                        .remove(items[i].id);
                                  },
                                  child: Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: p.surface,
                                      border: Border.all(color: p.border),
                                      boxShadow: [
                                        BoxShadow(
                                          color: p.ink.withValues(alpha: 0.06),
                                          blurRadius: 6,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Icon(
                                      Icons.close_rounded,
                                      size: 16,
                                      color: p.clay,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
