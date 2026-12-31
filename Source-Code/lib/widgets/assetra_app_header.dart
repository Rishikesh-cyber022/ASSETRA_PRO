import 'package:flutter/material.dart';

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
    final colors = Theme.of(context).colorScheme;
    final borderColor = isDark ? AssetraPalette.darkBorder : AssetraPalette.sageBorder;
    final cardBg = isDark ? AssetraPalette.darkCard : AssetraPalette.surfaceWhite;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: AssetraPalette.forestDeep.withValues(alpha: isDark ? 0.22 : 0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          const AssetraLogo(size: 38),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text(
                      'Assetra',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.2,
                          ),
                    ),
                    const SizedBox(width: 7),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AssetraPalette.gold.withValues(alpha: 0.22)
                              : AssetraPalette.goldSoft,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: AssetraPalette.gold.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Text(
                          sectionTitle,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: isDark
                                    ? AssetraPalette.goldBright
                                    : AssetraPalette.forestDeep,
                              ),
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
                        color: colors.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          InkWell(
            onTap: onTapSync,
            borderRadius: BorderRadius.circular(999),
            child: Tooltip(
              message: isOnline
                  ? (pendingSyncCount > 0
                      ? 'Online · Tap to sync $pendingSyncCount pending'
                      : 'Online · Local cache synced')
                  : 'Offline mode · $pendingSyncCount queued',
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: isOnline
                      ? (isDark ? AssetraPalette.darkSurface : AssetraPalette.mint)
                      : AssetraPalette.warningAmber.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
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
                          ? (isDark
                              ? const Color(0xFF6DD3A4)
                              : AssetraPalette.forestPrimary)
                          : AssetraPalette.warningAmber,
                    ),
                    if (pendingSyncCount > 0) ...[
                      const SizedBox(width: 4),
                      Text(
                        '$pendingSyncCount',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: isDark
                              ? AssetraPalette.goldBright
                              : AssetraPalette.forestDeep,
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
            padding: const EdgeInsets.all(6),
            constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
            icon: Badge(
              isLabelVisible: unreadNotifications > 0,
              label: Text('$unreadNotifications'),
              backgroundColor: AssetraPalette.gold,
              textColor: AssetraPalette.forestDeep,
              child: const Icon(Icons.notifications_outlined, size: 21),
            ),
          ),
          IconButton(
            tooltip: isDark ? 'Switch to Light mode' : 'Switch to Dark mode',
            onPressed: onToggleTheme,
            padding: const EdgeInsets.all(6),
            constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              size: 20,
            ),
          ),
          const SizedBox(width: 2),
          InkWell(
            onTap: onOpenProfile,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: AssetraPalette.forestPrimary,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.person_rounded,
                    size: 16,
                    color: AssetraPalette.goldBright,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    roleLabel,
                    style: const TextStyle(
                      color: AssetraPalette.surfaceWhite,
                      fontWeight: FontWeight.w700,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
