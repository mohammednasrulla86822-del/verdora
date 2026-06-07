import 'dart:ui';

import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Frosted, blur-on-scroll sticky header used inside CustomScrollView.
class GlassSliverAppBar extends StatelessWidget {
  const GlassSliverAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.actions = const [],
    this.expandedHeight = 0,
    this.flexibleSpace,
    this.pinned = true,
    this.centerTitle = false,
  });

  final Widget title;
  final Widget? subtitle;
  final Widget? leading;
  final List<Widget> actions;
  final double expandedHeight;
  final Widget? flexibleSpace;
  final bool pinned;
  final bool centerTitle;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SliverAppBar(
      pinned: pinned,
      stretch: true,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: centerTitle,
      expandedHeight: expandedHeight > 0 ? expandedHeight : null,
      leading: leading,
      actions: actions,
      title: subtitle == null
          ? title
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [title, subtitle!],
            ),
      flexibleSpace: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            decoration: BoxDecoration(
              color: p.surface.withValues(alpha: 0.72),
              border: Border(bottom: BorderSide(color: p.border, width: 0.6)),
            ),
            child: flexibleSpace == null
                ? const SizedBox.expand()
                : FlexibleSpaceBar(
                    background: flexibleSpace,
                    collapseMode: CollapseMode.parallax,
                  ),
          ),
        ),
      ),
    );
  }
}
