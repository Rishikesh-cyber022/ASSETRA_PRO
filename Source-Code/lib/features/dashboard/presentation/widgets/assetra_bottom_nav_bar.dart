import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../activities/presentation/providers/activity_provider.dart';

/// Polished Material 3 bottom navigation bar for Assetra's five primary
/// sections: Home, Assets, Community, Activities, and Profile.
class AssetraBottomNavBar extends ConsumerWidget {
  const AssetraBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onDestinationSelected,
  });

  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activities = ref.watch(activityControllerProvider);
    final upcomingCount = activities.where((a) => !a.isCompleted).length;
    final brand = context.assetraColors;
    final isDark = brand.isDark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AssetraPalette.darkSurface : AssetraPalette.surfaceWhite,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.xl),
        ),
        border: Border(top: BorderSide(color: brand.cardBorder)),
        boxShadow: AssetraShadows.softCard(isDark: isDark),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.xl),
        ),
        child: NavigationBar(
          selectedIndex: currentIndex,
          onDestinationSelected: onDestinationSelected,
          animationDuration: const Duration(milliseconds: 280),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: [
            const NavigationDestination(
              icon: _AnimatedNavIcon(
                icon: Icons.home_outlined,
                selected: false,
              ),
              selectedIcon: _AnimatedNavIcon(
                icon: Icons.home_rounded,
                selected: true,
              ),
              label: 'Home',
              tooltip: 'Home dashboard',
            ),
            const NavigationDestination(
              icon: _AnimatedNavIcon(
                icon: Icons.inventory_2_outlined,
                selected: false,
              ),
              selectedIcon: _AnimatedNavIcon(
                icon: Icons.inventory_2_rounded,
                selected: true,
              ),
              label: 'Assets',
              tooltip: 'Community asset register',
            ),
            const NavigationDestination(
              icon: _AnimatedNavIcon(
                icon: Icons.groups_2_outlined,
                selected: false,
              ),
              selectedIcon: _AnimatedNavIcon(
                icon: Icons.groups_2_rounded,
                selected: true,
              ),
              label: 'Community',
              tooltip: 'Needs, map, volunteers, learning & reports',
            ),
            NavigationDestination(
              icon: _AnimatedNavIcon(
                icon: Icons.event_available_outlined,
                selected: false,
                badgeCount: upcomingCount,
              ),
              selectedIcon: _AnimatedNavIcon(
                icon: Icons.event_available_rounded,
                selected: true,
                badgeCount: upcomingCount,
              ),
              label: 'Activities',
              tooltip: 'Community activity tracker',
            ),
            const NavigationDestination(
              icon: _AnimatedNavIcon(
                icon: Icons.account_circle_outlined,
                selected: false,
              ),
              selectedIcon: _AnimatedNavIcon(
                icon: Icons.account_circle_rounded,
                selected: true,
              ),
              label: 'Profile',
              tooltip: 'Profile, role & sync settings',
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedNavIcon extends StatelessWidget {
  const _AnimatedNavIcon({
    required this.icon,
    required this.selected,
    this.badgeCount = 0,
  });

  final IconData icon;
  final bool selected;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final glyph = AnimatedScale(
      scale: selected ? 1.08 : 1.0,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutBack,
      child: Icon(icon),
    );

    if (badgeCount <= 0) return glyph;

    return Badge.count(
      count: badgeCount,
      backgroundColor: AssetraPalette.gold,
      textColor: AssetraPalette.forestDeep,
      child: glyph,
    );
  }
}
