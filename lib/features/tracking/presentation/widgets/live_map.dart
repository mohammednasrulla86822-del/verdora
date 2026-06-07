import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/widgets/squircle.dart';

class LiveMap extends StatefulWidget {
  const LiveMap({super.key, required this.progress});
  final double progress; // 0 - 1

  @override
  State<LiveMap> createState() => _LiveMapState();
}

class _LiveMapState extends State<LiveMap> with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Squircle(
      radius: AppDimensions.radiusCard,
      color: p.surfaceAlt,
      child: SizedBox(
        height: 220,
        child: RepaintBoundary(
          child: AnimatedBuilder(
            animation: _c,
            builder: (_, __) {
              return CustomPaint(
                size: Size.infinite,
                painter: _MapPainter(
                  progress: widget.progress,
                  pulse: _c.value,
                  road: p.fern.withValues(alpha: 0.35),
                  rider: p.terracotta,
                  destRing: p.honey,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  _MapPainter({
    required this.progress,
    required this.pulse,
    required this.road,
    required this.rider,
    required this.destRing,
  });
  final double progress;
  final double pulse;
  final Color road;
  final Color rider;
  final Color destRing;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Soft grid background.
    final grid = Paint()
      ..color = road.withValues(alpha: 0.25)
      ..strokeWidth = 0.6;
    for (double x = 0; x < w; x += 36) {
      canvas.drawLine(Offset(x, 0), Offset(x, h), grid);
    }
    for (double y = 0; y < h; y += 36) {
      canvas.drawLine(Offset(0, y), Offset(w, y), grid);
    }

    // Build a curvy path from start (left) to destination (right).
    final path = Path()
      ..moveTo(w * 0.10, h * 0.78)
      ..quadraticBezierTo(w * 0.32, h * 0.28, w * 0.52, h * 0.50)
      ..quadraticBezierTo(w * 0.72, h * 0.70, w * 0.88, h * 0.22);

    // Dashed path.
    final dashed = Paint()
      ..color = road
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    _drawDashedPath(canvas, path, dashed, dashLen: 12, gapLen: 8);

    // Compute rider position along the path at `progress`.
    final metrics = path.computeMetrics().toList();
    final pm = metrics.first;
    final point = pm.getTangentForOffset(pm.length * progress)?.position ??
        Offset(w * 0.5, h * 0.5);

    // Rider (terracotta circle + glow).
    final ringPaint = Paint()..color = rider.withValues(alpha: 0.18);
    canvas.drawCircle(point, 22 + 8 * math.sin(pulse * math.pi * 2), ringPaint);
    canvas.drawCircle(point, 14, Paint()..color = rider);
    canvas.drawCircle(point, 14, Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = 2);

    // Bike emoji-as-text.
    final tp = TextPainter(
      text: const TextSpan(text: '🛵', style: TextStyle(fontSize: 18)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, point.translate(-tp.width / 2, -tp.height / 2));

    // Destination (top-right).
    final dest = Offset(w * 0.88, h * 0.22);
    final destOuter = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = destRing;
    canvas.drawCircle(dest, 18 + 4 * math.sin(pulse * math.pi * 2), destOuter);
    canvas.drawCircle(dest, 8, Paint()..color = destRing);
    final destEmoji = TextPainter(
      text: const TextSpan(text: '🏠', style: TextStyle(fontSize: 16)),
      textDirection: TextDirection.ltr,
    )..layout();
    destEmoji.paint(canvas, dest.translate(-destEmoji.width / 2, -destEmoji.height / 2));

    // Origin.
    final origin = Offset(w * 0.10, h * 0.78);
    final originEmoji = TextPainter(
      text: const TextSpan(text: '🌾', style: TextStyle(fontSize: 16)),
      textDirection: TextDirection.ltr,
    )..layout();
    originEmoji.paint(canvas, origin.translate(-originEmoji.width / 2, -originEmoji.height / 2));
  }

  void _drawDashedPath(Canvas canvas, Path path, Paint paint,
      {required double dashLen, required double gapLen}) {
    for (final m in path.computeMetrics()) {
      double dist = 0;
      while (dist < m.length) {
        final next = (dist + dashLen).clamp(0.0, m.length);
        canvas.drawPath(m.extractPath(dist, next), paint);
        dist = next + gapLen;
      }
    }
  }

  @override
  bool shouldRepaint(_MapPainter old) =>
      old.progress != progress || old.pulse != pulse;
}
