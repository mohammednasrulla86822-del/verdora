import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/ember_button.dart';
import '../cubit/onboarding_cubit.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _controller = PageController();
  int _index = 0;

  static const _pages = <_Slide>[
    _Slide(
      imageUrl:
          'https://images.unsplash.com/photo-1542838132-92c53300491e?w=1200&h=1800&fit=crop&auto=format&q=70',
      eyebrow: 'Farm Direct',
      title: 'Fresh in 30 minutes,\nfrom local farms.',
      body:
          'Skip the cold chain. Verdore brings vegetables, herbs and plants from Sulur, Pollachi and Mettupalayam straight to your door.',
    ),
    _Slide(
      imageUrl:
          'https://images.unsplash.com/photo-1530836369250-ef72a3f5cda8?w=1200&h=1800&fit=crop&auto=format&q=70',
      eyebrow: 'Powered by AI',
      title: 'Plant doctor & garden\nplanner in your pocket.',
      body:
          'Scan a sick leaf, design a balcony garden, get plant care suggestions matched to your space, sunlight and goals.',
    ),
    _Slide(
      imageUrl:
          'https://images.unsplash.com/photo-1542601906990-b4d3fb778b09?w=1200&h=1800&fit=crop&auto=format&q=70',
      eyebrow: 'Give back',
      title: 'Adopt a tree.\nCool the city.',
      body:
          'Plant a neem or banyan in Coimbatore for ₹499/year. Watch monthly growth photos. Earn Green Points on every order.',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_index < _pages.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finish();
    }
  }

  void _finish() {
    context.read<OnboardingCubit>().markComplete();
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Scaffold(
      backgroundColor: p.bg,
      body: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: _pages.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (_, i) => _OnboardingSlide(slide: _pages[i]),
          ),

          // Skip button (top-right).
          Positioned(
            top: MediaQuery.paddingOf(context).top + 8,
            right: 12,
            child: TextButton(
              onPressed: _finish,
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.white.withValues(alpha: 0.18),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                shape: const StadiumBorder(),
              ),
              child: const Text('Skip',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
            ),
          ),

          // Bottom indicator + CTA.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(
                  24, 18, 24, MediaQuery.paddingOf(context).bottom + 16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0),
                    Colors.black.withValues(alpha: 0.5),
                  ],
                ),
              ),
              child: Column(
                children: [
                  SmoothPageIndicator(
                    controller: _controller,
                    count: _pages.length,
                    effect: ExpandingDotsEffect(
                      activeDotColor: p.honey,
                      dotColor: Colors.white.withValues(alpha: 0.5),
                      dotHeight: 8,
                      dotWidth: 8,
                      expansionFactor: 3.4,
                      spacing: 6,
                    ),
                  ),
                  const SizedBox(height: 18),
                  EmberButton(
                    label: _index == _pages.length - 1 ? 'Get started' : 'Next',
                    icon: _index == _pages.length - 1
                        ? Icons.eco_rounded
                        : Icons.arrow_forward_rounded,
                    onPressed: _next,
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

class _Slide {
  const _Slide({
    required this.imageUrl,
    required this.eyebrow,
    required this.title,
    required this.body,
  });
  final String imageUrl;
  final String eyebrow;
  final String title;
  final String body;
}

class _OnboardingSlide extends StatelessWidget {
  const _OnboardingSlide({required this.slide});
  final _Slide slide;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Stack(
      fit: StackFit.expand,
      children: [
        CachedNetworkImage(
          imageUrl: slide.imageUrl,
          fit: BoxFit.cover,
          memCacheWidth: 1200,
          errorWidget: (_, __, ___) =>
              const DecoratedBox(decoration: BoxDecoration(gradient: AppColors.forestDeep)),
        ),
        // Editorial dark wash for text legibility.
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.05),
                Colors.black.withValues(alpha: 0.55),
                Colors.black.withValues(alpha: 0.82),
              ],
              stops: const [0.0, 0.45, 1.0],
            ),
          ),
        ),
        // Copy block (lower 45%).
        Padding(
          padding: EdgeInsets.fromLTRB(
              24, 0, 24, MediaQuery.paddingOf(context).bottom + 170),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Eyebrow.
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: p.honey.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(40),
                ),
                child: Text(
                  slide.eyebrow.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                slide.title,
                style: GoogleFonts.fraunces(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  height: 1.12,
                  letterSpacing: -0.6,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                slide.body,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.88),
                  fontSize: 14.5,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
