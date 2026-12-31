import 'package:flutter/material.dart';

import '../core/theme/app_spacing.dart';
import '../core/theme/app_theme.dart';
import 'assetra_logo.dart';

/// Consistent Assetra top bar applying the AssetraLogo across main screens,
/// paired with connectivity/sync indicator, unread notifications badge,
/// light/dark toggle, and user role/profile navigation.
class AssetraAppHeader extends StatelessWidget {
  const AssetraAppHeader({
    super.key,
    required this.sectionTitle,
    required this.sectionSubtitle,
    required this.isOnline,
    required this.pendingSyncCount,
    required this.unreadNotifications,
    required this.roleLabel,
    required this.isDark,
    required this.onToggleTheme,
    required this.onOpenNotifications,
    required this.onOpenProfile,
    this.onTapSync,
  });

  final String sectionTitle;
  final String sectionSubtitle;
  final bool isOnline;
  final int pendingSyncCount;
  final int unreadNotifications;
  final String roleLabel;
  final bool isDark;
  final VoidCallback onToggleTheme;
  final VoidCallback onOpenNotifications;
  final VoidCallback onOpenProfile;
  final VoidCallback? onTapSync;

  @override
  Widget build(BuildContext context) {
    final brand = context.assetraColors;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: brand.cardSurface,
        borderRadius: AppRadius.lgBorder,
        border: Border.all(color: brand.cardBorder),
        boxShadow: AssetraShadows.softCard(isDark: brand.isDark),
      ),
      child: Row(
        children: [
          const AssetraLogo(size: 36),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Assetra',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.2,
                          ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: brand.goldContainer,
                        borderRadius: AppRadius.pillBorder,
                        border: Border.all(
                          color: AssetraPalette.gold.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Text(
                        sectionTitle,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: brand.onGoldContainer,
                            ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  sectionSubtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: brand.mutedText,
                      ),
                ),
              ],
            ),
          ),
          AppSpacing.hXs,
          InkWell(
            onTap: onTapSync,
            borderRadius: AppRadius.pillBorder,
            child: Tooltip(
              message: isOnline
                  ? (pendingSyncCount > 0
                      ? 'Online · Tap to sync $pendingSyncCount pending'
                      : 'Online · Local cache synced')
                  : 'Offline mode · $pendingSyncCount queued',
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: isOnline
                      ? brand.mintContainer
                      : AssetraPalette.warningAmber.withValues(alpha: 0.16),
                  borderRadius: AppRadius.pillBorder,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isOnline
                          ? (pendingSyncCount > 0
                              ? Icons.sync_rounded
                              : Icons.cloud_done_rounded)
                          : Icons.cloud_off_rounded,
                      size: 15,
                      color: isOnline
                          ? brand.accentGreen
                          : AssetraPalette.warningAmber,
                    ),
                    if (pendingSyncCount > 0) ...[
                      const SizedBox(width: AppSpacing.xxs),
                      Text(
                        '$pendingSyncCount',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: brand.onGoldContainer,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Notifications',
            onPressed: onOpenNotifications,
            padding: const EdgeInsets.all(AppSpacing.xs),
            constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
            icon: Badge(
              isLabelVisible: unreadNotifications > 0,
              label: Text(
                unreadNotifications > 99 ? '99+' : '$unreadNotifications',
              ),
              backgroundColor: AssetraPalette.gold,
              textColor: AssetraPalette.forestDeep,
              child: const Icon(Icons.notifications_outlined, size: 21),
            ),
          ),
          IconButton(
            tooltip: isDark ? 'Switch to Light mode' : 'Switch to Dark mode',
            onPressed: onToggleTheme,
            padding: const EdgeInsets.all(AppSpacing.xs),
            constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              size: 20,
            ),
          ),
          const SizedBox(width: 2),
          Tooltip(
            message: 'Open profile & sync settings ($roleLabel)',
            child: InkWell(
              onTap: onOpenProfile,
              borderRadius: AppRadius.mdBorder,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: AssetraPalette.forestPrimary,
                  borderRadius: AppRadius.mdBorder,
                  border: Border.all(
                    color: AssetraPalette.gold.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.person_rounded,
                      size: 16,
                      color: AssetraPalette.goldBright,
                    ),
                    const SizedBox(width: AppSpacing.xxs),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 74),
                      child: Text(
                        roleLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AssetraPalette.surfaceWhite,
                          fontWeight: FontWeight.w700,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
