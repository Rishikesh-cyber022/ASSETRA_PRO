import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../services/core_providers.dart';
import '../../../../widgets/assetra_app_header.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../notifications/presentation/providers/notification_provider.dart';

/// Persistent Material 3 navigation shell hosting the 5 primary community tabs
/// with the shared AssetraAppHeader containing the Assetra logo.
class MainShellScreen extends ConsumerWidget {
  const MainShellScreen({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  (String, String) _sectionMeta(int index) {
    return switch (index) {
      0 => ('Home', 'Community overview & quick actions'),
      1 => ('Assets', 'Community asset register'),
      2 => ('Map', 'Geotagged local resources'),
      3 => ('Community', 'Needs, volunteers, learning & reports'),
      _ => ('Profile', 'Role permissions & offline sync'),
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final syncState = ref.watch(connectivitySyncProvider);
    final unreadCount = ref.watch(notificationControllerProvider).unreadCount;
    final user = ref.watch(authControllerProvider).user;

    final (title, subtitle) = _sectionMeta(navigationShell.currentIndex);
    final header = AssetraAppHeader(
      sectionTitle: title,
      sectionSubtitle: subtitle,
      isOnline: syncState.isOnline,
      pendingSyncCount: syncState.pendingCount,
      unreadNotifications: unreadCount,
      roleLabel: user?.role.label ?? 'Guest',
      isDark: isDark,
      onToggleTheme: () => ref.read(themeModeProvider.notifier).toggle(context),
      onOpenNotifications: () => context.push('/notifications'),
      onOpenProfile: () => navigationShell.goBranch(4),
      onTapSync: () async {
        final count =
            await ref.read(connectivitySyncProvider.notifier).syncPendingChanges();
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              count > 0
                  ? 'Synchronized $count queued update(s)'
                  : (syncState.isOnline
                      ? 'All local changes are up to date'
                      : 'Offline mode: edits are cached safely'),
            ),
          ),
        );
      },
    );

    return Scaffold(
      body: Column(
        children: [
          if (!syncState.isOnline)
            Material(
              color: AssetraPalette.warningAmber.withValues(alpha: 0.16),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.cloud_off_rounded,
                        size: 16,
                        color: AssetraPalette.warningAmber,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Offline mode · ${syncState.pendingCount} pending change(s) queued',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          Expanded(
            child: _ShellHeaderScope(
              header: header,
              child: navigationShell,
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: isDark
                  ? AssetraPalette.darkBorder
                  : AssetraPalette.sageBorder,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: (idx) => navigationShell.goBranch(
            idx,
            initialLocation: idx == navigationShell.currentIndex,
          ),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.inventory_2_outlined),
              selectedIcon: Icon(Icons.inventory_2_rounded),
              label: 'Assets',
            ),
            NavigationDestination(
              icon: Icon(Icons.map_outlined),
              selectedIcon: Icon(Icons.map_rounded),
              label: 'Map',
            ),
            NavigationDestination(
              icon: Icon(Icons.grid_view_outlined),
              selectedIcon: Icon(Icons.grid_view_rounded),
              label: 'Community',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

/// Inherited helper supplying the shared `AssetraAppHeader` cleanly to shell tabs.
class _ShellHeaderScope extends InheritedWidget {
  const _ShellHeaderScope({required this.header, required super.child});

  final Widget header;

  static Widget? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_ShellHeaderScope>()?.header;
  }

  @override
  bool updateShouldNotify(covariant _ShellHeaderScope oldWidget) {
    return header != oldWidget.header;
  }
}

Widget? shellHeaderOf(BuildContext context) => _ShellHeaderScope.of(context);
