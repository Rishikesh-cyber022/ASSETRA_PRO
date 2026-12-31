import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/app_notification.dart';
import '../providers/notification_provider.dart';

/// In-app Notification Centre displaying real asset, request, and activity
/// alerts along with Firebase Cloud Messaging readiness status.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  IconData _iconFor(NotificationType type) {
    return switch (type) {
      NotificationType.asset => Icons.inventory_2_rounded,
      NotificationType.need => Icons.support_agent_rounded,
      NotificationType.activity => Icons.event_available_rounded,
      NotificationType.system => Icons.notifications_active_rounded,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notificationControllerProvider);
    final controller = ref.read(notificationControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Centre'),
        actions: [
          if (state.unreadCount > 0)
            TextButton(
              onPressed: controller.markAllRead,
              child: const Text('Mark all read'),
            ),
          if (state.items.isNotEmpty)
            IconButton(
              tooltip: 'Clear notifications',
              onPressed: controller.clearAll,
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
                          ? AssetraPalette.forestPrimary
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
            const SizedBox(height: 14),
            if (state.items.isEmpty)
              const EmptyStateCard(
                icon: Icons.notifications_none_rounded,
                title: 'No notifications yet',
                message:
                    'Asset registrations, community needs, and activity updates will appear here automatically.',
              )
            else
              for (final item in state.items) ...[
                Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(14),
                    leading: CircleAvatar(
                      backgroundColor: item.isRead
                          ? Theme.of(context).colorScheme.surfaceContainer
                          : AssetraPalette.mint,
                      child: Icon(
                        _iconFor(item.type),
                        color: item.isRead
                            ? AssetraPalette.sage
                            : AssetraPalette.forestPrimary,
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
                        if (!item.isRead)
                          const StatusBadge(
                            label: 'New',
                            color: AssetraPalette.gold,
                          ),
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
