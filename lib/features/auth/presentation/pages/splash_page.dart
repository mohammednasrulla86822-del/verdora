import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/verdore_logo.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/onboarding_cubit.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _routeAfterIntro();
  }

  Future<void> _routeAfterIntro() async {
    await Future<void>.delayed(const Duration(milliseconds: 1900));
    if (!mounted) return;
    final auth = context.read<AuthCubit>().state;
    final seen = context.read<OnboardingCubit>().state;

    if (!seen) {
      context.go('/onboarding');
    } else if (auth.isAuthenticated) {
      context.go('/');
    } else {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: context.heroWashGradient),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),
                _AnimatedLogo(),
                const SizedBox(height: 28),
                Text(
                  'Verdore',
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        color: p.evergreen,
                        fontSize: 44,
                        height: 1.0,
                        letterSpacing: -1.0,
                      ),
                )
                    .animate()
                    .fadeIn(delay: 480.ms, duration: 520.ms)
                    .slideY(begin: 0.18, end: 0, curve: Curves.easeOutCubic),
                const SizedBox(height: 10),
                Text(
                  'FRESH  ·  FROM  ·  COIMBATORE',
                  style: TextStyle(
                    color: p.terracotta,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 3.2,
                  ),
                ).animate().fadeIn(delay: 760.ms, duration: 500.ms),
                const Spacer(flex: 2),
                _LoadingDot(color: p.evergreen)
                    .animate()
                    .fadeIn(delay: 1000.ms, duration: 400.ms),
                const SizedBox(height: 28),
                Text(
                  'A nature-commerce by Verdore',
                  style: TextStyle(
                    color: p.inkMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.8,
                  ),
                ).animate().fadeIn(delay: 1100.ms, duration: 500.ms),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedLogo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const VerdoreLogoMark(size: 140)
        .animate()
        .scale(
          begin: const Offset(0.6, 0.6),
          end: const Offset(1, 1),
          duration: 700.ms,
          curve: Curves.easeOutBack,
        )
        .fadeIn(duration: 400.ms);
  }
}

class _LoadingDot extends StatelessWidget {
  const _LoadingDot({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 56,
      height: 4,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(3, (i) {
          return Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
            ),
          )
              .animate(
                onPlay: (c) => c.repeat(reverse: true),
                delay: (i * 160).ms,
              )
              .fadeIn(duration: 400.ms, begin: 0.3);
        }),
      ),
    );
  }
}
