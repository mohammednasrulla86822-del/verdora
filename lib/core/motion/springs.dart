import 'package:flutter/widgets.dart';

/// Spring curves used across the app — never linear.
class Springs {
  Springs._();

  static const SpringDescription gentle = SpringDescription(
    mass: 1.0,
    stiffness: 180,
    damping: 18,
  );

  static const SpringDescription snappy = SpringDescription(
    mass: 1.0,
    stiffness: 380,
    damping: 22,
  );

  static const Curve entry = Curves.easeOutCubic;
  static const Curve press = Curves.easeOut;
  static const Curve tap = Curves.easeOutBack;

  static const Duration short = Duration(milliseconds: 180);
  static const Duration medium = Duration(milliseconds: 320);
  static const Duration long = Duration(milliseconds: 480);
  static const Duration ambient = Duration(seconds: 3);
}

/// Honors `MediaQuery.disableAnimations` so reduce-motion users don't get
/// ambient loops / springs.
extension MotionContextX on BuildContext {
  bool get motionReduced => MediaQuery.disableAnimationsOf(this);
}
