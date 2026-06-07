import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/data/mock_data.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/utils/greetings.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/glass_header.dart';
import '../../../../core/widgets/offline_banner.dart';
import '../../../../core/widgets/product_card.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/skeleton_loader.dart';
import '../../../../core/widgets/squircle.dart';
import '../../../../core/widgets/verdore_logo.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../shop/data/product_repository.dart';
import '../bloc/home_bloc.dart';
import '../widgets/ai_search_pill.dart';
import '../widgets/bento_grid.dart';
import '../widgets/category_strip.dart';
import '../widgets/tree_adoption_banner.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HomeBloc(sl<ProductRepository>())..add(const HomeRequested()),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  String _greeting(BuildContext context) {
    final user = context.read<AuthCubit>().state.user;
    final firstName =
        user?.name.trim().split(RegExp(r'\s+')).first;
    return Greetings.forNow(firstName: firstName);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Scaffold(
      backgroundColor: p.bg,
      body: RefreshIndicator(
        color: p.fern,
        backgroundColor: p.surface,
        onRefresh: () async {
          context.read<HomeBloc>().add(const HomeRefreshed());
          await Future<void>.delayed(const Duration(milliseconds: 800));
        },
        child: CustomScrollView(
          slivers: [
            GlassSliverAppBar(
              expandedHeight: 64,
              leading: const Padding(
                padding: EdgeInsets.fromLTRB(14, 10, 0, 10),
                child: VerdoreLogoMark(size: 32, withBadge: false),
              ),
              title: Text('Verdore',
                  style: TextStyle(
                    color: p.evergreen,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                  )),
              subtitle: Text(AppStrings.city,
                  style: TextStyle(color: p.inkSoft, fontSize: 11)),
              actions: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: GestureDetector(
                    onTap: () => context.push('/notifications'),
                    behavior: HitTestBehavior.opaque,
                    child: Stack(
                      children: [
                        Squircle(
                          radius: AppDimensions.radiusPill,
                          color: p.surfaceAlt,
                          child: SizedBox(
                            width: 40,
                            height: 40,
                            child: Icon(Icons.notifications_rounded,
                                color: p.ink, size: 20),
                          ),
                        ),
                        Positioned(
                          right: 4,
                          top: 4,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: p.clay,
                              border: Border.all(color: p.surface, width: 1.5),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(0, 12, 16, 12),
                  child: Squircle(
                    radius: AppDimensions.radiusPill,
                    color: p.evergreen,
                    child: const SizedBox(
                      width: 40,
                      height: 40,
                      child: Center(
                        child: Text('A',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SliverToBoxAdapter(child: OfflineBanner()),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _greeting(context),
                      style: Theme.of(context).textTheme.displayMedium,
                    ).animate().fadeIn(duration: 400.ms),
                    const SizedBox(height: 4),
                    Text(
                      'Fresh from local farms today',
                      style: TextStyle(color: p.inkSoft, fontSize: 14),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: const AISearchPill().animate().fadeIn(delay: 100.ms, duration: 320.ms),
            ),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 14, 20, 6),
                child: _DeliveryPill(),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
                child: Text('Discover',
                    style: TextStyle(
                        color: p.inkMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.4,
                    )),
              ),
            ),
            const SliverToBoxAdapter(child: BentoGrid()),
            const SliverToBoxAdapter(child: SizedBox(height: 20)),
            const SliverToBoxAdapter(child: CategoryStrip()),
            const SliverToBoxAdapter(child: TreeAdoptionBanner()),
            const SliverToBoxAdapter(
              child: SectionHeader(
                title: 'Today\'s Picks',
                subtitle: 'Harvested in the last 24 hours',
              ),
            ),
            BlocBuilder<HomeBloc, HomeState>(
              builder: (context, state) {
                return switch (state) {
                  HomeLoading() => SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      sliver: SliverGrid.builder(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.66,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                        ),
                        itemCount: 4,
                        itemBuilder: (_, __) => const ProductCardSkeleton(),
                      ),
                    ),
                  HomeLoaded(:final todaysPicks) => SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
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
                                child: ProductCard(product: todaysPicks[i]),
                              ),
                            ),
                          ),
                          childCount: todaysPicks.length,
                        ),
                      ),
                    ),
                  HomeError(:final message) => SliverFillRemaining(
                      hasScrollBody: false,
                      child: EmptyState(
                        title: 'Couldn\'t reach our farms',
                        subtitle: message,
                        onRetry: () =>
                            context.read<HomeBloc>().add(const HomeRequested()),
                      ),
                    ),
                };
              },
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 4)),
            const SliverToBoxAdapter(child: _FarmerBanner()),
            const SliverToBoxAdapter(child: SizedBox(height: 120)),
          ],
        ),
      ),
    );
  }
}

class _DeliveryPill extends StatelessWidget {
  const _DeliveryPill();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Squircle(
      radius: AppDimensions.radiusPill,
      color: p.fern.withValues(alpha: 0.10),
      border: Border.all(color: p.fern.withValues(alpha: 0.4)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: p.freshGreen,
              ),
            ).animate(onPlay: (c) => c.repeat(reverse: true))
                .scale(duration: 1000.ms, begin: const Offset(1, 1), end: const Offset(1.4, 1.4)),
            const SizedBox(width: 10),
            Text(
              AppStrings.deliveryPromise,
              style: TextStyle(
                color: p.evergreen,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
            const SizedBox(width: 8),
            Text('·', style: TextStyle(color: p.inkMuted)),
            const SizedBox(width: 8),
            Text(
              'Free over ₹299',
              style: TextStyle(color: p.inkSoft, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

class _FarmerBanner extends StatelessWidget {
  const _FarmerBanner();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GestureDetector(
        onTap: () => context.push('/farmer-marketplace'),
        child: Squircle(
        radius: AppDimensions.radiusTile,
        color: p.surfaceAlt,
        border: Border.all(color: p.border),
        child: SizedBox(
          height: 100,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CachedNetworkImage(
                imageUrl: HeroImages.farmerHero,
                fit: BoxFit.cover,
                memCacheWidth: 800,
                errorWidget: (_, __, ___) => Container(color: p.surfaceAlt),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      p.surfaceAlt.withValues(alpha: 0.97),
                      p.surfaceAlt.withValues(alpha: 0.72),
                      p.surfaceAlt.withValues(alpha: 0.0),
                    ],
                    stops: const [0.0, 0.55, 1.0],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('Farmer Direct',
                              style: TextStyle(
                                  color: p.evergreen,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800)),
                          const SizedBox(height: 4),
                          Text(
                            '240+ farmers · Sulur, Pollachi, Mettupalayam',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: p.inkSoft, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.arrow_forward_rounded, color: p.evergreen),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}
