import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/activities/presentation/screens/activities_screen.dart';
import '../features/admin/presentation/screens/admin_dashboard_screen.dart';
import '../features/assets/presentation/screens/asset_detail_screen.dart';
import '../features/assets/presentation/screens/asset_form_screen.dart';
import '../features/assets/presentation/screens/assets_list_screen.dart';
import '../features/auth/presentation/screens/forgot_password_screen.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/register_screen.dart';
import '../features/dashboard/presentation/screens/community_hub_screen.dart';
import '../features/dashboard/presentation/screens/main_dashboard_screen.dart';
import '../features/dashboard/presentation/screens/main_shell_screen.dart';
import '../features/learning/presentation/screens/learning_center_screen.dart';
import '../features/map/presentation/screens/community_map_screen.dart';
import '../features/needs/presentation/screens/needs_screen.dart';
import '../features/notifications/presentation/screens/notifications_screen.dart';
import '../features/profile/presentation/screens/profile_screen.dart';
import '../features/reports/presentation/screens/reports_screen.dart';
import '../features/splash_onboarding/presentation/screens/onboarding_screen.dart';
import '../features/splash_onboarding/presentation/screens/splash_screen.dart';
import '../features/volunteers/presentation/screens/volunteers_screen.dart';

CustomTransitionPage<void> _smoothAuthPage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: const Duration(milliseconds: 280),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.04),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Builds the complete Assetra GoRouter navigation graph.
GoRouter createAppRouter({
  String initialLocation = '/splash',
  Duration splashDuration = const Duration(milliseconds: 1650),
}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: '/splash',
        builder: (_, _) => SplashScreen(duration: splashDuration),
      ),
      GoRoute(
        path: '/onboarding',
        pageBuilder: (_, state) =>
            _smoothAuthPage(state, const OnboardingScreen()),
      ),
      GoRoute(
        path: '/login',
        pageBuilder: (_, state) => _smoothAuthPage(state, const LoginScreen()),
      ),
      GoRoute(
        path: '/register',
        pageBuilder: (_, state) =>
            _smoothAuthPage(state, const RegisterScreen()),
      ),
      GoRoute(
        path: '/forgot-password',
        pageBuilder: (_, state) =>
            _smoothAuthPage(state, const ForgotPasswordScreen()),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShellScreen(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, _) =>
                    MainDashboardScreen(header: shellHeaderOf(context)),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/assets',
                builder: (context, _) =>
                    AssetsListScreen(header: shellHeaderOf(context)),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/map',
                builder: (context, _) =>
                    CommunityMapScreen(header: shellHeaderOf(context)),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/community',
                builder: (context, _) =>
                    CommunityHubScreen(header: shellHeaderOf(context)),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (_, _) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/assets/new',
        builder: (_, _) => const AssetFormScreen(),
      ),
      GoRoute(
        path: '/assets/:id',
        builder: (_, state) =>
            AssetDetailScreen(assetId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: '/assets/:id/edit',
        builder: (_, state) =>
            AssetFormScreen(assetId: state.pathParameters['id']),
      ),
      GoRoute(
        path: '/needs',
        builder: (_, _) => const NeedsScreen(),
      ),
      GoRoute(
        path: '/volunteers',
        builder: (_, _) => const VolunteersScreen(),
      ),
      GoRoute(
        path: '/activities',
        builder: (_, _) => const ActivitiesScreen(),
      ),
      GoRoute(
        path: '/learning',
        builder: (_, state) {
          final seg = int.tryParse(state.uri.queryParameters['tab'] ?? '0') ?? 0;
          return LearningCenterScreen(initialSegment: seg.clamp(0, 2));
        },
      ),
      GoRoute(
        path: '/notifications',
        builder: (_, _) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/reports',
        builder: (_, _) => const ReportsScreen(),
      ),
      GoRoute(
        path: '/admin',
        builder: (_, _) => const AdminDashboardScreen(),
      ),
    ],
  );
}
