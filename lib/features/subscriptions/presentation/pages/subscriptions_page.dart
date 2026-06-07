import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/widgets/ember_button.dart';
import '../../../../core/widgets/squircle.dart';
import '../../../../core/widgets/toast.dart';
import '../cubit/frequency_cubit.dart';

class SubscriptionsPage extends StatelessWidget {
  const SubscriptionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => FrequencyCubit(),
      child: const _SubscriptionsView(),
    );
  }
}

class _SubscriptionsView extends StatefulWidget {
  const _SubscriptionsView();

  @override
  State<_SubscriptionsView> createState() => _SubscriptionsViewState();
}

class _SubscriptionsViewState extends State<_SubscriptionsView> {
  late final ConfettiController _confetti;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(milliseconds: 900));
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  void _subscribe(String plan) {
    _confetti.play();
    showVerdoreToast(context,
        emoji: '🌿', message: 'You\'re subscribed to the $plan box');
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    const plans = [
      _Plan('Starter', '🌱', 299, 'Perfect for solos', [
        '3 seasonal vegetables',
        '1 fruit pack',
        '1 herbs bunch',
        'Recipe card',
      ]),
      _Plan('Family', '🌿', 599, 'Most popular', [
        '6 seasonal vegetables',
        '2 fruit packs',
        '2 herbs bunches',
        '500g dal or pulses',
      ], badge: 'MOST POPULAR'),
      _Plan('Premium', '🌳', 999, 'Everything in season', [
        '8+ vegetables, 3 fruit packs',
        'Exotic & rare picks',
        'Organic eggs & dairy',
        'Free chef\'s recipe e-book',
      ]),
    ];
    return Scaffold(
      backgroundColor: p.bg,
      appBar: AppBar(
        title: const Text('Smart Boxes'),
        backgroundColor: p.bg,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              Text(
                'Fresh produce, delivered on schedule',
                style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 22),
              ),
              const SizedBox(height: 6),
              Text('Pause, swap or skip any week.',
                  style: TextStyle(color: p.inkSoft)),
              const SizedBox(height: 18),
              const _FrequencyPill(),
              const SizedBox(height: 22),
              ...plans.map((plan) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _PlanCard(
                    plan: plan,
                    onSubscribe: () => _subscribe(plan.name),
                  ),
                );
              }),
            ],
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confetti,
              blastDirectionality: BlastDirectionality.explosive,
              numberOfParticles: 22,
              colors: [p.freshGreen, p.honey, p.fern],
            ),
          ),
        ],
      ),
    );
  }
}

class _Plan {
  const _Plan(this.name, this.emoji, this.price, this.subtitle, this.bullets,
      {this.badge});
  final String name;
  final String emoji;
  final int price;
  final String subtitle;
  final List<String> bullets;
  final String? badge;
}

class _FrequencyPill extends StatelessWidget {
  const _FrequencyPill();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return BlocBuilder<FrequencyCubit, SubFrequency>(
      builder: (context, freq) {
        const labels = ['Weekly', 'Bi-weekly', 'Monthly'];
        const values = SubFrequency.values;
        return Squircle(
          radius: AppDimensions.radiusPill,
          color: p.surfaceAlt,
          border: Border.all(color: p.border),
          child: SizedBox(
            height: 48,
            child: LayoutBuilder(
              builder: (context, c) {
                final tabW = c.maxWidth / labels.length;
                return Stack(
                  children: [
                    AnimatedAlign(
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeOutCubic,
                      alignment: Alignment(
                        -1 + (freq.index * 2 / (labels.length - 1)),
                        0,
                      ),
                      child: Container(
                        width: tabW - 8,
                        height: 40,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: ShapeDecoration(
                          color: p.evergreen,
                          shape: const StadiumBorder(),
                        ),
                      ),
                    ),
                    Row(
                      children: List.generate(labels.length, (i) {
                        final active = freq == values[i];
                        return Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => context.read<FrequencyCubit>().set(values[i]),
                            child: Center(
                              child: Text(
                                labels[i],
                                style: TextStyle(
                                  color: active ? Colors.white : p.ink,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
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
        );
      },
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.plan, required this.onSubscribe});
  final _Plan plan;
  final VoidCallback onSubscribe;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final highlighted = plan.badge != null;
    final card = Squircle(
      radius: AppDimensions.radiusTile,
      color: p.surface,
      border: Border.all(color: highlighted ? p.honey : p.border, width: highlighted ? 1.5 : 1),
      shadows: highlighted
          ? [
              BoxShadow(
                color: p.honey.withValues(alpha: 0.20),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ]
          : null,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(plan.emoji, style: const TextStyle(fontSize: 32)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(plan.name,
                          style: Theme.of(context).textTheme.titleMedium),
                      Text(plan.subtitle,
                          style: TextStyle(color: p.inkSoft, fontSize: 12)),
                    ],
                  ),
                ),
                if (plan.badge != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: p.honey,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(plan.badge!,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800)),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('₹${plan.price}',
                    style: TextStyle(
                        color: p.terracotta,
                        fontSize: 28,
                        fontWeight: FontWeight.w800)),
                Text(' /box',
                    style: TextStyle(color: p.inkSoft, fontSize: 13)),
              ],
            ),
            const SizedBox(height: 12),
            ...plan.bullets.map((b) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle_rounded, color: p.fern, size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(b,
                            style: TextStyle(color: p.ink, fontSize: 13)),
                      ),
                    ],
                  ),
                )),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: EmberButton(
                    label: 'Subscribe',
                    variant: highlighted ? EmberButtonVariant.ember : EmberButtonVariant.evergreen,
                    onPressed: onSubscribe,
                  ),
                ),
                const SizedBox(width: 10),
                EmberButton(
                  label: 'Customize',
                  variant: EmberButtonVariant.ghost,
                  expand: false,
                  onPressed: () {},
                ),
              ],
            ),
          ],
        ),
      ),
    );
    if (!highlighted) return card;
    return card.animate(onPlay: (c) => c.repeat(reverse: true)).moveY(
        duration: 2600.ms, begin: 0, end: -3, curve: Curves.easeInOut);
  }
}
