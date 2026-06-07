import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../../core/data/mock_data.dart';
import '../../../../core/widgets/filter_chip.dart';
import '../../../../core/widgets/glass_header.dart';
import '../../../../core/widgets/squircle.dart';
import '../../domain/farmer.dart';

enum FarmerFilter { all, organic, nearby, topRated }

class _FilterCubit extends Cubit<FarmerFilter> {
  _FilterCubit() : super(FarmerFilter.all);
  void set(FarmerFilter f) => emit(f);
}

class FarmerMarketplacePage extends StatelessWidget {
  const FarmerMarketplacePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => _FilterCubit(),
      child: const _FarmerMarketView(),
    );
  }
}

class _FarmerMarketView extends StatelessWidget {
  const _FarmerMarketView();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Scaffold(
      backgroundColor: p.bg,
      body: CustomScrollView(
        slivers: [
          GlassSliverAppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => Navigator.of(context).maybePop(),
            ),
            title: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Farmer Direct'),
                SizedBox(width: 6),
                Text('👨‍🌾'),
              ],
            ),
            subtitle: Text('240+ verified farmers · Coimbatore',
                style: TextStyle(color: p.inkSoft, fontSize: 11)),
          ),
          SliverToBoxAdapter(child: _FilterRow()),
          SliverToBoxAdapter(child: _ImpactBanner()),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            sliver: BlocBuilder<_FilterCubit, FarmerFilter>(
              builder: (context, filter) {
                final farmers = _applyFilter(MockData.farmers, filter);
                return SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.78,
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
                          child: _FarmerCard(farmer: farmers[i]),
                        ),
                      ),
                    ),
                    childCount: farmers.length,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  static List<Farmer> _applyFilter(List<Farmer> source, FarmerFilter filter) =>
      switch (filter) {
        FarmerFilter.all => source,
        FarmerFilter.organic =>
          source.where((f) => f.specialty.toLowerCase().contains('organic')).toList(),
        FarmerFilter.nearby =>
          source.where((f) => f.village.contains('Coimbatore') || f.village.contains('Sulur')).toList(),
        FarmerFilter.topRated => source.where((f) => f.rating >= 4.9).toList(),
      };
}

class _FilterRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<_FilterCubit, FarmerFilter>(
      builder: (context, filter) {
        const filters = [
          (FarmerFilter.all, 'All', null),
          (FarmerFilter.organic, 'Organic', '🌱'),
          (FarmerFilter.nearby, 'Nearby', '📍'),
          (FarmerFilter.topRated, 'Top Rated', '⭐'),
        ];
        return SizedBox(
          height: 56,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            itemCount: filters.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final f = filters[i];
              return VerdoreFilterChip(
                label: f.$2,
                emoji: f.$3,
                selected: filter == f.$1,
                onTap: () => context.read<_FilterCubit>().set(f.$1),
              );
            },
          ),
        );
      },
    );
  }
}

class _ImpactBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
      child: Squircle(
        radius: AppDimensions.radiusCard,
        color: const Color(0xFF14352A),
        child: DecoratedBox(
          decoration: const BoxDecoration(gradient: AppColors.forestDeep),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('₹2.4Cr',
                    style: TextStyle(
                        color: Color(0xFFE8B44A),
                        fontSize: 28,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                Text('paid directly to farmers · 0 middlemen',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 13)),
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn(duration: 320.ms);
  }
}

class _FarmerCard extends StatelessWidget {
  const _FarmerCard({required this.farmer});
  final Farmer farmer;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final portrait = MockData.farmerPortraits[farmer.id];
    return InkWell(
      onTap: () => context.push('/farmer/${farmer.id}'),
      child: Squircle(
        radius: AppDimensions.radiusCard,
        color: p.surface,
        border: Border.all(color: p.border),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: p.surfaceAlt,
                  border: Border.all(color: p.honey, width: 2),
                ),
                clipBehavior: Clip.antiAlias,
                child: portrait == null
                    ? Center(
                        child: Text(farmer.emoji,
                            style: const TextStyle(fontSize: 30)))
                    : CachedNetworkImage(
                        imageUrl: portrait,
                        fit: BoxFit.cover,
                        memCacheWidth: 240,
                        errorWidget: (_, __, ___) => Center(
                          child: Text(farmer.emoji,
                              style: const TextStyle(fontSize: 30)),
                        ),
                      ),
              ),
              const SizedBox(height: 10),
              Text(farmer.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall),
              Text(farmer.village,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: p.inkSoft, fontSize: 12)),
              const SizedBox(height: 6),
              Text(farmer.specialty,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: p.evergreen, fontSize: 12, fontWeight: FontWeight.w600)),
              const Spacer(),
              Row(
                children: [
                  Icon(Icons.star_rounded, color: p.honey, size: 14),
                  const SizedBox(width: 2),
                  Text('${farmer.rating}',
                      style: TextStyle(
                          color: p.ink, fontWeight: FontWeight.w700, fontSize: 12)),
                  const SizedBox(width: 8),
                  Text('${farmer.years} yrs',
                      style: TextStyle(color: p.inkMuted, fontSize: 11)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
