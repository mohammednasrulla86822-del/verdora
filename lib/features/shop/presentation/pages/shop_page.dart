import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/filter_chip.dart';
import '../../../../core/widgets/glass_header.dart';
import '../../../../core/widgets/offline_banner.dart';
import '../../../../core/widgets/product_card.dart';
import '../../../../core/widgets/skeleton_loader.dart';
import '../../../../core/widgets/squircle.dart';
import '../../../cart/presentation/cubit/cart_cubit.dart';
import '../../data/product_repository.dart';
import '../../domain/product.dart';
import '../bloc/product_bloc.dart';

class ShopPage extends StatelessWidget {
  const ShopPage({super.key, this.category});
  final ProductCategory? category;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProductBloc(sl<ProductRepository>())
        ..add(ProductsRequested(category: category)),
      child: _ShopView(category: category),
    );
  }
}

class _ShopView extends StatelessWidget {
  const _ShopView({this.category});
  final ProductCategory? category;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Scaffold(
      backgroundColor: p.bg,
      body: Stack(
        children: [
          RefreshIndicator(
            color: p.fern,
            onRefresh: () async {
              context.read<ProductBloc>().add(ProductsRequested(category: category));
              await Future<void>.delayed(const Duration(milliseconds: 600));
            },
            child: CustomScrollView(
              slivers: [
                GlassSliverAppBar(
                  leading: Navigator.canPop(context)
                      ? IconButton(
                          icon: const Icon(Icons.arrow_back_rounded),
                          onPressed: () => Navigator.of(context).maybePop(),
                        )
                      : null,
                  title: BlocBuilder<ProductBloc, ProductState>(
                    builder: (_, state) {
                      final count = state is ProductsLoaded ? state.filtered.length : 0;
                      final emoji = category?.emoji ?? '🌿';
                      final label = category?.label ?? 'Fresh & Local';
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(emoji, style: const TextStyle(fontSize: 20)),
                          const SizedBox(width: 8),
                          Text(label,
                              style: Theme.of(context).textTheme.titleMedium),
                          if (count > 0) ...[
                            const SizedBox(width: 8),
                            Text('· $count',
                                style: TextStyle(color: p.inkMuted, fontSize: 13)),
                          ],
                        ],
                      );
                    },
                  ),
                  subtitle: Text('Coimbatore',
                      style: TextStyle(color: p.inkSoft, fontSize: 11)),
                  actions: [
                    IconButton(
                      icon: Icon(Icons.tune_rounded, color: p.ink),
                      onPressed: () {},
                    ),
                  ],
                ),
                const SliverToBoxAdapter(child: OfflineBanner()),
                SliverToBoxAdapter(child: _FilterRow()),
                BlocBuilder<ProductBloc, ProductState>(
                  builder: (context, state) {
                    return switch (state) {
                      ProductsLoading() => SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
                          sliver: SliverGrid.builder(
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 0.66,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                            ),
                            itemCount: 6,
                            itemBuilder: (_, __) => const ProductCardSkeleton(),
                          ),
                        ),
                      ProductsLoaded(:final filtered) when filtered.isEmpty =>
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: EmptyState(
                            title: 'Nothing matches your filter',
                            subtitle:
                                'Try a different filter, or check back when more is in season.',
                            onRetry: () => context
                                .read<ProductBloc>()
                                .add(const FilterChanged(ShopFilter.all)),
                            retryLabel: 'Clear filter',
                          ),
                        ),
                      ProductsLoaded(:final filtered) => SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 140),
                          sliver: SliverGrid(
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 0.66,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                            ),
                            delegate: SliverChildBuilderDelegate(
                              (context, i) => AnimationConfiguration.staggeredGrid(
                                position: i,
                                duration: const Duration(milliseconds: 320),
                                columnCount: 2,
                                child: ScaleAnimation(
                                  scale: 0.96,
                                  child: FadeInAnimation(
                                    child: ProductCard(product: filtered[i]),
                                  ),
                                ),
                              ),
                              childCount: filtered.length,
                            ),
                          ),
                        ),
                      ProductsError(:final message) => SliverFillRemaining(
                          hasScrollBody: false,
                          child: EmptyState(
                            title: 'Couldn\'t load products',
                            subtitle: message,
                            onRetry: () => context
                                .read<ProductBloc>()
                                .add(ProductsRequested(category: category)),
                          ),
                        ),
                    };
                  },
                ),
              ],
            ),
          ),
          // Floating "view cart" pill — docks just above the floating bottom
          // nav. With MainShell.extendBody off, bottom: 0 is already the top
          // of the nav region, so we only need a small visual gap.
          Positioned(
            left: 0,
            right: 0,
            bottom: 12,
            child: BlocSelector<CartCubit, CartState, ({int count, double total})>(
              selector: (s) => (count: s.count, total: s.total),
              builder: (context, cart) {
                if (cart.count == 0) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Squircle(
                    radius: AppDimensions.radiusPill,
                    color: p.evergreen,
                    shadows: [
                      BoxShadow(
                        color: p.evergreen.withValues(alpha: 0.30),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                    child: InkWell(
                      onTap: () => context.push('/cart'),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                        child: Row(
                          children: [
                            const Icon(Icons.shopping_basket_rounded,
                                color: Colors.white),
                            const SizedBox(width: 10),
                            Text('${cart.count} items · ${inr(cart.total)}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                )),
                            const Spacer(),
                            const Text('View cart',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700)),
                            const SizedBox(width: 6),
                            const Icon(Icons.arrow_forward_rounded,
                                color: Colors.white, size: 16),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductBloc, ProductState>(
      buildWhen: (a, b) =>
          (a is ProductsLoaded ? a.filter : null) !=
          (b is ProductsLoaded ? b.filter : null),
      builder: (context, state) {
        final selected = state is ProductsLoaded ? state.filter : ShopFilter.all;
        const filters = [
          (ShopFilter.all, 'All', null),
          (ShopFilter.fresh, 'Fresh', '🌿'),
          (ShopFilter.organic, 'Organic', '🌱'),
          (ShopFilter.premium, 'Premium', '✨'),
          (ShopFilter.sale, 'On Sale', '🔥'),
        ];
        return SizedBox(
          height: 56,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            itemCount: filters.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final (filter, label, emoji) = filters[i];
              return VerdoreFilterChip(
                label: label,
                emoji: emoji,
                selected: filter == selected,
                onTap: () =>
                    context.read<ProductBloc>().add(FilterChanged(filter)),
              );
            },
          ),
        );
      },
    );
  }
}
