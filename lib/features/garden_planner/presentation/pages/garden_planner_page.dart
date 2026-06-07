import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/ember_button.dart';
import '../../../../core/widgets/product_image.dart';
import '../../../../core/widgets/squircle.dart';
import '../../../../core/widgets/toast.dart';
import '../../../cart/presentation/cubit/cart_cubit.dart';
import '../../data/plant_match_engine.dart';
import '../../domain/planner_inputs.dart';
import '../cubit/planner_cubit.dart';
import '../widgets/planner_loading.dart';

class GardenPlannerPage extends StatelessWidget {
  const GardenPlannerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PlannerCubit(PlantMatchEngine()),
      child: const _PlannerView(),
    );
  }
}

class _PlannerView extends StatelessWidget {
  const _PlannerView();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return BlocBuilder<PlannerCubit, PlannerState>(
      builder: (context, state) {
        final showFooter = state.step != PlannerStep.generating &&
            state.step != PlannerStep.result;
        return Scaffold(
          backgroundColor: p.bg,
          appBar: AppBar(
            backgroundColor: p.bg,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () {
                if (state.step == PlannerStep.place ||
                    state.step == PlannerStep.result) {
                  Navigator.of(context).maybePop();
                } else {
                  context.read<PlannerCubit>().back();
                }
              },
            ),
            title: const Text('Garden Planner'),
            actions: [
              if (state.step == PlannerStep.result)
                IconButton(
                  icon: const Icon(Icons.refresh_rounded),
                  tooltip: 'Start over',
                  onPressed: () => context.read<PlannerCubit>().reset(),
                ),
            ],
          ),
          body: Column(
            children: [
              if (state.step != PlannerStep.generating &&
                  state.step != PlannerStep.result)
                _ProgressBar(currentIndex: state.progressIndex),
              Expanded(
                child: PageTransitionSwitcher(
                  transitionBuilder: (child, anim, secondary) =>
                      SharedAxisTransition(
                    animation: anim,
                    secondaryAnimation: secondary,
                    transitionType: SharedAxisTransitionType.horizontal,
                    fillColor: Colors.transparent,
                    child: child,
                  ),
                  child: KeyedSubtree(
                    key: ValueKey(state.step),
                    child: switch (state.step) {
                      PlannerStep.place => const _PlaceStep(),
                      PlannerStep.size => const _SizeStep(),
                      PlannerStep.sunlight => const _SunlightStep(),
                      PlannerStep.goal => const _GoalStep(),
                      PlannerStep.generating => const PlannerLoading(),
                      PlannerStep.result => _ResultStep(plan: state.plan!),
                    },
                  ),
                ),
              ),
              if (showFooter) _Footer(canProceed: state.canProceed),
            ],
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Shared widgets
// ─────────────────────────────────────────────────────────────────────────

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.currentIndex});
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    const labels = ['Place', 'Size', 'Light', 'Goal'];
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
      child: Row(
        children: List.generate(labels.length, (i) {
          final active = i <= currentIndex;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Column(
                children: [
                  Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: active ? p.evergreen : p.surfaceAlt,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(labels[i],
                      style: TextStyle(
                        color: active ? p.evergreen : p.inkMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      )),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _StepIntro extends StatelessWidget {
  const _StepIntro({required this.eyebrow, required this.title, required this.subtitle});
  final String eyebrow;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🌿', style: TextStyle(fontSize: 18)),
              const SizedBox(width: 8),
              Text(eyebrow.toUpperCase(),
                  style: TextStyle(
                      color: p.evergreen,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                      fontSize: 11)),
            ],
          ),
          const SizedBox(height: 8),
          Text(title, style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 26)),
          const SizedBox(height: 6),
          Text(subtitle, style: TextStyle(color: p.inkSoft, fontSize: 14, height: 1.4)),
        ],
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.emoji,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData? icon;
  final String? emoji;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        decoration: ShapeDecoration(
          color: selected ? p.evergreen.withValues(alpha: 0.08) : p.surface,
          shape: squircle(
            radius: AppDimensions.radiusCard,
            borderColor: selected ? p.evergreen : p.border,
            borderWidth: selected ? 1.8 : 1,
          ),
          shadows: selected
              ? [
                  BoxShadow(
                    color: p.evergreen.withValues(alpha: 0.18),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? p.evergreen : p.surfaceAlt,
              ),
              child: Center(
                child: emoji != null
                    ? Text(emoji!, style: const TextStyle(fontSize: 24))
                    : Icon(icon,
                        color: selected ? Colors.white : p.evergreen, size: 24),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          color: p.ink,
                          fontWeight: FontWeight.w700,
                          fontSize: 15)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: TextStyle(color: p.inkSoft, fontSize: 12)),
                ],
              ),
            ),
            AnimatedScale(
              scale: selected ? 1 : 0,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutBack,
              child: Icon(Icons.check_circle_rounded, color: p.evergreen),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Steps
// ─────────────────────────────────────────────────────────────────────────

class _PlaceStep extends StatelessWidget {
  const _PlaceStep();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlannerCubit, PlannerState>(
      builder: (context, state) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(0, 0, 0, 20),
          children: [
            const _StepIntro(
              eyebrow: 'Step 1 of 4',
              title: 'Where will it live?',
              subtitle: 'Pick the space you want to fill with green.',
            ),
            ...List.generate(PlaceType.values.length, (i) {
              final place = PlaceType.values[i];
              return AnimationConfiguration.staggeredList(
                position: i,
                duration: const Duration(milliseconds: 320),
                child: SlideAnimation(
                  verticalOffset: 16,
                  child: FadeInAnimation(
                    child: Padding(
                      padding:
                          const EdgeInsets.fromLTRB(20, 0, 20, 10),
                      child: _OptionCard(
                        title: place.label,
                        subtitle: place.subtitle,
                        icon: place.icon,
                        emoji: place.emoji,
                        selected: state.place == place,
                        onTap: () =>
                            context.read<PlannerCubit>().selectPlace(place),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }
}

class _SizeStep extends StatelessWidget {
  const _SizeStep();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlannerCubit, PlannerState>(
      builder: (context, state) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(0, 0, 0, 20),
          children: [
            const _StepIntro(
              eyebrow: 'Step 2 of 4',
              title: 'How much space?',
              subtitle: 'A rough idea is enough — we\'ll size plants to fit.',
            ),
            ...List.generate(SpaceSize.values.length, (i) {
              final size = SpaceSize.values[i];
              return AnimationConfiguration.staggeredList(
                position: i,
                duration: const Duration(milliseconds: 320),
                child: SlideAnimation(
                  verticalOffset: 16,
                  child: FadeInAnimation(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                      child: _OptionCard(
                        title: size.label,
                        subtitle: size.subtitle,
                        icon: Icons.crop_square_rounded,
                        emoji: null,
                        selected: state.size == size,
                        onTap: () =>
                            context.read<PlannerCubit>().selectSize(size),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }
}

class _SunlightStep extends StatelessWidget {
  const _SunlightStep();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlannerCubit, PlannerState>(
      builder: (context, state) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(0, 0, 0, 20),
          children: [
            const _StepIntro(
              eyebrow: 'Step 3 of 4',
              title: 'How much sun does it get?',
              subtitle:
                  'Stand in the space at noon — about how many hours of direct light?',
            ),
            ...List.generate(SunlightLevel.values.length, (i) {
              final light = SunlightLevel.values[i];
              return AnimationConfiguration.staggeredList(
                position: i,
                duration: const Duration(milliseconds: 320),
                child: SlideAnimation(
                  verticalOffset: 16,
                  child: FadeInAnimation(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                      child: _OptionCard(
                        title: light.label,
                        subtitle: light.subtitle,
                        emoji: light.emoji,
                        icon: null,
                        selected: state.sunlight == light,
                        onTap: () =>
                            context.read<PlannerCubit>().selectSunlight(light),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }
}

class _GoalStep extends StatelessWidget {
  const _GoalStep();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlannerCubit, PlannerState>(
      builder: (context, state) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(0, 0, 0, 20),
          children: [
            const _StepIntro(
              eyebrow: 'Step 4 of 4',
              title: 'What\'s the goal?',
              subtitle:
                  'We weight plants differently for clean air vs. kitchen herbs vs. decor.',
            ),
            ...List.generate(GardenGoal.values.length, (i) {
              final goal = GardenGoal.values[i];
              return AnimationConfiguration.staggeredList(
                position: i,
                duration: const Duration(milliseconds: 320),
                child: SlideAnimation(
                  verticalOffset: 16,
                  child: FadeInAnimation(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                      child: _OptionCard(
                        title: goal.label,
                        subtitle: goal.subtitle,
                        emoji: goal.emoji,
                        icon: null,
                        selected: state.goal == goal,
                        onTap: () =>
                            context.read<PlannerCubit>().selectGoal(goal),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.canProceed});
  final bool canProceed;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        border: Border(top: BorderSide(color: p.border, width: 0.6)),
      ),
      padding: EdgeInsets.fromLTRB(
          20, 12, 20, MediaQuery.paddingOf(context).bottom + 12),
      child: EmberButton(
        label: 'Continue',
        icon: Icons.arrow_forward_rounded,
        onPressed:
            canProceed ? () => context.read<PlannerCubit>().next() : null,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Result screen
// ─────────────────────────────────────────────────────────────────────────

class _ResultStep extends StatelessWidget {
  const _ResultStep({required this.plan});
  final GardenPlan plan;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final total = plan.recommendations.fold<double>(
        0, (s, r) => s + r.product.price);
    return ListView(
      padding:
          EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.paddingOf(context).bottom + 32),
      children: [
        // Header
        Squircle(
          radius: AppDimensions.radiusTile,
          color: const Color(0xFF14352A),
          child: DecoratedBox(
            decoration: const BoxDecoration(gradient: AppColors.forestDeep),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.auto_awesome_rounded,
                          color: Colors.white, size: 18),
                      const SizedBox(width: 6),
                      Text('YOUR AI PLAN',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.4,
                          )),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(plan.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                        letterSpacing: -0.3,
                      )),
                  const SizedBox(height: 10),
                  Text(plan.summary,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 13,
                        height: 1.5,
                      )),
                ],
              ),
            ),
          ),
        ).animate().fadeIn(duration: 320.ms).slideY(begin: 0.06, end: 0),
        const SizedBox(height: 16),
        // Tip card
        Squircle(
          radius: AppDimensions.radiusCard,
          color: p.honey.withValues(alpha: 0.10),
          border: Border.all(color: p.honey.withValues(alpha: 0.45)),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('💡', style: TextStyle(fontSize: 20, color: p.honey)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(plan.tip,
                      style: TextStyle(
                          color: p.ink,
                          fontSize: 13,
                          height: 1.4,
                          fontWeight: FontWeight.w500)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text('Recommended plants · ${plan.recommendations.length}',
            style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 10),
        ...List.generate(plan.recommendations.length, (i) {
          return AnimationConfiguration.staggeredList(
            position: i,
            duration: const Duration(milliseconds: 320),
            child: SlideAnimation(
              verticalOffset: 16,
              child: FadeInAnimation(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _RecommendationCard(rec: plan.recommendations[i]),
                ),
              ),
            ),
          );
        }),
        const SizedBox(height: 20),
        Squircle(
          radius: AppDimensions.radiusCard,
          color: p.surface,
          border: Border.all(color: p.border),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Text('Plan total',
                        style: TextStyle(
                            color: p.inkSoft, fontWeight: FontWeight.w600)),
                    const Spacer(),
                    Text(inr(total),
                        style: TextStyle(
                          color: p.terracotta,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        )),
                  ],
                ),
                const SizedBox(height: 12),
                EmberButton(
                  label: 'Add everything to cart',
                  icon: Icons.add_shopping_cart_rounded,
                  onPressed: () {
                    final cart = context.read<CartCubit>();
                    for (final r in plan.recommendations) {
                      cart.add(r.product);
                    }
                    HapticFeedback.mediumImpact();
                    showVerdoreToast(context,
                        emoji: '🌿',
                        message:
                            '${plan.recommendations.length} plants added to cart');
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _RecommendationCard extends StatelessWidget {
  const _RecommendationCard({required this.rec});
  final PlantRecommendation rec;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Squircle(
      radius: AppDimensions.radiusCard,
      color: p.surface,
      border: Border.all(color: p.border),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Squircle(
              radius: AppDimensions.radiusInput,
              color: p.surfaceAlt,
              child: SizedBox(
                width: 84,
                height: 84,
                child: ProductImage(
                  imageUrl: rec.product.imageUrl,
                  emoji: rec.product.emoji,
                  emojiSize: 36,
                  cacheWidth: 260,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(rec.product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 2),
                  Text(rec.reason,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          color: p.inkSoft, fontSize: 12, height: 1.35)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(inr(rec.product.price),
                          style: TextStyle(
                              color: p.terracotta,
                              fontWeight: FontWeight.w700,
                              fontSize: 15)),
                      const Spacer(),
                      _AddSingleButton(productId: rec.product.id, product: rec),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddSingleButton extends StatelessWidget {
  const _AddSingleButton({required this.productId, required this.product});
  final String productId;
  final PlantRecommendation product;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        context.read<CartCubit>().add(product.product);
        showVerdoreToast(context,
            emoji: '🛒', message: '${product.product.name} added');
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: ShapeDecoration(
          color: p.evergreen,
          shape: const StadiumBorder(),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add_rounded, color: Colors.white, size: 16),
            SizedBox(width: 4),
            Text('Add',
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
