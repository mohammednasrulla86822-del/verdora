import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/data/mock_data.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/ember_button.dart';
import '../../../../core/widgets/product_image.dart';
import '../../../../core/widgets/squircle.dart';
import '../../../../core/widgets/toast.dart';
import '../../domain/tree.dart';

class TreeAdoptionPage extends StatefulWidget {
  const TreeAdoptionPage({super.key});

  @override
  State<TreeAdoptionPage> createState() => _TreeAdoptionPageState();
}

class _TreeAdoptionPageState extends State<TreeAdoptionPage> {
  late final ConfettiController _confetti;
  Tree? _adopted;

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

  void _adopt(Tree tree) {
    setState(() => _adopted = tree);
    _confetti.play();
    showVerdoreToast(context,
        emoji: '🌳', message: 'You adopted a ${tree.species} in ${tree.location}!');
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Scaffold(
      backgroundColor: p.bg,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                expandedHeight: 240,
                backgroundColor: const Color(0xFF14352A),
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                flexibleSpace: const FlexibleSpaceBar(
                  background: DecoratedBox(
                    decoration: BoxDecoration(gradient: AppColors.forestDeep),
                    child: SafeArea(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: 24),
                            Text('🌳', style: TextStyle(fontSize: 56)),
                            SizedBox(height: 6),
                            Text('Adopt a tree in Coimbatore',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700)),
                            SizedBox(height: 6),
                            Text('Plant. Track. Cool the city.',
                                style: TextStyle(
                                    color: AppColors.sageLight, fontSize: 14)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Row(
                    children: [
                      _Stat(value: '2,418', label: 'Trees adopted'),
                      _Stat(value: '53 t', label: 'CO₂/year'),
                      _Stat(value: '12', label: 'Locations'),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: Text('Choose your tree',
                      style: Theme.of(context).textTheme.titleMedium),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                sliver: SliverList.separated(
                  itemCount: MockData.trees.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, i) {
                    final tree = MockData.trees[i];
                    return Squircle(
                      radius: AppDimensions.radiusCard,
                      color: p.surface,
                      border: Border.all(color: p.border),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Squircle(
                              radius: AppDimensions.radiusInput,
                              color: p.surfaceAlt,
                              child: SizedBox(
                                width: 72,
                                height: 72,
                                child: ProductImage(
                                  imageUrl: MockData.treeImages[tree.id],
                                  emoji: tree.emoji,
                                  emojiSize: 32,
                                  cacheWidth: 240,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(tree.species,
                                      style: Theme.of(context).textTheme.titleSmall),
                                  Text('${tree.ageYears}-yr old · ${tree.location}',
                                      style: TextStyle(color: p.inkSoft, fontSize: 12)),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      _Chip(text: '${tree.co2KgPerYear} kg CO₂/yr', color: p.freshGreen),
                                      const SizedBox(width: 6),
                                      _Chip(text: 'Native', color: p.fern),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('${inr(tree.annualCost)}/yr',
                                    style: TextStyle(
                                        color: p.terracotta,
                                        fontWeight: FontWeight.w700)),
                                const SizedBox(height: 6),
                                EmberButton(
                                  label: 'Adopt',
                                  expand: false,
                                  variant: EmberButtonVariant.evergreen,
                                  onPressed: () => _adopt(tree),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              if (_adopted != null)
                SliverToBoxAdapter(child: _GrowthTimeline(tree: _adopted!)),
              const SliverToBoxAdapter(child: SizedBox(height: 40)),
            ],
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confetti,
              blastDirectionality: BlastDirectionality.explosive,
              numberOfParticles: 24,
              colors: [p.freshGreen, p.honey, p.fern, p.terracotta],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Expanded(
      child: Column(
        children: [
          Text(value,
              style: TextStyle(
                  color: p.evergreen,
                  fontSize: 20,
                  fontWeight: FontWeight.w800)),
          Text(label, style: TextStyle(color: p.inkSoft, fontSize: 11)),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.text, required this.color});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text,
          style: TextStyle(
              color: color, fontSize: 10, fontWeight: FontWeight.w700)),
    );
  }
}

class _GrowthTimeline extends StatelessWidget {
  const _GrowthTimeline({required this.tree});
  final Tree tree;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    const months = [
      ('Month 1', '🌱'),
      ('Month 3', '🌿'),
      ('Month 6', '🪴'),
      ('Month 12', '🌳'),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Squircle(
        radius: AppDimensions.radiusCard,
        color: p.surfaceAlt,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Your ${tree.species} timeline',
                  style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 12),
              Row(
                children: months.map((m) {
                  return Expanded(
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: p.surface,
                          child: Text(m.$2, style: const TextStyle(fontSize: 24)),
                        ),
                        const SizedBox(height: 6),
                        Text(m.$1,
                            style: TextStyle(
                                color: p.inkSoft, fontSize: 11, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              EmberButton(
                label: 'Download certificate',
                icon: Icons.workspace_premium_rounded,
                variant: EmberButtonVariant.evergreen,
                onPressed: () => showVerdoreToast(context,
                    emoji: '📜', message: 'Certificate emailed to you'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
