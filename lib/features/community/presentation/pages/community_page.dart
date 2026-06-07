import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/widgets/squircle.dart';

class CommunityPage extends StatelessWidget {
  const CommunityPage({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    const posts = [
      ('Priya', '🌿', 'My basil from Verdore seeds — 3 weeks in!', 124),
      ('Karthik', '🍅', 'First tomato harvest from balcony 🍅', 89),
      ('Meera', '🌳', 'Adopted a neem in Sulur, here\'s month 3.', 212),
    ];
    return Scaffold(
      backgroundColor: p.bg,
      appBar: AppBar(
        title: const Text('Verdore Community'),
        backgroundColor: p.bg,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: posts.length,
        separatorBuilder: (_, __) => const SizedBox(height: 14),
        itemBuilder: (context, i) {
          final post = posts[i];
          return Squircle(
            radius: AppDimensions.radiusCard,
            color: p.surface,
            border: Border.all(color: p.border),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: p.surfaceAlt,
                        child: const Text('👤', style: TextStyle(fontSize: 18)),
                      ),
                      const SizedBox(width: 10),
                      Text(post.$1,
                          style: TextStyle(
                              fontWeight: FontWeight.w700, color: p.ink)),
                      const Spacer(),
                      Text('2h',
                          style: TextStyle(color: p.inkMuted, fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Squircle(
                    radius: AppDimensions.radiusInput,
                    color: p.surfaceAlt,
                    child: SizedBox(
                      height: 140,
                      child: Center(
                        child: Text(post.$2,
                            style: const TextStyle(fontSize: 80)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(post.$3,
                      style: TextStyle(color: p.ink, fontSize: 14)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.favorite_rounded, color: p.clay, size: 18),
                      const SizedBox(width: 4),
                      Text('${post.$4}',
                          style:
                              TextStyle(color: p.inkSoft, fontWeight: FontWeight.w600)),
                      const SizedBox(width: 16),
                      Icon(Icons.mode_comment_rounded, color: p.inkSoft, size: 18),
                      const SizedBox(width: 4),
                      Text('12',
                          style: TextStyle(color: p.inkSoft, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
