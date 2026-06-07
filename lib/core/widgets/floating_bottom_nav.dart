import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/cart/presentation/cubit/cart_cubit.dart';
import '../constants/app_colors.dart';
import '../constants/app_dimensions.dart';
import '../motion/springs.dart';
import 'squircle.dart';

class NavTab {
  const NavTab({required this.label, required this.icon, required this.route});
  final String label;
  final IconData icon;
  final String route;
}

const _tabs = <NavTab>[
  NavTab(label: 'Home', icon: Icons.home_rounded, route: '/'),
  NavTab(label: 'Shop', icon: Icons.eco_rounded, route: '/shop'),
  NavTab(label: 'Cart', icon: Icons.shopping_basket_rounded, route: '/cart'),
  NavTab(label: 'Track', icon: Icons.local_shipping_rounded, route: '/tracking'),
  NavTab(label: 'You', icon: Icons.person_rounded, route: '/profile'),
];

class FloatingBottomNav extends StatelessWidget {
  const FloatingBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Squircle(
        radius: AppDimensions.radiusPill,
        color: p.surface,
        border: Border.all(color: p.border),
        shadows: [
          BoxShadow(
            color: p.ink.withValues(alpha: 0.10),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
        ],
        child: SizedBox(
          height: 64,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final tabWidth = constraints.maxWidth / _tabs.length;
              return Stack(
                alignment: Alignment.centerLeft,
                children: [
                  // Morphing pill indicator.
                  RepaintBoundary(
                    child: AnimatedAlign(
                      duration: Springs.medium,
                      curve: Curves.easeOutCubic,
                      alignment: Alignment(
                        -1 + (currentIndex * 2 / (_tabs.length - 1)),
                        0,
                      ),
                      child: AnimatedContainer(
                        duration: Springs.medium,
                        curve: Curves.easeOutCubic,
                        width: tabWidth - 12,
                        height: 48,
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        decoration: ShapeDecoration(
                          color: p.evergreen,
                          shape: squircle(radius: AppDimensions.radiusPill),
                          shadows: [
                            BoxShadow(
                              color: p.evergreen.withValues(alpha: 0.30),
                              blurRadius: 14,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Row(
                    children: List.generate(_tabs.length, (i) {
                      final tab = _tabs[i];
                      final active = i == currentIndex;
                      return Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            onTap(i);
                          },
                          child: SizedBox(
                            height: 64,
                            child: _TabContent(
                              tab: tab,
                              active: active,
                              showBadge: tab.route == '/cart',
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TabContent extends StatelessWidget {
  const _TabContent({
    required this.tab,
    required this.active,
    required this.showBadge,
  });

  final NavTab tab;
  final bool active;
  final bool showBadge;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final fg = active ? Colors.white : p.inkMuted;
    final label = AnimatedDefaultTextStyle(
      duration: Springs.short,
      style: TextStyle(
        color: fg,
        fontSize: 11,
        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
        letterSpacing: 0.2,
      ),
      child: Text(tab.label),
    );

    final iconWithBadge = Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(tab.icon, color: fg, size: 22),
        if (showBadge)
          Positioned(
            right: -8,
            top: -4,
            child: BlocSelector<CartCubit, CartState, int>(
              selector: (s) => s.count,
              builder: (_, count) => count == 0
                  ? const SizedBox.shrink()
                  : AnimatedScale(
                      duration: Springs.short,
                      curve: Curves.easeOutBack,
                      scale: 1,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(
                          color: p.clay,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: p.surface, width: 2),
                        ),
                        constraints: const BoxConstraints(minWidth: 18, minHeight: 16),
                        child: Text(
                          '$count',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
            ),
          ),
      ],
    );

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        iconWithBadge,
        const SizedBox(height: 3),
        label,
      ],
    );
  }
}
