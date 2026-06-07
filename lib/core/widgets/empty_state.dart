import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import 'ember_button.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.subtitle,
    this.emoji = '🌱',
    this.onRetry,
    this.retryLabel = 'Try again',
  });

  final String title;
  final String subtitle;
  final String emoji;
  final VoidCallback? onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 56)),
            const SizedBox(height: 16),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(color: p.inkSoft, fontSize: 14, height: 1.4),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 20),
              EmberButton(
                label: retryLabel,
                onPressed: onRetry,
                expand: false,
                variant: EmberButtonVariant.evergreen,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
