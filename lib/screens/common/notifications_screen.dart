import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../config/app_theme.dart';
import '../../providers/data_providers.dart';
import '../../providers/auth_provider.dart';
import '../../models/notification_model.dart';
import '../../widgets/common_widgets.dart';
import '../staff/sales_order_detail_screen.dart';
import '../staff/staff_shipment_detail_screen.dart';
import '../driver/shipment_detail_screen.dart';

/// Enhanced Notifications screen — filter by type, swipe delete, tap to navigate
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  static const _tabs = ['All', 'Orders', 'Shipments', 'Inventory', 'System'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    Future.microtask(() {
      ref.read(notificationProvider.notifier).load();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<AppNotification> _filterByTab(
      List<AppNotification> all, int tabIndex) {
    switch (tabIndex) {
      case 1:
        return all
            .where((n) => n.type == NotificationType.orderStatus)
            .toList();
      case 2:
        return all
            .where((n) => n.type == NotificationType.shipmentStatus)
            .toList();
      case 3:
        return all
            .where((n) => n.type == NotificationType.inventoryAlert)
            .toList();
      case 4:
        return all
            .where((n) => n.type == NotificationType.system)
            .toList();
      default:
        return all;
    }
  }

  void _onTapNotification(AppNotification n) {
    // Mark as read
    if (!n.isRead) {
      ref.read(notificationProvider.notifier).markAsRead(n.id);
    }

    // Navigate to related entity
    if (n.relatedEntity != null) {
      final entity = n.relatedEntity!;
      final authState = ref.read(authProvider);
      final isDriver = authState.user?.role.value == 'driver';

      switch (entity.kind) {
        case 'SalesOrder':
          if (entity.id != null && !isDriver) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    SalesOrderDetailScreen(orderId: entity.id!),
              ),
            );
          }
          break;
        case 'Shipment':
          if (entity.id != null) {
            if (isDriver) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ShipmentDetailScreen(
                      shipmentId: entity.id!),
                ),
              );
            } else {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => StaffShipmentDetailScreen(
                      shipmentId: entity.id!),
                ),
              );
            }
          }
          break;
        default:
          break;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final notifState = ref.watch(notificationProvider);
    final socketService = ref.watch(socketServiceProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Row(
          children: [
            const Text('Notifications'),
            const SizedBox(width: 8),
            // Socket connection indicator
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: socketService.isConnected
                    ? AppColors.success
                    : AppColors.error,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
        elevation: 0,
        actions: [
          if (notifState.unreadCount > 0)
            TextButton(
              onPressed: () {
                ref
                    .read(notificationProvider.notifier)
                    .markAllAsRead();
              },
              child: const Text('Mark all read',
                  style: TextStyle(fontSize: 12)),
            ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () =>
                ref.read(notificationProvider.notifier).load(),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: AppColors.primary,
          indicatorWeight: 2.5,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          labelStyle: const TextStyle(
              fontSize: 12, fontWeight: FontWeight.w600),
          tabAlignment: TabAlignment.start,
          tabs: _tabs.asMap().entries.map((entry) {
            final tabIdx = entry.key;
            final label = entry.value;
            final count = _filterByTab(
                    notifState.notifications, tabIdx)
                .length;
            return Tab(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _tabIcon(tabIdx),
                    size: 14,
                  ),
                  const SizedBox(width: 4),
                  Text(label),
                  if (count > 0) ...[
                    const SizedBox(width: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(
                        color:
                            AppColors.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '$count',
                        style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary),
                      ),
                    ),
                  ],
                ],
              ),
            );
          }).toList(),
        ),
      ),
      body: notifState.isLoading && notifState.notifications.isEmpty
          ? const ShimmerLoading(itemCount: 5)
          : TabBarView(
              controller: _tabController,
              children:
                  _tabs.asMap().entries.map((entry) {
                final tabIdx = entry.key;
                final filtered = _filterByTab(
                    notifState.notifications, tabIdx);
                return _buildNotificationList(filtered);
              }).toList(),
            ),
    );
  }

  Widget _buildNotificationList(List<AppNotification> notifications) {
    if (notifications.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.notifications_none,
        title: 'No notifications',
        subtitle: 'You\'re all caught up!',
      );
    }

    return RefreshIndicator(
      onRefresh: () =>
          ref.read(notificationProvider.notifier).load(),
      color: AppColors.primary,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: notifications.length,
        itemBuilder: (context, index) {
          final n = notifications[index];
          return Dismissible(
            key: Key(n.id),
            direction: DismissDirection.endToStart,
            onDismissed: (_) {
              ref
                  .read(notificationProvider.notifier)
                  .deleteNotification(n.id);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Notification deleted'),
                  duration: Duration(seconds: 1),
                ),
              );
            },
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.delete_outline,
                  color: AppColors.error, size: 22),
            ),
            child: _NotificationTile(
              notification: n,
              onTap: () => _onTapNotification(n),
            )
                .animate()
                .fadeIn(delay: (40 * index).ms)
                .slideX(begin: 0.03),
          );
        },
      ),
    );
  }

  IconData _tabIcon(int tabIdx) {
    switch (tabIdx) {
      case 1:
        return Icons.receipt_long;
      case 2:
        return Icons.local_shipping;
      case 3:
        return Icons.warning_amber;
      case 4:
        return Icons.info_outline;
      default:
        return Icons.notifications;
    }
  }
}

class _NotificationTile extends StatelessWidget {
  final AppNotification notification;
  final VoidCallback? onTap;

  const _NotificationTile({required this.notification, this.onTap});

  @override
  Widget build(BuildContext context) {
    final config = _typeConfig(notification.type);
    final hasNavTarget = notification.relatedEntity?.id != null;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: notification.isRead
              ? AppColors.surface
              : AppColors.primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: notification.isRead
                ? AppColors.border
                : AppColors.primary.withValues(alpha: 0.3),
            width: 0.5,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: config.color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(config.icon, color: config.color, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: notification.isRead
                                ? FontWeight.w500
                                : FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (!notification.isRead)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notification.message,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      if (notification.createdAt != null)
                        Text(
                          _timeAgo(notification.createdAt!),
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                      if (hasNavTarget)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'View',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.primary
                                    .withValues(alpha: 0.8),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 2),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 10,
                              color: AppColors.primary
                                  .withValues(alpha: 0.6),
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  _TypeConfig _typeConfig(NotificationType type) {
    switch (type) {
      case NotificationType.orderStatus:
        return _TypeConfig(Icons.receipt_long, AppColors.info);
      case NotificationType.shipmentStatus:
        return _TypeConfig(Icons.local_shipping, AppColors.accent);
      case NotificationType.inventoryAlert:
        return _TypeConfig(Icons.warning_amber, AppColors.warning);
      case NotificationType.system:
        return _TypeConfig(Icons.info_outline, AppColors.textSecondary);
    }
  }

  String _timeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${date.day}/${date.month}/${date.year}';
  }
}

class _TypeConfig {
  final IconData icon;
  final Color color;
  _TypeConfig(this.icon, this.color);
}
