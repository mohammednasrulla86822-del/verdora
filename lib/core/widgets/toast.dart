import 'package:another_flushbar/flushbar.dart';
import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_dimensions.dart';

void showVerdoreToast(
  BuildContext context, {
  required String message,
  String? emoji,
  bool error = false,
}) {
  final p = context.palette;
  Flushbar<void>(
    messageText: Row(
      children: [
        if (emoji != null) ...[
          Text(emoji, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Text(
            message,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14),
          ),
        ),
      ],
    ),
    backgroundColor: error ? p.clay : p.freshGreen,
    flushbarPosition: FlushbarPosition.TOP,
    margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
    borderRadius: BorderRadius.circular(AppDimensions.radiusInput),
    duration: const Duration(milliseconds: 2000),
    flushbarStyle: FlushbarStyle.FLOATING,
    boxShadows: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.15),
        blurRadius: 14,
        offset: const Offset(0, 6),
      ),
    ],
  ).show(context);
}
