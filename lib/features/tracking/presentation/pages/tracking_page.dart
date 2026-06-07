import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/widgets/squircle.dart';
import '../../domain/order_status.dart';
import '../bloc/tracking_bloc.dart';
import '../widgets/live_map.dart';

class TrackingPage extends StatelessWidget {
  const TrackingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TrackingBloc()..add(const TrackingStarted()),
      child: const _TrackingView(),
    );
  }
}

class _TrackingView extends StatelessWidget {
  const _TrackingView();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Scaffold(
      backgroundColor: p.bg,
      body: BlocBuilder<TrackingBloc, TrackingState>(
        builder: (context, state) {
          final progress = (state.stage.index / (OrderStage.values.length - 1)).clamp(0.0, 1.0);
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Dynamic-island-style pill.
                  _StatusPill(stage: state.stage, etaMinutes: state.etaMinutes),
                  const SizedBox(height: 18),
                  Text('Track your order',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text('Order VRD-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}',
                      style: TextStyle(color: p.inkSoft, fontSize: 13)),
                  const SizedBox(height: 18),
                  LiveMap(progress: progress),
                  const SizedBox(height: 18),
                  const _RiderCard(),
                  const SizedBox(height: 16),
                  _Timeline(current: state.stage),
                  const SizedBox(height: 16),
                  const _OrderSummary(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.stage, required this.etaMinutes});
  final OrderStage stage;
  final int etaMinutes;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final delivered = stage == OrderStage.delivered;
    return Center(
      child: Squircle(
        radius: AppDimensions.radiusPill,
        color: delivered ? p.freshGreen : p.evergreen,
        shadows: [
          BoxShadow(
            color: (delivered ? p.freshGreen : p.evergreen).withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                ),
              ).animate(onPlay: (c) => c.repeat(reverse: true))
                  .scaleXY(duration: 1000.ms, begin: 1, end: 1.6),
              const SizedBox(width: 10),
              Text(
                delivered ? 'Delivered 🌿' : '${stage.label} · $etaMinutes min',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RiderCard extends StatelessWidget {
  const _RiderCard();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Squircle(
      radius: AppDimensions.radiusCard,
      color: p.surface,
      border: Border.all(color: p.border),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: p.surfaceAlt,
              child: const Text('👨', style: TextStyle(fontSize: 22)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Karthik',
                      style: TextStyle(fontWeight: FontWeight.w700, color: p.ink)),
                  Row(
                    children: [
                      Icon(Icons.star_rounded, color: p.honey, size: 14),
                      const SizedBox(width: 2),
                      Text('4.9 · Your rider',
                          style: TextStyle(color: p.inkSoft, fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),
            _IconBtn(icon: Icons.call_rounded, onTap: () {}),
            const SizedBox(width: 8),
            _IconBtn(icon: Icons.message_rounded, onTap: () {}),
          ],
        ),
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  const _IconBtn({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: p.surfaceAlt,
          border: Border.all(color: p.border),
        ),
        child: Icon(icon, color: p.evergreen, size: 18),
      ),
    );
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.current});
  final OrderStage current;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Squircle(
      radius: AppDimensions.radiusCard,
      color: p.surface,
      border: Border.all(color: p.border),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: List.generate(OrderStage.values.length, (i) {
            final stage = OrderStage.values[i];
            final done = i < current.index;
            final isCurrent = i == current.index;
            final isLast = i == OrderStage.values.length - 1;
            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: done || isCurrent ? p.fern : p.surfaceAlt,
                          border: isCurrent ? Border.all(color: p.honey, width: 2) : null,
                        ),
                        child: done
                            ? const Icon(Icons.check_rounded, color: Colors.white, size: 14)
                            : null,
                      ),
                      if (!isLast)
                        Expanded(
                          child: Container(
                            width: 2,
                            color: done ? p.fern : p.surfaceAlt,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(stage.label,
                              style: TextStyle(
                                  color: done || isCurrent ? p.ink : p.inkMuted,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14)),
                          const SizedBox(height: 2),
                          Text(stage.detail,
                              style: TextStyle(color: p.inkSoft, fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _OrderSummary extends StatelessWidget {
  const _OrderSummary();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Squircle(
      radius: AppDimensions.radiusCard,
      color: p.surface,
      border: Border.all(color: p.border),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Icon(Icons.receipt_long_rounded, color: p.evergreen),
                const SizedBox(width: 10),
                Expanded(
                  child: Text('Order summary',
                      style: TextStyle(
                          color: p.ink, fontWeight: FontWeight.w700)),
                ),
                Text('₹842',
                    style: TextStyle(color: p.terracotta, fontWeight: FontWeight.w700, fontSize: 18)),
              ],
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Paid via UPI · 12 Race Course Road',
                  style: TextStyle(color: p.inkSoft, fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }
}
