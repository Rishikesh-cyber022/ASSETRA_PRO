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
      StatefulShellRoute(
        builder: (context, state, navigationShell) =>
            MainShellScreen(navigationShell: navigationShell),
        navigatorContainerBuilder: (context, navigationShell, children) =>
            _AnimatedShellBranchContainer(
          currentIndex: navigationShell.currentIndex,
          children: children,
        ),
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
                path: '/community',
                builder: (context, _) =>
                    CommunityHubScreen(header: shellHeaderOf(context)),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/activities',
                builder: (context, _) =>
                    ActivitiesScreen(header: shellHeaderOf(context)),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, _) =>
                    ProfileScreen(header: shellHeaderOf(context)),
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
        path: '/map',
        builder: (_, _) => const CommunityMapScreen(),
      ),
      GoRoute(
        path: '/volunteers',
        builder: (_, _) => const VolunteersScreen(),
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

/// Preserves stateful bottom-navigation branch Navigators while applying a
/// smooth fade and subtle directional slide between active sections.
class _AnimatedShellBranchContainer extends StatefulWidget {
  const _AnimatedShellBranchContainer({
    required this.currentIndex,
    required this.children,
  });

  final int currentIndex;
  final List<Widget> children;

  @override
  State<_AnimatedShellBranchContainer> createState() =>
      _AnimatedShellBranchContainerState();
}

class _AnimatedShellBranchContainerState
    extends State<_AnimatedShellBranchContainer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late int _previousIndex;
  int _direction = 1;

  @override
  void initState() {
    super.initState();
    _previousIndex = widget.currentIndex;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
      value: 1.0,
    );
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() => _previousIndex = widget.currentIndex);
      }
    });
  }

  @override
  void didUpdateWidget(covariant _AnimatedShellBranchContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentIndex != oldWidget.currentIndex) {
      _previousIndex = oldWidget.currentIndex;
      _direction = widget.currentIndex > oldWidget.currentIndex ? 1 : -1;
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = Curves.easeOutCubic.transform(_controller.value);
        final transitioning =
            _controller.isAnimating && _previousIndex != widget.currentIndex;

        return Stack(
          fit: StackFit.expand,
          children: [
            for (var i = 0; i < widget.children.length; i++)
              _buildBranch(
                index: i,
                child: widget.children[i],
                t: t,
                transitioning: transitioning,
              ),
          ],
        );
      },
    );
  }

  Widget _buildBranch({
    required int index,
    required Widget child,
    required double t,
    required bool transitioning,
  }) {
    final isCurrent = index == widget.currentIndex;
    final isOutgoing = transitioning && index == _previousIndex;
    final isVisible = isCurrent || isOutgoing;

    final double opacity;
    final Offset offset;
    if (!transitioning) {
      opacity = isCurrent ? 1.0 : 0.0;
      offset = Offset.zero;
    } else if (isCurrent) {
      opacity = t;
      offset = Offset(_direction * 0.035 * (1.0 - t), 0);
    } else if (isOutgoing) {
      opacity = 1.0 - t;
      offset = Offset(-_direction * 0.02 * t, 0);
    } else {
      opacity = 0.0;
      offset = Offset.zero;
    }

    return Offstage(
      offstage: !isVisible,
      child: TickerMode(
        enabled: isCurrent,
        child: IgnorePointer(
          ignoring: !isCurrent,
          child: FractionalTranslation(
            translation: offset,
            child: Opacity(
              opacity: opacity.clamp(0.0, 1.0),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
