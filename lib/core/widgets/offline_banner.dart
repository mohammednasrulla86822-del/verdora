import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../constants/app_colors.dart';
import '../constants/app_dimensions.dart';
import '../constants/app_strings.dart';
import '../motion/springs.dart';
import '../network/connectivity_cubit.dart';
import 'squircle.dart';

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ConnectivityCubit, bool>(
      builder: (context, online) {
        final p = context.palette;
        return AnimatedSwitcher(
          duration: Springs.medium,
          transitionBuilder: (child, anim) => SizeTransition(
            sizeFactor: anim,
            child: FadeTransition(opacity: anim, child: child),
          ),
          child: online
              ? const SizedBox(key: ValueKey('online'), height: 0)
              : Padding(
                  key: const ValueKey('offline'),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Squircle(
                    radius: AppDimensions.radiusPill,
                    color: p.surfaceAlt,
                    border: Border.all(color: p.border),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      child: Row(
                        children: [
                          Icon(Icons.cloud_off_rounded, size: 16, color: p.inkSoft),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              AppStrings.offlineBanner,
                              style: TextStyle(
                                color: p.inkSoft,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
        );
      },
    );
  }
}
