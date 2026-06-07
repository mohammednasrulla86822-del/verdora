import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/network/connectivity_cubit.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/widgets/squircle.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../wishlist/presentation/cubit/wishlist_cubit.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Scaffold(
      backgroundColor: p.bg,
      body: ListView(
        padding: EdgeInsets.only(bottom: 140, top: MediaQuery.paddingOf(context).top),
        children: [
          const _Header(),
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: _StatsRow(),
          ),
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: _GreenPointsCard(),
          ),
          const SizedBox(height: 24),
          const _SectionTitle('Account'),
          _MenuItem(icon: Icons.location_on_outlined, label: 'Addresses', onTap: () {}),
          _MenuItem(
              icon: Icons.receipt_long_rounded,
              label: 'Orders',
              onTap: () => context.go('/tracking')),
          BlocBuilder<WishlistCubit, Set<String>>(
            builder: (context, ids) => _MenuItem(
              icon: Icons.favorite_border_rounded,
              label: 'Wishlist',
              trailing: ids.isEmpty
                  ? null
                  : Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: p.clay.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${ids.length}',
                        style: TextStyle(
                          color: p.clay,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
              onTap: () => context.push('/wishlist'),
            ),
          ),
          _MenuItem(
            icon: Icons.subscriptions_outlined,
            label: 'Subscriptions',
            onTap: () => context.push('/features/subscriptions'),
          ),
          const SizedBox(height: 16),
          const _SectionTitle('Preferences'),
          const _ThemeToggleTile(),
          BlocBuilder<ConnectivityCubit, bool>(
            builder: (context, online) => _MenuItem(
              icon: online ? Icons.wifi_rounded : Icons.cloud_off_rounded,
              label: 'Simulate offline',
              trailing: Switch(
                value: !online,
                activeThumbColor: p.terracotta,
                onChanged: (v) =>
                    context.read<ConnectivityCubit>().setOnline(!v),
              ),
              onTap: () => context.read<ConnectivityCubit>().toggle(),
            ),
          ),
          _MenuItem(
            icon: Icons.notifications_none_rounded,
            label: 'Notifications',
            onTap: () => context.push('/notifications'),
          ),
          const SizedBox(height: 16),
          const _SectionTitle('Support'),
          _MenuItem(icon: Icons.help_outline_rounded, label: 'Help & FAQs', onTap: () {}),
          _MenuItem(icon: Icons.policy_outlined, label: 'Privacy', onTap: () {}),
          _MenuItem(
            icon: Icons.logout_rounded,
            label: 'Sign out',
            onTap: () => _confirmSignOut(context),
            danger: true,
          ),
        ],
      ),
    );
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final p = context.palette;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: p.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Sign out of Verdore?',
              style: TextStyle(color: p.ink, fontWeight: FontWeight.w700)),
          content: Text(
            'You\'ll need to sign in again to place orders or track your garden plan.',
            style: TextStyle(color: p.inkSoft, fontSize: 13.5, height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text('Stay signed in',
                  style: TextStyle(color: p.inkSoft, fontWeight: FontWeight.w600)),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text('Sign out',
                  style: TextStyle(color: p.clay, fontWeight: FontWeight.w700)),
            ),
          ],
        );
      },
    );
    if (confirmed == true && context.mounted) {
      context.read<AuthCubit>().logout();
      context.go('/login');
    }
  }
}

class _Header extends StatelessWidget {
  const _Header();

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '🌿';
    final f = parts.first[0].toUpperCase();
    if (parts.length == 1) return f;
    final l = parts.last[0].toUpperCase();
    return '$f$l';
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthCubit>().state.user;
    final name = user?.name ?? 'Verdore Member';
    final email = user?.email ?? 'Coimbatore, Tamil Nadu';
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.forestDeep),
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
      child: Column(
        children: [
          const Row(
            children: [
              Text('Profile',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700)),
              Spacer(),
              Icon(Icons.settings_outlined, color: Colors.white),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFFBF8F2),
              border: Border.all(color: AppColors.honeyDark, width: 3),
            ),
            child: Center(
              child: Text(
                user == null ? '🌿' : _initials(name),
                style: TextStyle(
                  fontSize: user == null ? 36 : 28,
                  color: AppColors.evergreen,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(name,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(email,
              style: const TextStyle(color: AppColors.sageLight, fontSize: 13)),
        ],
      ),
    );
  }
}

class _StatsRow extends StatefulWidget {
  const _StatsRow();

  @override
  State<_StatsRow> createState() => _StatsRowState();
}

class _StatsRowState extends State<_StatsRow> {
  static const _stats = [
    ('Orders', 47),
    ('Plants', 12),
    ('Trees', 3),
    ('Saved', 2840),
  ];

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
          children: List.generate(_stats.length, (i) {
            final (label, value) = _stats[i];
            return Expanded(
              child: Column(
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: value.toDouble()),
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.easeOutCubic,
                    builder: (_, v, __) => Text(
                      label == 'Saved' ? '₹${v.toInt()}' : '${v.toInt()}',
                      style: TextStyle(
                        color: p.honey,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(label,
                      style: TextStyle(color: p.inkSoft, fontSize: 11, fontWeight: FontWeight.w600)),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _GreenPointsCard extends StatelessWidget {
  const _GreenPointsCard();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    const points = 2450;
    const nextRewardAt = 3000;
    const progress = points / nextRewardAt;
    return Squircle(
      radius: AppDimensions.radiusCard,
      color: p.surface,
      border: Border.all(color: p.honey, width: 1.5),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('🌟', style: TextStyle(fontSize: 24, color: p.honey)),
                const SizedBox(width: 8),
                Text('Green Points',
                    style: TextStyle(
                        color: p.ink, fontWeight: FontWeight.w700)),
                const Spacer(),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: points.toDouble()),
                  duration: const Duration(milliseconds: 1200),
                  builder: (_, v, __) => Text(
                    '${v.toInt()}',
                    style: TextStyle(
                      color: p.honey,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: p.surfaceAlt,
                valueColor: AlwaysStoppedAnimation(p.honey),
              ),
            ),
            const SizedBox(height: 8),
            Text('${nextRewardAt - points} pts to next reward',
                style: TextStyle(color: p.inkSoft, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.label);
  final String label;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 6),
      child: Text(label.toUpperCase(),
          style: TextStyle(
            color: context.palette.inkMuted,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          )),
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
    this.danger = false,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Widget? trailing;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final color = danger ? p.clay : p.ink;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Text(label,
                  style: TextStyle(
                      color: color, fontSize: 15, fontWeight: FontWeight.w600)),
            ),
            if (trailing != null)
              trailing!
            else
              Icon(Icons.chevron_right_rounded, color: p.inkMuted),
          ],
        ),
      ),
    );
  }
}

class _ThemeToggleTile extends StatelessWidget {
  const _ThemeToggleTile();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (context, mode) {
        final isDark = mode == ThemeMode.dark;
        return InkWell(
          onTap: () => context.read<ThemeCubit>().toggle(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (c, a) => RotationTransition(turns: a, child: c),
                  child: Icon(
                    isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                    key: ValueKey(isDark),
                    color: isDark ? p.honey : p.terracotta,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(isDark ? 'Dark theme' : 'Light theme',
                      style: TextStyle(
                          color: p.ink, fontSize: 15, fontWeight: FontWeight.w600)),
                ),
                Switch(
                  value: isDark,
                  activeThumbColor: p.honey,
                  onChanged: (_) => context.read<ThemeCubit>().toggle(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
