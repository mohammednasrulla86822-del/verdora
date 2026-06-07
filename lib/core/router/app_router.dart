import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/ai_doctor/presentation/pages/ai_doctor_page.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/auth/presentation/cubit/onboarding_cubit.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/onboarding_page.dart';
import '../../features/auth/presentation/pages/signup_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/cart/presentation/pages/cart_page.dart';
import '../../features/checkout/presentation/pages/checkout_page.dart';
import '../../features/community/presentation/pages/community_page.dart';
import '../../features/farmer_marketplace/presentation/pages/farmer_detail_page.dart';
import '../../features/farmer_marketplace/presentation/pages/farmer_marketplace_page.dart';
import '../../features/garden_planner/presentation/pages/garden_planner_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/shop/domain/product.dart';
import '../../features/shop/presentation/pages/shop_page.dart';
import '../../features/subscriptions/presentation/pages/subscriptions_page.dart';
import '../../features/tracking/presentation/pages/tracking_page.dart';
import '../../features/tree_adoption/presentation/pages/tree_adoption_page.dart';
import '../../features/wishlist/presentation/pages/wishlist_page.dart';
import '../di/injection.dart';
import 'main_shell.dart';

GoRouter buildRouter() {
  final auth = sl<AuthCubit>();
  final onboarding = sl<OnboardingCubit>();

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: _Listenable([auth.stream, onboarding.stream]),
    redirect: (context, state) {
      final loc = state.matchedLocation;

      // Allow the splash to handle its own intro & routing.
      if (loc == '/splash') return null;

      final authed = auth.state.isAuthenticated;
      final seenOnboarding = onboarding.state;
      final atAuth = loc == '/login' || loc == '/signup';
      final atOnboarding = loc == '/onboarding';

      if (!seenOnboarding && !atOnboarding && !atAuth) {
        return '/onboarding';
      }
      if (seenOnboarding && !authed && !atAuth) {
        return '/login';
      }
      if (authed && (atAuth || atOnboarding)) {
        return '/';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashPage()),
      GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingPage()),
      GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
      GoRoute(path: '/signup', builder: (_, __) => const SignupPage()),
      ShellRoute(
        builder: (context, state, child) =>
            MainShell(location: state.matchedLocation, child: child),
        routes: [
          GoRoute(
            path: '/',
            pageBuilder: (_, __) => const NoTransitionPage(child: HomePage()),
          ),
          GoRoute(
            path: '/shop',
            pageBuilder: (_, __) => const NoTransitionPage(child: ShopPage()),
          ),
          GoRoute(
            path: '/shop/:category',
            pageBuilder: (_, state) {
              final key = state.pathParameters['category'] ?? 'vegetables';
              return NoTransitionPage(
                child: ShopPage(category: ProductCategory.fromKey(key)),
              );
            },
          ),
          GoRoute(
            path: '/cart',
            pageBuilder: (_, __) => const NoTransitionPage(child: CartPage()),
          ),
          GoRoute(
            path: '/tracking',
            pageBuilder: (_, __) =>
                const NoTransitionPage(child: TrackingPage()),
          ),
          GoRoute(
            path: '/profile',
            pageBuilder: (_, __) =>
                const NoTransitionPage(child: ProfilePage()),
          ),
        ],
      ),
      GoRoute(path: '/checkout', builder: (_, __) => const CheckoutPage()),
      GoRoute(
          path: '/features/ai-doctor',
          builder: (_, __) => const AIDoctorPage()),
      GoRoute(
          path: '/features/garden-planner',
          builder: (_, __) => const GardenPlannerPage()),
      GoRoute(
          path: '/features/tree-adoption',
          builder: (_, __) => const TreeAdoptionPage()),
      GoRoute(
          path: '/features/subscriptions',
          builder: (_, __) => const SubscriptionsPage()),
      GoRoute(
          path: '/features/community',
          builder: (_, __) => const CommunityPage()),
      GoRoute(
          path: '/farmer-marketplace',
          builder: (_, __) => const FarmerMarketplacePage()),
      GoRoute(
          path: '/notifications',
          builder: (_, __) => const NotificationsPage()),
      GoRoute(
          path: '/wishlist',
          builder: (_, __) => const WishlistPage()),
      GoRoute(
        path: '/farmer/:id',
        builder: (_, state) =>
            FarmerDetailPage(farmerId: state.pathParameters['id']!),
      ),
    ],
  );
}

/// Bridges multiple bloc streams into one [Listenable] so GoRouter
/// re-evaluates `redirect` whenever auth or onboarding state changes.
class _Listenable extends ChangeNotifier {
  _Listenable(List<Stream<dynamic>> streams) {
    for (final s in streams) {
      _subs.add(s.listen((_) => notifyListeners()));
    }
  }
  final List<dynamic> _subs = [];

  @override
  void dispose() {
    for (final sub in _subs) {
      sub.cancel();
    }
    super.dispose();
  }
}
