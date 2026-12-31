import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'features/activities/presentation/providers/activity_provider.dart';
import 'features/assets/presentation/providers/asset_provider.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/learning/presentation/providers/calculator_history_provider.dart';
import 'features/needs/presentation/providers/need_provider.dart';
import 'features/notifications/presentation/providers/notification_provider.dart';
import 'features/volunteers/presentation/providers/volunteer_provider.dart';
import 'routes/app_router.dart';
import 'services/core_providers.dart';

/// Compatibility alias preserving the template entrypoint symbol.
typedef RainWaterApp = AssetraApp;

/// Root Assetra application wrapped in Riverpod `ProviderScope` with full
/// initialization for Firebase, connectivity sync, auth, assets, and modules.
class AssetraApp extends StatelessWidget {
  const AssetraApp({
    super.key,
    this.initialLocation = '/splash',
    this.splashDuration = const Duration(milliseconds: 1650),
    this.listenConnectivity = true,
    this.providerOverrides = const [],
  });

  final String initialLocation;
  final Duration splashDuration;
  final bool listenConnectivity;
  final List<Override> providerOverrides;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: providerOverrides,
      child: _AssetraBootstrap(
        initialLocation: initialLocation,
        splashDuration: splashDuration,
        listenConnectivity: listenConnectivity,
      ),
    );
  }
}

class _AssetraBootstrap extends ConsumerStatefulWidget {
  const _AssetraBootstrap({
    required this.initialLocation,
    required this.splashDuration,
    required this.listenConnectivity,
  });

  final String initialLocation;
  final Duration splashDuration;
  final bool listenConnectivity;

  @override
  ConsumerState<_AssetraBootstrap> createState() => _AssetraBootstrapState();
}

class _AssetraBootstrapState extends ConsumerState<_AssetraBootstrap> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = createAppRouter(
      initialLocation: widget.initialLocation,
      splashDuration: widget.splashDuration,
    );
    Future.microtask(_bootstrapServices);
  }

  Future<void> _bootstrapServices() async {
    await ref.read(firebaseServiceProvider).initializeSafely();
    await Future.wait([
      ref.read(themeModeProvider.notifier).initialize(),
      ref
          .read(connectivitySyncProvider.notifier)
          .initialize(listenToPlatform: widget.listenConnectivity),
      ref.read(authControllerProvider.notifier).initialize(),
      ref.read(notificationControllerProvider.notifier).initialize(),
      ref.read(assetControllerProvider.notifier).initialize(),
      ref.read(needControllerProvider.notifier).initialize(),
      ref.read(volunteerControllerProvider.notifier).initialize(),
      ref.read(activityControllerProvider.notifier).initialize(),
      ref.read(calculatorHistoryProvider.notifier).initialize(),
    ]);
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: AppConstants.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routerConfig: _router,
    );
  }
}
