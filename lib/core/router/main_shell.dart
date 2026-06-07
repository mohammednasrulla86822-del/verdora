import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../constants/app_colors.dart';
import '../widgets/floating_bottom_nav.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.child, required this.location});

  final Widget child;
  final String location;

  int _indexFor(String location) {
    if (location.startsWith('/shop')) return 1;
    if (location.startsWith('/cart')) return 2;
    if (location.startsWith('/tracking')) return 3;
    if (location.startsWith('/profile')) return 4;
    return 0;
  }

  static const _routes = ['/', '/shop', '/cart', '/tracking', '/profile'];

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final index = _indexFor(location);
    // extendBody is intentionally OFF so children can use simple
    // Positioned(bottom: N) math against the nav top edge without
    // double-counting safe-area insets.
    return Scaffold(
      backgroundColor: p.bg,
      body: child,
      bottomNavigationBar: SafeArea(
        top: false,
        child: FloatingBottomNav(
          currentIndex: index,
          onTap: (i) {
            if (i == index) return;
            context.go(_routes[i]);
          },
        ),
      ),
    );
  }
}
