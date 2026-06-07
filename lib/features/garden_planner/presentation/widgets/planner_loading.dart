import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/motion/springs.dart';

/// Animated loading state shown while the AI matches plants to the user's
/// inputs. Same rotating glow ring used elsewhere for AI surfaces.
class PlannerLoading extends StatefulWidget {
  const PlannerLoading({super.key});

  @override
  State<PlannerLoading> createState() => _PlannerLoadingState();
}

class _PlannerLoadingState extends State<PlannerLoading>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(seconds: 3))
      ..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final reduced = context.motionReduced;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 160,
              height: 160,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (!reduced)
                    RepaintBoundary(
                      child: AnimatedBuilder(
                        animation: _c,
                        builder: (_, __) => Transform.rotate(
                          angle: _c.value * 6.28,
                          child: Container(
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: SweepGradient(
                                colors: [
                                  Color(0x00FFFFFF),
                                  Color(0x55D99A2B),
                                  Color(0x77C75D3C),
                                  Color(0x00FFFFFF),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: p.surface,
                      border: Border.all(color: p.border),
                      boxShadow: [
                        BoxShadow(
                          color: p.terracotta.withValues(alpha: 0.18),
                          blurRadius: 20,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Text('🌿', style: TextStyle(fontSize: 56)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            Text(
              'Designing your plan…',
              style: Theme.of(context).textTheme.titleMedium,
            ).animate(onPlay: (c) => c.repeat(reverse: true)).fadeIn(
                duration: 600.ms, curve: Curves.easeOut),
            const SizedBox(height: 8),
            Text(
              'Matching plants to your light, space and goal',
              textAlign: TextAlign.center,
              style: TextStyle(color: p.inkSoft, fontSize: 13, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}
