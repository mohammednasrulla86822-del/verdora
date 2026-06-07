import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';

/// The Verdore logo — a custom-painted sprout mark.
///
/// Two leaves rise from an evergreen seed-cradle in a soft V — the left leaf
/// is solid evergreen, the right leaf is brushed with the ember gradient
/// (terracotta → honey). The "V" hints at the wordmark, and the upward sprout
/// expresses growth + warmth in one mark.
///
/// All vector. No raster asset — scales to any size.
class VerdoreLogoMark extends StatelessWidget {
  const VerdoreLogoMark({
    super.key,
    this.size = 96,
    this.evergreen,
    this.emberStart,
    this.emberEnd,
    this.background,
    this.withBadge = true,
  });

  final double size;
  final Color? evergreen;
  final Color? emberStart;
  final Color? emberEnd;
  final Color? background;

  /// When true, paints a soft rounded badge underneath the mark.
  final bool withBadge;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _VerdoreLogoPainter(
          evergreen: evergreen ?? p.evergreen,
          emberStart: emberStart ?? p.terracotta,
          emberEnd: emberEnd ?? p.honey,
          background: background ?? p.sage,
          withBadge: withBadge,
        ),
      ),
    );
  }
}

class _VerdoreLogoPainter extends CustomPainter {
  _VerdoreLogoPainter({
    required this.evergreen,
    required this.emberStart,
    required this.emberEnd,
    required this.background,
    required this.withBadge,
  });

  final Color evergreen;
  final Color emberStart;
  final Color emberEnd;
  final Color background;
  final bool withBadge;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;
    final radius = w / 2;

    // 1) Soft circular badge.
    if (withBadge) {
      final badgePaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            background,
            background.withValues(alpha: 0.55),
          ],
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: radius));
      canvas.drawCircle(Offset(cx, cy), radius, badgePaint);
    }

    // 2) Seed-cradle — a small evergreen arc at the bottom (the "soil").
    final cradleRect = Rect.fromCenter(
      center: Offset(cx, cy + h * 0.20),
      width: w * 0.36,
      height: h * 0.12,
    );
    final cradlePaint = Paint()..color = evergreen;
    canvas.drawArc(cradleRect, 3.14, 3.14, false, cradlePaint);

    // 3) Central stem.
    final stemPaint = Paint()
      ..color = evergreen
      ..strokeWidth = w * 0.04
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(cx, cy + h * 0.16),
      Offset(cx, cy - h * 0.05),
      stemPaint,
    );

    // 4) Left leaf — solid evergreen, lower & broader.
    final leftLeaf = _leafPath(
      tip: Offset(cx - w * 0.30, cy - h * 0.30),
      base: Offset(cx - w * 0.01, cy - h * 0.02),
      bulge: 0.46,
    );
    canvas.drawPath(leftLeaf, Paint()..color = evergreen);

    // Vein on the left leaf.
    final leftVein = Path()
      ..moveTo(cx - w * 0.30, cy - h * 0.30)
      ..lineTo(cx - w * 0.01, cy - h * 0.02);
    canvas.drawPath(
      leftVein,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.18)
        ..strokeWidth = w * 0.012
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    // 5) Right leaf — ember-kissed, slightly taller (the brand's "warmth").
    final rightLeafBounds = Rect.fromCenter(
      center: Offset(cx + w * 0.12, cy - h * 0.20),
      width: w * 0.50,
      height: h * 0.40,
    );
    final rightLeaf = _leafPath(
      tip: Offset(cx + w * 0.28, cy - h * 0.36),
      base: Offset(cx + w * 0.01, cy - h * 0.05),
      bulge: 0.46,
    );

    final emberShader = LinearGradient(
      begin: Alignment.bottomLeft,
      end: Alignment.topRight,
      colors: [evergreen, emberStart, emberEnd],
      stops: const [0.0, 0.55, 1.0],
    ).createShader(rightLeafBounds);

    canvas.drawPath(rightLeaf, Paint()..shader = emberShader);

    // Vein on the right leaf.
    final rightVein = Path()
      ..moveTo(cx + w * 0.28, cy - h * 0.36)
      ..lineTo(cx + w * 0.01, cy - h * 0.05);
    canvas.drawPath(
      rightVein,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.30)
        ..strokeWidth = w * 0.012
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    // 6) Ember dot at the right-leaf tip — the spark.
    canvas.drawCircle(
      Offset(cx + w * 0.28, cy - h * 0.36),
      w * 0.028,
      Paint()..color = emberEnd,
    );
  }

  /// Builds a teardrop leaf path between [tip] and [base] with a controllable
  /// outer [bulge] expressed as a fraction of the tip→base length.
  ///
  /// e.g. bulge = 0.45 produces a leaf whose outer curve bows out by ~45% of
  /// the spine length — readable at any size, scales linearly with the canvas.
  Path _leafPath({required Offset tip, required Offset base, required double bulge}) {
    final mid = Offset((tip.dx + base.dx) / 2, (tip.dy + base.dy) / 2);
    final dx = base.dx - tip.dx;
    final dy = base.dy - tip.dy;
    final length = math.sqrt(dx * dx + dy * dy);
    if (length == 0) return Path()..addOval(Rect.fromCircle(center: tip, radius: 1));

    // Perpendicular unit vector (rotate the spine 90° CCW).
    final px = -dy / length;
    final py = dx / length;
    final outerOffset = bulge * length;
    final innerOffset = bulge * length * 0.22;

    final outer = Offset(
      mid.dx + px * outerOffset,
      mid.dy + py * outerOffset,
    );
    final inner = Offset(
      mid.dx - px * innerOffset,
      mid.dy - py * innerOffset,
    );

    return Path()
      ..moveTo(tip.dx, tip.dy)
      ..quadraticBezierTo(outer.dx, outer.dy, base.dx, base.dy)
      ..quadraticBezierTo(inner.dx, inner.dy, tip.dx, tip.dy)
      ..close();
  }

  @override
  bool shouldRepaint(_VerdoreLogoPainter old) =>
      old.evergreen != evergreen ||
      old.emberStart != emberStart ||
      old.emberEnd != emberEnd ||
      old.background != background ||
      old.withBadge != withBadge;
}

/// Logo + wordmark, used on splash, login, signup, onboarding.
class VerdoreLogo extends StatelessWidget {
  const VerdoreLogo({
    super.key,
    this.markSize = 56,
    this.wordSize = 26,
    this.showTagline = false,
    this.taglineColor,
    this.color,
    this.horizontal = false,
  });

  final double markSize;
  final double wordSize;
  final bool showTagline;
  final Color? taglineColor;
  final Color? color;
  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final ink = color ?? p.ink;
    final mark = VerdoreLogoMark(size: markSize);
    final word = Text(
      'Verdore',
      style: GoogleFonts.fraunces(
        fontSize: wordSize,
        fontWeight: FontWeight.w700,
        color: ink,
        letterSpacing: -0.6,
        height: 1.0,
      ),
    );

    if (horizontal) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          mark,
          const SizedBox(width: 10),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              word,
              if (showTagline) ...[
                const SizedBox(height: 2),
                Text(
                  'Fresh from Coimbatore',
                  style: TextStyle(
                    fontSize: 11,
                    color: taglineColor ?? p.inkSoft,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                  ),
                ),
              ],
            ],
          ),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        const SizedBox(height: 14),
        word,
        if (showTagline) ...[
          const SizedBox(height: 6),
          Text(
            'Fresh from Coimbatore',
            style: TextStyle(
              fontSize: 12,
              color: taglineColor ?? p.inkSoft,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ],
    );
  }
}
