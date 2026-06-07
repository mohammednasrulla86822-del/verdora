import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/data/mock_data.dart';
import '../../../../core/motion/springs.dart';
import '../../../../core/widgets/squircle.dart';

/// Mixed-size feature grid. Large AI Doctor hero + smaller tiles.
class BentoGrid extends StatelessWidget {
  const BentoGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          _BentoTile(
            title: 'AI Plant Doctor',
            subtitle: 'Scan to diagnose & treat',
            imageUrl: HeroImages.aiDoctor,
            emoji: '🌿',
            badge: 'NEW',
            height: 170,
            onTap: () => context.push('/features/ai-doctor'),
            ambient: true,
            dark: true,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _BentoTile(
                  title: 'Garden\nPlanner',
                  subtitle: 'Plan your patch',
                  imageUrl: HeroImages.gardenPlanner,
                  emoji: '🪴',
                  height: 150,
                  onTap: () => context.push('/features/garden-planner'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _BentoTile(
                  title: 'Adopt\na Tree',
                  subtitle: 'From ₹499/yr',
                  imageUrl: HeroImages.treeAdoption,
                  emoji: '🌳',
                  height: 150,
                  onTap: () => context.push('/features/tree-adoption'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _BentoTile(
            title: 'Smart Boxes',
            subtitle: 'Weekly produce, your way',
            imageUrl: HeroImages.smartBoxes,
            emoji: '🧺',
            height: 110,
            onTap: () => context.push('/features/subscriptions'),
            wide: true,
          ),
        ],
      ),
    );
  }
}

class _BentoTile extends StatelessWidget {
  const _BentoTile({
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.emoji,
    required this.height,
    required this.onTap,
    this.badge,
    this.wide = false,
    this.ambient = false,
    this.dark = false,
  });

  final String title;
  final String subtitle;
  final String imageUrl;
  final String emoji;
  final double height;
  final VoidCallback onTap;
  final String? badge;
  final bool wide;
  final bool ambient;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final fg = dark ? Colors.white : p.ink;
    final subFg = dark ? Colors.white.withValues(alpha: 0.82) : p.inkSoft;

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: SizedBox(
        height: height,
        child: Squircle(
          radius: AppDimensions.radiusTile,
          color: p.surfaceAlt,
          shadows: [
            BoxShadow(
              color: p.ink.withValues(alpha: 0.06),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Background photo.
              CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.cover,
                memCacheWidth: 800,
                errorWidget: (_, __, ___) => Container(color: p.surfaceAlt),
              ),
              // Readability gradient.
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: wide ? Alignment.centerLeft : Alignment.topLeft,
                    end: wide ? Alignment.centerRight : Alignment.bottomRight,
                    colors: dark
                        ? const [
                            Color(0xCC0E1512),
                            Color(0x880E1512),
                            Color(0x33000000),
                          ]
                        : [
                            Colors.white.withValues(alpha: wide ? 0.96 : 0.92),
                            Colors.white.withValues(alpha: wide ? 0.72 : 0.55),
                            Colors.white.withValues(alpha: 0.05),
                          ],
                    stops: const [0.0, 0.55, 1.0],
                  ),
                ),
              ),
              if (ambient) const Positioned(top: -10, right: -10, child: _AmbientGlow()),
              // Text overlay.
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (badge != null)
                      Squircle(
                        radius: AppDimensions.radiusPill,
                        color: p.honey,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 4),
                          child: Text(
                            badge!,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                      )
                    else
                      const SizedBox.shrink(),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: wide ? double.infinity : 140,
                          ),
                          child: Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: fg,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              height: 1.05,
                              letterSpacing: -0.4,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: subFg, fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(duration: 350.ms).slideY(
        begin: 0.06, end: 0, curve: Springs.entry);
  }
}

class _AmbientGlow extends StatefulWidget {
  const _AmbientGlow();

  @override
  State<_AmbientGlow> createState() => _AmbientGlowState();
}

class _AmbientGlowState extends State<_AmbientGlow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(seconds: 4))
      ..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (context.motionReduced) return const SizedBox.shrink();
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) {
          return Transform.rotate(
            angle: _c.value * 6.28,
            child: Container(
              width: 130,
              height: 130,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: SweepGradient(
                  colors: [
                    Color(0x00FFFFFF),
                    Color(0x40D99A2B),
                    Color(0x66C75D3C),
                    Color(0x00FFFFFF),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
