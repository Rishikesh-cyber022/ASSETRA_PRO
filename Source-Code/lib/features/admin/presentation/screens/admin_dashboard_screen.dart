import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../activities/domain/entities/community_activity.dart';
import '../../../activities/presentation/providers/activity_provider.dart';
import '../../../assets/domain/entities/community_asset.dart';
import '../../../assets/presentation/providers/asset_provider.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../needs/domain/entities/community_need.dart';
import '../../../needs/presentation/providers/need_provider.dart';

/// Role-restricted Admin Dashboard to moderate users, assets, community requests,
/// and scheduled community activities.
class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  final _searchController = TextEditingController();
  int _tab = 0;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _confirmDelete({
    required String title,
    required String message,
    required Future<void> Function() onConfirmed,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: AppRadius.xlBorder),
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AssetraPalette.dangerCrimson,
              foregroundColor: AssetraPalette.surfaceWhite,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await onConfirmed();
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final currentUser = authState.user;

    if (currentUser == null || !currentUser.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Admin Dashboard')),
        body: const Padding(
          padding: EdgeInsets.all(20),
          child: Center(
            child: EmptyStateCard(
              icon: Icons.admin_panel_settings_outlined,
              title: 'Administrator Access Required',
              message:
                  'Only users with the Admin role can manage community accounts, moderate assets, and oversee system records.',
            ),
          ),
        ),
      );
    }

    final assets = ref.watch(assetControllerProvider).assets;
    final needs = ref.watch(needControllerProvider);
    final activities = ref.watch(activityControllerProvider);
    final query = _searchController.text.trim().toLowerCase();

    final filteredUsers = query.isEmpty
        ? authState.usersDirectory
        : authState.usersDirectory
            .where(
              (u) =>
                  u.name.toLowerCase().contains(query) ||
                  u.email.toLowerCase().contains(query) ||
                  u.role.label.toLowerCase().contains(query),
            )
            .toList();
    final filteredAssets = query.isEmpty
        ? assets
        : assets
            .where(
              (a) =>
                  a.name.toLowerCase().contains(query) ||
                  a.locationName.toLowerCase().contains(query) ||
                  a.category.label.toLowerCase().contains(query),
            )
            .toList();
    final filteredNeeds = query.isEmpty
        ? needs
        : needs
            .where(
              (n) =>
                  n.title.toLowerCase().contains(query) ||
                  n.locationName.toLowerCase().contains(query) ||
                  n.priority.label.toLowerCase().contains(query),
            )
            .toList();
    final filteredActivities = query.isEmpty
        ? activities
        : activities
            .where(
              (a) =>
                  a.title.toLowerCase().contains(query) ||
                  a.locationName.toLowerCase().contains(query) ||
                  a.category.toLowerCase().contains(query),
            )
            .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Control Centre'),
        actions: [
          IconButton(
            tooltip: 'Reports & Analytics',
            onPressed: () => context.push('/reports'),
            icon: const Icon(Icons.bar_chart_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _AdminStatPill(label: 'Users', value: '${authState.usersDirectory.length}'),
                _AdminStatPill(label: 'Assets', value: '${assets.length}'),
                _AdminStatPill(label: 'Needs', value: '${needs.length}'),
                _AdminStatPill(label: 'Activities', value: '${activities.length}'),
              ],
            ),
            const SizedBox(height: 14),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: _searchController,
              builder: (context, value, _) {
                return TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search users, assets, needs, or events...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: value.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear admin search',
                            onPressed: () =>
                                setState(() => _searchController.clear()),
                            icon: const Icon(Icons.close_rounded),
                          ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('Users')),
                ButtonSegment(value: 1, label: Text('Assets')),
                ButtonSegment(value: 2, label: Text('Needs')),
                ButtonSegment(value: 3, label: Text('Events')),
              ],
              selected: {_tab},
              onSelectionChanged: (sel) => setState(() => _tab = sel.first),
            ),
            const SizedBox(height: 16),
            switch (_tab) {
              0 => _buildUsersModeration(
                  filteredUsers,
                  currentUserId: currentUser.id,
                ),
              1 => _buildAssetsModeration(filteredAssets),
              2 => _buildNeedsModeration(filteredNeeds),
              _ => _buildActivitiesModeration(filteredActivities),
            },
          ],
        ),
      ),
    );
  }

  Widget _buildUsersModeration(
    List<AppUser> users, {
    required String currentUserId,
  }) {
    if (users.isEmpty) {
      return const EmptyStateCard(
        icon: Icons.people_outline_rounded,
        title: 'No registered user accounts',
        message: 'Registered users appear here once accounts are created.',
      );
    }
    final adminCount = users.where((u) => u.isAdmin).length;
    return Column(
      children: users.map((u) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Card(
            child: ListTile(
              title: Text(u.name, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${u.email} · ${u.role.label}'),
              trailing: DropdownButton<UserRole>(
                value: u.role,
                underline: const SizedBox.shrink(),
                items: UserRole.values
                    .map((r) => DropdownMenuItem(value: r, child: Text(r.label)))
                    .toList(),
                onChanged: (role) {
                  if (role == null) return;
                  if (u.isAdmin &&
                      role != UserRole.admin &&
                      adminCount <= 1 &&
                      u.id == currentUserId) {
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Cannot demote the last active Administrator.',
                          ),
                        ),
                      );
                    return;
                  }
                  ref.read(authControllerProvider.notifier).updateUserRole(u.id, role);
                },
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildAssetsModeration(List<CommunityAsset> assets) {
    if (assets.isEmpty) {
      return EmptyStateCard(
        icon: Icons.inventory_2_outlined,
        title: 'No assets to moderate',
        message: 'Community assets registered by residents will show here.',
        actionLabel: 'Register Asset',
        onAction: () => context.push('/assets/new'),
      );
    }
    return Column(
      children: assets.map((a) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Card(
            child: ListTile(
              title: Text(a.name, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${a.category.label} · ${a.availability.label}'),
              onTap: () => context.push('/assets/${a.id}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Edit asset',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => context.push('/assets/${a.id}/edit'),
                  ),
                  IconButton(
                    tooltip: 'Delete asset',
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: AssetraPalette.dangerCrimson,
                    ),
                    onPressed: () => _confirmDelete(
                      title: 'Delete Asset?',
                      message: 'Remove "${a.name}" permanently from the register?',
                      onConfirmed: () => ref
                          .read(assetControllerProvider.notifier)
                          .deleteAsset(a.id),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildNeedsModeration(List<CommunityNeed> needs) {
    if (needs.isEmpty) {
      return const EmptyStateCard(
        icon: Icons.support_agent_outlined,
        title: 'No community requests',
        message: 'Submitted resident requests will appear here for triage.',
      );
    }
    return Column(
      children: needs.map((n) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Card(
            child: ListTile(
              title: Text(n.title, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${n.locationName} · Priority: ${n.priority.label}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButton<NeedStatus>(
                    value: n.status,
                    underline: const SizedBox.shrink(),
                    items: NeedStatus.values
                        .map((s) => DropdownMenuItem(value: s, child: Text(s.label)))
                        .toList(),
                    onChanged: (status) {
                      if (status != null) {
                        ref
                            .read(needControllerProvider.notifier)
                            .updateStatus(n.id, status);
                      }
                    },
                  ),
                  IconButton(
                    tooltip: 'Delete need',
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: AssetraPalette.dangerCrimson,
                    ),
                    onPressed: () => _confirmDelete(
                      title: 'Delete Request?',
                      message: 'Remove "${n.title}" from Community Needs?',
                      onConfirmed: () => ref
                          .read(needControllerProvider.notifier)
                          .deleteNeed(n.id),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildActivitiesModeration(List<CommunityActivity> activities) {
    if (activities.isEmpty) {
      return const EmptyStateCard(
        icon: Icons.event_outlined,
        title: 'No scheduled activities',
        message: 'Community events created by organizers will show here.',
      );
    }
    return Column(
      children: activities.map((act) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Card(
            child: ListTile(
              title: Text(act.title, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${act.locationName} · ${act.participantIds.length} joined'),
              trailing: IconButton(
                tooltip: 'Delete activity',
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: AssetraPalette.dangerCrimson,
                ),
                onPressed: () => _confirmDelete(
                  title: 'Delete Activity?',
                  message: 'Remove "${act.title}" from scheduled community drives?',
                  onConfirmed: () => ref
                      .read(activityControllerProvider.notifier)
                      .deleteActivity(act.id),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _AdminStatPill extends StatelessWidget {
  const _AdminStatPill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final brand = context.assetraColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: brand.cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: brand.cardBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: brand.accentGreen,
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(width: 6),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
