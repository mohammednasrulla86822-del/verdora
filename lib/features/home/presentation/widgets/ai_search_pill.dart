import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/motion/springs.dart';
import '../../../../core/widgets/squircle.dart';

class AISearchPill extends StatefulWidget {
  const AISearchPill({super.key});

  @override
  State<AISearchPill> createState() => _AISearchPillState();
}

class _AISearchPillState extends State<AISearchPill> with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(seconds: 5))..repeat();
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (!reduced)
            RepaintBoundary(
              child: AnimatedBuilder(
                animation: _c,
                builder: (_, __) {
                  return Container(
                    height: 64,
                    decoration: ShapeDecoration(
                      shape: squircle(radius: AppDimensions.radiusPill),
                      shadows: [
                        BoxShadow(
                          color: p.terracotta.withValues(alpha: 0.25 + 0.15 * (_c.value)),
                          blurRadius: 24,
                          spreadRadius: -2,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          Squircle(
            radius: AppDimensions.radiusPill,
            color: p.surface,
            border: Border.all(color: p.border),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  ShaderMask(
                    shaderCallback: (rect) => AppColors.emberCta.createShader(rect),
                    child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      AppStrings.searchHint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: p.inkSoft, fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: p.surfaceAlt,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.mic_rounded, size: 14, color: p.inkSoft),
                        const SizedBox(width: 4),
                        Text('Ask',
                            style: TextStyle(
                                color: p.inkSoft, fontSize: 12, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
