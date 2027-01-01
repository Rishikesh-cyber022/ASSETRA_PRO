import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/volunteer_profile.dart';

/// Modern volunteer directory card highlighting neighborhood, preferred
/// schedule, skills, live availability toggle, and contact actions.
class VolunteerCard extends StatelessWidget {
  const VolunteerCard({
    super.key,
    required this.profile,
    required this.canManage,
    required this.onJoinActivity,
    this.onToggleAvailability,
    this.onRemove,
  });

  final VolunteerProfile profile;
  final bool canManage;
  final VoidCallback onJoinActivity;
  final VoidCallback? onToggleAvailability;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final brand = context.assetraColors;
    final availableColor = profile.isAvailableNow
        ? AssetraPalette.forestPrimary
        : AssetraPalette.sage;

    return Container(
      decoration: BoxDecoration(
        color: brand.cardSurface,
        borderRadius: AppRadius.lgBorder,
        border: Border.all(color: brand.cardBorder),
        boxShadow: AssetraShadows.softCard(isDark: brand.isDark),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.card),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 23,
                  backgroundColor: AssetraPalette.forestPrimary,
                  child: Text(
                    profile.name.isEmpty
                        ? 'V'
                        : profile.name[0].toUpperCase(),
                    style: const TextStyle(
                      color: AssetraPalette.goldBright,
                      fontWeight: FontWeight.w800,
                      fontSize: 17,
                    ),
                  ),
                ),
                AppSpacing.hMd,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${profile.neighborhood} · ${profile.availability}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: brand.mutedText),
                      ),
                    ],
                  ),
                ),
                AppSpacing.hSm,
                StatusBadge(
                  label: profile.isAvailableNow ? 'Available' : 'Busy',
                  icon: profile.isAvailableNow
                      ? Icons.check_circle_rounded
                      : Icons.pause_circle_rounded,
                  color: availableColor,
                ),
              ],
            ),
            AppSpacing.vMd,
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final skill in profile.skills)
                  StatusBadge(
                    label: skill,
                    color: AssetraPalette.gold,
                  ),
                if (profile.activitiesCompleted > 0)
                  StatusBadge(
                    label: '${profile.activitiesCompleted} drives completed',
                    icon: Icons.emoji_events_outlined,
                    color: AssetraPalette.forestMid,
                  ),
              ],
            ),
            AppSpacing.vMd,
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: 9,
              ),
              decoration: BoxDecoration(
                color: brand.subtleSurface,
                borderRadius: AppRadius.smBorder,
                border: Border.all(color: brand.cardBorder),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.contact_phone_outlined,
                    size: 16,
                    color: brand.accentGreen,
                  ),
                  AppSpacing.hSm,
                  Expanded(
                    child: Text(
                      profile.contactInfo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
            AppSpacing.vMd,
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: onJoinActivity,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 38),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  icon: const Icon(Icons.event_available_rounded, size: 16),
                  label: const Text('Join Activity'),
                ),
                if (canManage && onToggleAvailability != null)
                  FilledButton.tonalIcon(
                    onPressed: onToggleAvailability,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 38),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    icon: Icon(
                      profile.isAvailableNow
                          ? Icons.pause_circle_outline_rounded
                          : Icons.play_circle_outline_rounded,
                      size: 16,
                    ),
                    label: Text(
                      profile.isAvailableNow ? 'Set Busy' : 'Set Available',
                    ),
                  ),
                if (canManage && onRemove != null)
                  IconButton(
                    tooltip: 'Remove volunteer profile',
                    onPressed: onRemove,
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: AssetraPalette.dangerCrimson,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
