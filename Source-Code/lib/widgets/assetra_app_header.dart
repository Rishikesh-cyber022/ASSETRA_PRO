import 'package:flutter/material.dart';

import '../models/user_session.dart';
import '../theme/app_theme.dart';
import 'assetra_logo.dart';

/// Consistent Assetra app header featuring the brand logo, page context,
/// theme toggle, and account controls (linking cleanly back to Login).
class AssetraAppHeader extends StatelessWidget {
  const AssetraAppHeader({
    super.key,
    required this.sectionTitle,
    required this.sectionSubtitle,
    required this.session,
    required this.isDark,
    required this.onToggleTheme,
    required this.onOpenLogin,
    required this.onSignOut,
  });

  final String sectionTitle;
  final String sectionSubtitle;
  final UserSession? session;
  final bool isDark;
  final VoidCallback onToggleTheme;
  final VoidCallback onOpenLogin;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final borderColor = isDark ? AssetraPalette.darkBorder : AssetraPalette.sageBorder;
    final cardBg = isDark ? AssetraPalette.darkCard : AssetraPalette.ivoryCard;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: AssetraPalette.forestDeep.withValues(alpha: isDark ? 0.25 : 0.05),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          const AssetraLogo(size: 40),
          const SizedBox(width: 12),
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
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AssetraPalette.gold.withValues(alpha: 0.20)
                            : AssetraPalette.goldSoft,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: AssetraPalette.gold.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Text(
                        sectionTitle,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? AssetraPalette.goldBright
                                  : AssetraPalette.forestDeep,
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
          const SizedBox(width: 8),
          IconButton.filledTonal(
            tooltip: isDark ? 'Switch to Ivory Light mode' : 'Switch to Forest Dark mode',
            onPressed: onToggleTheme,
            style: IconButton.styleFrom(
              backgroundColor: isDark
                  ? AssetraPalette.darkSurface
                  : AssetraPalette.sageMist,
              foregroundColor: isDark
                  ? AssetraPalette.goldBright
                  : AssetraPalette.forestPrimary,
            ),
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              size: 20,
            ),
          ),
          const SizedBox(width: 6),
          InkWell(
            onTap: () => _showAccountSheet(context),
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: isDark ? AssetraPalette.forestMid : AssetraPalette.forestPrimary,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    session?.isGuest == false
                        ? Icons.verified_user_rounded
                        : Icons.person_outline_rounded,
                    size: 17,
                    color: AssetraPalette.goldBright,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    session?.isGuest == false ? 'Account' : 'Sign in',
                    style: const TextStyle(
                      color: AssetraPalette.ivoryCard,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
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

  void _showAccountSheet(BuildContext context) {
    final activeSession = session;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Theme.of(context).cardTheme.color,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const AssetraLogo(size: 46),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            activeSession?.displayName ?? 'Guest Explorer',
                            style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          Text(
                            activeSession?.email ?? 'Offline local session',
                            style: Theme.of(sheetContext).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(sheetContext).colorScheme.onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                if (activeSession == null || activeSession.isGuest)
                  FilledButton.icon(
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      onOpenLogin();
                    },
                    icon: const Icon(Icons.login_rounded),
                    label: const Text('Go to Login Page'),
                  )
                else ...[
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      onOpenLogin();
                    },
                    icon: const Icon(Icons.switch_account_rounded),
                    label: const Text('Switch Account'),
                  ),
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      onSignOut();
                    },
                    icon: const Icon(Icons.logout_rounded),
                    label: const Text('Sign Out'),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
