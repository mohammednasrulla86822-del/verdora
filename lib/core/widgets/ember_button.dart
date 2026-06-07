import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_colors.dart';
import '../constants/app_dimensions.dart';
import '../motion/springs.dart';
import 'squircle.dart';

enum EmberButtonVariant { ember, evergreen, ghost }

/// Premium primary action. Ember gradient = hero; evergreen = standard.
class EmberButton extends StatefulWidget {
  const EmberButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = EmberButtonVariant.ember,
    this.expand = true,
    this.loading = false,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final EmberButtonVariant variant;
  final bool expand;
  final bool loading;

  @override
  State<EmberButton> createState() => _EmberButtonState();
}

class _EmberButtonState extends State<EmberButton> {
  bool _pressed = false;

  void _setPressed(bool v) {
    if (_pressed == v) return;
    setState(() => _pressed = v);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final disabled = widget.onPressed == null || widget.loading;

    final fill = switch (widget.variant) {
      EmberButtonVariant.ember => null,
      EmberButtonVariant.evergreen => palette.evergreen,
      EmberButtonVariant.ghost => Colors.transparent,
    };

    final fg = widget.variant == EmberButtonVariant.ghost ? palette.evergreen : Colors.white;

    final glowColor = widget.variant == EmberButtonVariant.ember
        ? palette.terracotta.withValues(alpha: 0.28)
        : palette.evergreen.withValues(alpha: 0.18);

    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
      child: Row(
        mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (widget.loading) ...[
            SizedBox(
              height: 18,
              width: 18,
              child: CircularProgressIndicator(strokeWidth: 2, color: fg),
            ),
            const SizedBox(width: 12),
          ] else if (widget.icon != null) ...[
            Icon(widget.icon, size: 20, color: fg),
            const SizedBox(width: 8),
          ],
          Text(
            widget.label,
            style: TextStyle(
              color: fg,
              fontWeight: FontWeight.w700,
              fontSize: 15,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );

    final container = AnimatedScale(
      duration: Springs.short,
      curve: Springs.press,
      scale: _pressed ? 0.97 : 1.0,
      child: Container(
        decoration: ShapeDecoration(
          color: fill,
          gradient: widget.variant == EmberButtonVariant.ember ? AppColors.emberCta : null,
          shape: squircle(
            radius: AppDimensions.radiusPill,
            borderColor: widget.variant == EmberButtonVariant.ghost
                ? palette.evergreen
                : Colors.transparent,
            borderWidth: widget.variant == EmberButtonVariant.ghost ? 1.5 : 0,
          ),
          shadows: disabled || widget.variant == EmberButtonVariant.ghost
              ? const []
              : [
                  BoxShadow(
                    color: glowColor,
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
        ),
        child: Opacity(opacity: disabled ? 0.55 : 1, child: content),
      ),
    );

    return Semantics(
      button: true,
      label: widget.label,
      enabled: !disabled,
      child: GestureDetector(
        onTapDown: disabled ? null : (_) => _setPressed(true),
        onTapCancel: () => _setPressed(false),
        onTapUp: (_) => _setPressed(false),
        onTap: disabled
            ? null
            : () {
                HapticFeedback.lightImpact();
                widget.onPressed?.call();
              },
        child: widget.expand
            ? SizedBox(width: double.infinity, child: container)
            : container,
      ),
    );
  }
}
