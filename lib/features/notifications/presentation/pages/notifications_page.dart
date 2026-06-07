import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/squircle.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  static final _items = <_Notification>[
    const _Notification(
      emoji: '🛵',
      title: 'Order on the way',
      body: 'Karthik is 5 minutes from your door.',
      time: 'Just now',
      tone: _Tone.action,
    ),
    const _Notification(
      emoji: '🌿',
      title: 'Your Tulsi shipped',
      body: 'Order VRD-3942 left Mettupalayam at 9:14 AM.',
      time: '2 h ago',
      tone: _Tone.info,
    ),
    const _Notification(
      emoji: '🌱',
      title: 'Your AI Garden Plan is ready',
      body: 'We picked 6 plants for your Apartment Balcony.',
      time: 'Yesterday',
      tone: _Tone.feature,
    ),
    const _Notification(
      emoji: '🌳',
      title: 'Your adopted Neem grew 4 cm',
      body: 'Month 3 update from Sulur — photo inside.',
      time: '2 days ago',
      tone: _Tone.feature,
    ),
    const _Notification(
      emoji: '⭐',
      title: '+150 Green Points earned',
      body: 'For your last order. You\'re 550 from your next reward.',
      time: '3 days ago',
      tone: _Tone.reward,
    ),
    const _Notification(
      emoji: '👨‍🌾',
      title: 'Rajan added 4 new vegetables',
      body: 'Fresh ridge gourd, snake gourd and more from Sulur.',
      time: '5 days ago',
      tone: _Tone.info,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Scaffold(
      backgroundColor: p.bg,
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: p.bg,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        actions: [
          TextButton(
            onPressed: () {},
            child: Text(
              'Mark all read',
              style: TextStyle(
                color: p.evergreen,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
      body: _items.isEmpty
          ? EmptyState(
              title: 'You\'re all caught up',
              subtitle: 'New order, plan and farm updates will appear here.',
              emoji: '🌿',
              onRetry: () => Navigator.of(context).maybePop(),
              retryLabel: 'Back home',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              itemCount: _items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                return AnimationConfiguration.staggeredList(
                  position: i,
                  duration: const Duration(milliseconds: 320),
                  child: SlideAnimation(
                    verticalOffset: 14,
                    child: FadeInAnimation(
                      child: _NotificationCard(item: _items[i]),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

enum _Tone { action, info, feature, reward }

class _Notification {
  const _Notification({
    required this.emoji,
    required this.title,
    required this.body,
    required this.time,
    required this.tone,
  });
  final String emoji;
  final String title;
  final String body;
  final String time;
  final _Tone tone;
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({required this.item});
  final _Notification item;

  Color _accent(BuildContext context) {
    final p = context.palette;
    return switch (item.tone) {
      _Tone.action => p.terracotta,
      _Tone.info => p.fern,
      _Tone.feature => p.evergreen,
      _Tone.reward => p.honey,
    };
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final accent = _accent(context);
    return Squircle(
      radius: AppDimensions.radiusCard,
      color: p.surface,
      border: Border.all(color: p.border),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Emoji bubble with toned background.
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accent.withValues(alpha: 0.12),
              ),
              child: Center(
                child: Text(item.emoji, style: const TextStyle(fontSize: 22)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: p.ink,
                              fontWeight: FontWeight.w700,
                              fontSize: 14.5,
                            )),
                      ),
                      Text(item.time,
                          style: TextStyle(
                              color: p.inkMuted,
                              fontSize: 11,
                              fontWeight: FontWeight.w500)),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(item.body,
                      style: TextStyle(
                          color: p.inkSoft,
                          fontSize: 13,
                          height: 1.4)),
                ],
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 280.ms);
  }
}
