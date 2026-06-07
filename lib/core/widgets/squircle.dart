import 'package:flutter/material.dart';

import '../constants/app_dimensions.dart';

/// Radius threshold beyond which a request is treated as a pill (and routed to
/// [StadiumBorder]). [ContinuousRectangleBorder] renders subtle vertical-line
/// artifacts on the sides when the corner radius approaches or exceeds half
/// the smaller dimension — `StadiumBorder` is mathematically a perfect oval
/// and avoids the problem entirely.
const double _pillThreshold = 40;

/// Squircle-style shape border helper.
///
/// * Pill radii → [StadiumBorder] (clean rendering).
/// * Card radii → [ContinuousRectangleBorder] (true continuous corners).
ShapeBorder squircle({
  double radius = AppDimensions.radiusCard,
  Color borderColor = Colors.transparent,
  double borderWidth = 0,
}) {
  final side = borderWidth == 0
      ? BorderSide.none
      : BorderSide(color: borderColor, width: borderWidth);

  if (radius >= _pillThreshold) {
    return StadiumBorder(side: side);
  }
  // Multiplier of 1.4 keeps the visual size close to the requested radius
  // while letting Flutter render the continuous corner cleanly.
  return ContinuousRectangleBorder(
    side: side,
    borderRadius: BorderRadius.circular(radius * 1.4),
  );
}

/// Matching BorderRadius for places that want a raw `BorderRadius` rather than
/// a `ShapeBorder` (e.g. `ClipRRect`). Pills don't have a meaningful
/// BorderRadius — callers should use [StadiumBorder] or clip to a circle.
BorderRadius squircleRadius(double r) => BorderRadius.circular(r * 1.4);

/// Convenience wrapper for clipping content to a squircle.
class Squircle extends StatelessWidget {
  const Squircle({
    super.key,
    required this.child,
    this.radius = AppDimensions.radiusCard,
    this.color,
    this.border,
    this.shadows,
  });

  final Widget child;
  final double radius;
  final Color? color;
  final Border? border;
  final List<BoxShadow>? shadows;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: ShapeDecoration(
        color: color,
        shape: squircle(
          radius: radius,
          borderColor: border?.top.color ?? Colors.transparent,
          borderWidth: border?.top.width ?? 0,
        ),
        shadows: shadows,
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}
