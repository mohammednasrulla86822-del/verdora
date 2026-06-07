import 'package:cached_network_image/cached_network_image.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/data/mock_data.dart';
import '../../../../core/motion/springs.dart';
import '../../../../core/widgets/ember_button.dart';
import '../../../../core/widgets/product_card.dart';
import '../../../../core/widgets/squircle.dart';
import '../bloc/scan_bloc.dart';

class AIDoctorPage extends StatelessWidget {
  const AIDoctorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ScanBloc(),
      child: const _AIDoctorView(),
    );
  }
}

class _AIDoctorView extends StatelessWidget {
  const _AIDoctorView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E1512),
      appBar: AppBar(
        title: const Text('AI Plant Doctor', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: BlocBuilder<ScanBloc, ScanState>(
        builder: (context, state) {
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Snap a leaf.\nGet a diagnosis.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('Powered by Verdore AI · Coimbatore-trained',
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.6))),
                  const SizedBox(height: 20),
                  _CameraSurface(state: state),
                  const SizedBox(height: 20),
                  if (state is ScanIdle) ...[
                    EmberButton(
                      label: 'Take a photo',
                      icon: Icons.camera_alt_rounded,
                      onPressed: () => context.read<ScanBloc>().add(const ScanRequested()),
                    ),
                    const SizedBox(height: 10),
                    EmberButton(
                      label: 'Upload from gallery',
                      icon: Icons.image_rounded,
                      variant: EmberButtonVariant.ghost,
                      onPressed: () => context.read<ScanBloc>().add(const ScanRequested()),
                    ),
                  ],
                  if (state is ScanScanning) ...[
                    const EmberButton(
                      label: 'Analyzing…',
                      loading: true,
                      onPressed: null,
                    ),
                  ],
                  AnimatedSwitcher(
                    duration: Springs.medium,
                    child: state is ScanComplete
                        ? _DiagnosisCard(diagnosis: state.diagnosis)
                        : const SizedBox.shrink(),
                  ),
                  if (state is ScanComplete) ...[
                    const SizedBox(height: 16),
                    EmberButton(
                      label: 'Scan again',
                      variant: EmberButtonVariant.ghost,
                      onPressed: () => context.read<ScanBloc>().add(const ScanReset()),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CameraSurface extends StatelessWidget {
  const _CameraSurface({required this.state});
  final ScanState state;

  @override
  Widget build(BuildContext context) {
    final scanning = state is ScanScanning;
    return AspectRatio(
      aspectRatio: 0.78,
      child: Squircle(
        radius: AppDimensions.radiusTile,
        color: const Color(0xFF14352A),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(
              imageUrl: HeroImages.aiDoctor,
              fit: BoxFit.cover,
              memCacheWidth: 800,
              errorWidget: (_, __, ___) => const Center(
                child: Text('🌿', style: TextStyle(fontSize: 120)),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.1),
                    Colors.black.withValues(alpha: 0.45),
                  ],
                ),
              ),
            ),
            // Brackets via dotted_border on a transparent frame.
            Padding(
              padding: const EdgeInsets.all(16),
              child: DottedBorder(
                color: AppColors.honeyDark,
                strokeWidth: 2,
                dashPattern: const [6, 6],
                borderType: BorderType.RRect,
                radius: const Radius.circular(20),
                child: const SizedBox.expand(),
              ),
            ),
            if (scanning)
              const Positioned.fill(child: _ScanLine()),
            if (scanning)
              const Positioned(
                bottom: 16,
                left: 0,
                right: 0,
                child: Center(
                  child: Text('Analyzing leaf…',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ScanLine extends StatefulWidget {
  const _ScanLine();
  @override
  State<_ScanLine> createState() => _ScanLineState();
}

class _ScanLineState extends State<_ScanLine> with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))
      ..repeat(reverse: true);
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
          return Align(
            alignment: Alignment(0, _c.value * 2 - 1),
            child: Container(
              height: 3,
              margin: const EdgeInsets.symmetric(horizontal: 36),
              decoration: BoxDecoration(
                gradient: AppColors.emberCta,
                borderRadius: BorderRadius.circular(4),
                boxShadow: const [
                  BoxShadow(color: Color(0x88E07A55), blurRadius: 14, offset: Offset(0, 0)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DiagnosisCard extends StatelessWidget {
  const _DiagnosisCard({required this.diagnosis});
  final Diagnosis diagnosis;

  Color _severityColor(BuildContext context) {
    final p = context.palette;
    return switch (diagnosis.severity) {
      DiagnosisSeverity.low => p.freshGreen,
      DiagnosisSeverity.medium => p.honey,
      DiagnosisSeverity.high => p.clay,
    };
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final recommended = MockData.products
        .where((prod) => diagnosis.recommendedProductIds.contains(prod.id))
        .toList();
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Squircle(
        radius: AppDimensions.radiusTile,
        color: const Color(0xFF16201B),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: _severityColor(context),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      switch (diagnosis.severity) {
                        DiagnosisSeverity.low => 'LOW',
                        DiagnosisSeverity.medium => 'MEDIUM',
                        DiagnosisSeverity.high => 'HIGH',
                      },
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text('92% confident',
                      style: TextStyle(color: p.inkSoft, fontSize: 11)),
                ],
              ),
              const SizedBox(height: 10),
              Text(diagnosis.disease,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text(diagnosis.treatment,
                  style:
                      TextStyle(color: Colors.white.withValues(alpha: 0.75), fontSize: 13, height: 1.4)),
              if (recommended.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text('Recommended treatment',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                SizedBox(
                  height: 230,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: recommended.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 10),
                    itemBuilder: (_, i) => SizedBox(
                      width: 160,
                      child: ProductCard(product: recommended[i]),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.08, end: 0);
  }
}
