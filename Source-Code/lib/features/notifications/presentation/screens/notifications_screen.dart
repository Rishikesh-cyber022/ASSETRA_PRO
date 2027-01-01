import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/app_notification.dart';
import '../providers/notification_provider.dart';

/// In-app Notification Centre displaying real asset, request, and activity
/// alerts with type/unread filters, item dismissal, and FCM status.
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  NotificationType? _typeFilter;
  bool _onlyUnread = false;

  IconData _iconFor(NotificationType type) {
    return switch (type) {
      NotificationType.asset => Icons.inventory_2_rounded,
      NotificationType.need => Icons.support_agent_rounded,
      NotificationType.activity => Icons.event_available_rounded,
      NotificationType.system => Icons.notifications_active_rounded,
    };
  }

  Future<void> _confirmClearAll(NotificationController controller) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: AppRadius.xlBorder),
        title: const Text('Clear All Notifications?'),
        content: const Text(
          'Remove all alerts from your local Notification Centre history?',
        ),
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
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.clearAll();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(notificationControllerProvider);
    final controller = ref.read(notificationControllerProvider.notifier);
    final brand = context.assetraColors;

    final filtered = state.items.where((item) {
      if (_onlyUnread && item.isRead) return false;
      if (_typeFilter != null && item.type != _typeFilter) return false;
      return true;
    }).toList();

    final hasFilters = _onlyUnread || _typeFilter != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Centre'),
        actions: [
          if (state.unreadCount > 0)
            TextButton(
              onPressed: () async {
                await controller.markAllRead();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    const SnackBar(
                      content: Text('Marked all notifications as read'),
                    ),
                  );
              },
              child: const Text('Mark all read'),
            ),
          if (state.items.isNotEmpty)
            IconButton(
              tooltip: 'Clear notifications',
              onPressed: () => _confirmClearAll(controller),
              icon: const Icon(Icons.delete_sweep_rounded),
            ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      state.fcmEnabled
                          ? Icons.notifications_active_rounded
                          : Icons.notifications_paused_rounded,
                      color: state.fcmEnabled
                          ? brand.accentGreen
                          : AssetraPalette.gold,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            state.fcmEnabled
                                ? 'Firebase Cloud Messaging Active'
                                : 'Local Notification Stream Active',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            state.fcmEnabled
                                ? 'Subscribed to community_updates topic.'
                                : 'Push ready once Firebase config files are linked; local alerts update live.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (state.items.isNotEmpty) ...[
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text('Unread (${state.unreadCount})'),
                        selected: _onlyUnread,
                        onSelected: (v) => setState(() => _onlyUnread = v),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text('All (${state.items.length})'),
                        selected: _typeFilter == null,
                        showCheckmark: false,
                        onSelected: (_) => setState(() => _typeFilter = null),
                      ),
                    ),
                    ...NotificationType.values.map((type) {
                      final selected = _typeFilter == type;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          avatar: Icon(
                            _iconFor(type),
                            size: 15,
                            color: selected
                                ? AssetraPalette.surfaceWhite
                                : brand.accentGreen,
                          ),
                          label: Text(type.label),
                          selected: selected,
                          showCheckmark: false,
                          onSelected: (_) => setState(
                            () => _typeFilter = selected ? null : type,
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            if (filtered.isEmpty)
              EmptyStateCard(
                icon: hasFilters
                    ? Icons.filter_alt_off_rounded
                    : Icons.notifications_none_rounded,
                title: hasFilters
                    ? 'No matching notifications'
                    : 'No notifications yet',
                message: hasFilters
                    ? 'Adjust your unread or category filters to view older alerts.'
                    : 'Asset registrations, community needs, and activity updates will appear here automatically.',
                actionLabel: hasFilters ? 'Show All Alerts' : null,
                onAction: hasFilters
                    ? () => setState(() {
                          _onlyUnread = false;
                          _typeFilter = null;
                        })
                    : null,
              )
            else
              for (final item in filtered) ...[
                Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
                    leading: CircleAvatar(
                      backgroundColor: item.isRead
                          ? brand.subtleSurface
                          : brand.mintContainer,
                      child: Icon(
                        _iconFor(item.type),
                        color: item.isRead ? brand.mutedText : brand.accentGreen,
                      ),
                    ),
                    title: Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: TextStyle(
                              fontWeight:
                                  item.isRead ? FontWeight.w600 : FontWeight.w800,
                            ),
                          ),
                        ),
                        if (!item.isRead) ...[
                          const SizedBox(width: 6),
                          const StatusBadge(
                            label: 'New',
                            color: AssetraPalette.gold,
                          ),
                        ],
                      ],
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(item.body),
                        const SizedBox(height: 6),
                        Text(
                          '${item.type.label} · ${DateFormat.MMMd().add_jm().format(item.createdAt)}',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                    trailing: IconButton(
                      tooltip: 'Dismiss alert',
                      visualDensity: VisualDensity.compact,
                      onPressed: () => controller.removeNotification(item.id),
                      icon: Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: brand.mutedText,
                      ),
                    ),
                    onTap: () {
                      controller.markAsRead(item.id);
                      final route = item.targetRoute;
                      if (route != null) {
                        const shellRoutes = {
                          '/home',
                          '/assets',
                          '/community',
                          '/activities',
                          '/profile',
                        };
                        if (shellRoutes.contains(route)) {
                          context.go(route);
                        } else {
                          context.push(route);
                        }
                      }
                    },
                  ),
                ),
                const SizedBox(height: 10),
              ],
          ],
        ),
      ),
    );
  }
}
