import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../config/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/shipment_provider.dart';
import '../../providers/data_providers.dart';
import '../../models/shipment.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/status_badge.dart';
import '../common/profile_screen.dart';
import '../common/notifications_screen.dart';
import 'shipment_detail_screen.dart';
import 'delivery_history_screen.dart';

/// Driver Dashboard — main screen for driver role
class DriverDashboard extends ConsumerStatefulWidget {
  const DriverDashboard({super.key});

  @override
  ConsumerState<DriverDashboard> createState() => _DriverDashboardState();
}

class _DriverDashboardState extends ConsumerState<DriverDashboard> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(shipmentProvider.notifier).loadAll();
      ref.read(notificationProvider.notifier).load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          _DriverHome(),
          _ShipmentListTab(),
          DeliveryHistoryScreen(),
          NotificationsScreen(),
          ProfileScreen(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(
            top: BorderSide(color: AppColors.border, width: 0.5),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.textMuted,
          type: BottomNavigationBarType.fixed,
          selectedFontSize: 10,
          unselectedFontSize: 10,
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_rounded),
              label: 'Dashboard',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.local_shipping_rounded),
              label: 'Shipments',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.history_rounded),
              label: 'History',
            ),
            BottomNavigationBarItem(
              icon: Consumer(
                builder: (context, ref, _) {
                  final notifState = ref.watch(notificationProvider);
                  final unread = notifState.unreadCount;
                  return Badge(
                    isLabelVisible: unread > 0,
                    label: Text('$unread',
                        style: const TextStyle(fontSize: 9)),
                    child: const Icon(Icons.notifications_rounded),
                  );
                },
              ),
              label: 'Alerts',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

/// Driver Home — dashboard with shipment stats + quick filter
class _DriverHome extends ConsumerStatefulWidget {
  const _DriverHome();

  @override
  ConsumerState<_DriverHome> createState() => _DriverHomeState();
}

class _DriverHomeState extends ConsumerState<_DriverHome> {
  String _filter = 'today'; // 'today', 'this_week', 'pending', 'all'

  bool _isToday(DateTime? date) {
    if (date == null) return false;
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month && date.day == now.day;
  }

  bool _isThisWeek(DateTime? date) {
    if (date == null) return false;
    final now = DateTime.now();
    // Check if it's within the next 7 days, including today
    final difference = date.difference(DateTime(now.year, now.month, now.day)).inDays;
    return difference >= 0 && difference <= 7;
  }

  List<Shipment> _applyFilter(List<Shipment> shipments) {
    switch (_filter) {
      case 'today':
        return shipments.where((s) => _isToday(s.eta ?? s.createdAt)).toList();
      case 'this_week':
        return shipments.where((s) => _isThisWeek(s.eta ?? s.createdAt)).toList();
      case 'pending':
        return shipments
            .where((s) => s.status == ShipmentStatus.pending)
            .toList();
      case 'all':
      default:
        return shipments;
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final shipState = ref.watch(shipmentProvider);
    final user = authState.user;

    final myShipments = user != null
        ? shipState.forDriver(user.id)
        : shipState.shipments;

    final todayList = myShipments.where((s) => _isToday(s.eta ?? s.createdAt)).toList();
    final thisWeekList = myShipments.where((s) => _isThisWeek(s.eta ?? s.createdAt)).toList();
    final pending =
        myShipments.where((s) => s.status == ShipmentStatus.pending).toList();
    final filtered = _applyFilter(myShipments);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello, ${user?.firstName ?? 'Driver'} 🚛',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const Text(
              'DRIVER',
              style: TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded,
                color: AppColors.textSecondary),
            onPressed: () {
              ref.read(shipmentProvider.notifier).loadAll();
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(shipmentProvider.notifier).loadAll();
        },
        color: AppColors.primary,
        child: shipState.isLoading && myShipments.isEmpty
            ? const ShimmerLoading(itemCount: 4)
            : SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Status Cards ──
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.3,
                      children: [
                        StatCard(
                          icon: Icons.today_rounded,
                          label: 'Today',
                          value: '${todayList.length}',
                          color: AppColors.info,
                        ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1),
                        StatCard(
                          icon: Icons.date_range_rounded,
                          label: 'This Week',
                          value: '${thisWeekList.length}',
                          color: AppColors.primary,
                        ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),
                        StatCard(
                          icon: Icons.pending_actions_rounded,
                          label: 'Pending',
                          value: '${pending.length}',
                          color: AppColors.pending,
                        ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1),
                        StatCard(
                          icon: Icons.assignment_rounded,
                          label: 'Total',
                          value: '${myShipments.length}',
                          color: AppColors.accent,
                        ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // ── Quick Filter ──
                    SizedBox(
                      height: 36,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          _FilterChip(
                            label: 'Today',
                            count: todayList.length,
                            isSelected: _filter == 'today',
                            onTap: () =>
                                setState(() => _filter = 'today'),
                          ),
                          const SizedBox(width: 8),
                          _FilterChip(
                            label: 'This Week',
                            count: thisWeekList.length,
                            isSelected: _filter == 'this_week',
                            onTap: () =>
                                setState(() => _filter = 'this_week'),
                          ),
                          const SizedBox(width: 8),
                          _FilterChip(
                            label: 'Pending',
                            count: pending.length,
                            isSelected: _filter == 'pending',
                            onTap: () =>
                                setState(() => _filter = 'pending'),
                          ),
                          const SizedBox(width: 8),
                          _FilterChip(
                            label: 'All',
                            count: myShipments.length,
                            isSelected: _filter == 'all',
                            onTap: () =>
                                setState(() => _filter = 'all'),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(delay: 450.ms),

                    const SizedBox(height: 16),

                    // ── Filtered Deliveries Header ──
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _filter == 'today'
                              ? 'Deliveries Today'
                              : _filter == 'this_week'
                                  ? 'This Week\'s Deliveries'
                                  : _filter == 'pending'
                                      ? 'Pending Deliveries'
                                      : 'All Shipments',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          '${filtered.length} shipments',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ).animate().fadeIn(delay: 500.ms),
                    const SizedBox(height: 12),

                    if (filtered.isEmpty)
                      const EmptyStateWidget(
                        icon: Icons.local_shipping_outlined,
                        title: 'No shipments found',
                        subtitle: 'Try a different filter or pull to refresh',
                      )
                    else
                      ...filtered.asMap().entries.map((entry) {
                        final i = entry.key;
                        final shipment = entry.value;
                        return _ShipmentCard(
                          shipment: shipment,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ShipmentDetailScreen(
                                    shipmentId: shipment.id),
                              ),
                            );
                          },
                        )
                            .animate()
                            .fadeIn(delay: (550 + i * 80).ms)
                            .slideX(begin: 0.04);
                      }),
                  ],
                ),
              ),
      ),
    );
  }
}

/// Quick Filter Chip
class _FilterChip extends StatelessWidget {
  final String label;
  final int count;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary
              : AppColors.primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : AppColors.primary.withValues(alpha: 0.2),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : AppColors.primary,
              ),
            ),
            const SizedBox(width: 4),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.25)
                    : AppColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? Colors.white : AppColors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shipment list tab with status filter tabs
class _ShipmentListTab extends ConsumerStatefulWidget {
  const _ShipmentListTab();

  @override
  ConsumerState<_ShipmentListTab> createState() => _ShipmentListTabState();
}

class _ShipmentListTabState extends ConsumerState<_ShipmentListTab>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  bool _isToday(DateTime? date) {
    if (date == null) return false;
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month && date.day == now.day;
  }

  bool _isThisWeek(DateTime? date) {
    if (date == null) return false;
    final now = DateTime.now();
    final difference = date.difference(DateTime(now.year, now.month, now.day)).inDays;
    return difference >= 0 && difference <= 7;
  }

  List<Shipment> _filterByTab(List<Shipment> all, int tabIndex) {
    switch (tabIndex) {
      case 0:
        return all.where((s) => _isToday(s.eta ?? s.createdAt)).toList();
      case 1:
        return all.where((s) => _isThisWeek(s.eta ?? s.createdAt)).toList();
      case 2:
        return all.where((s) => s.status == ShipmentStatus.pending).toList();
      case 3:
      default:
        return all;
    }
  }

  @override
  Widget build(BuildContext context) {
    final shipState = ref.watch(shipmentProvider);
    final authState = ref.watch(authProvider);
    final user = authState.user;

    final myShipments = user != null
        ? shipState.forDriver(user.id)
        : shipState.shipments;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('My Shipments'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () =>
                ref.read(shipmentProvider.notifier).loadAll(),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          indicatorWeight: 2.5,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          labelStyle:
              const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          tabs: const [
            Tab(text: 'Today'),
            Tab(text: 'This Week'),
            Tab(text: 'Pending'),
            Tab(text: 'All'),
          ],
        ),
      ),
      body: shipState.isLoading && myShipments.isEmpty
          ? const ShimmerLoading(itemCount: 5)
          : TabBarView(
              controller: _tabController,
              children: [0, 1, 2, 3].map((tabIdx) {
                final filtered = _filterByTab(myShipments, tabIdx);
                if (filtered.isEmpty) {
                  return const EmptyStateWidget(
                    icon: Icons.local_shipping_outlined,
                    title: 'No shipments',
                    subtitle: 'No shipments in this category',
                  );
                }
                return RefreshIndicator(
                  onRefresh: () =>
                      ref.read(shipmentProvider.notifier).loadAll(),
                  color: AppColors.primary,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final s = filtered[index];
                      return _ShipmentCard(
                        shipment: s,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ShipmentDetailScreen(
                                  shipmentId: s.id),
                            ),
                          );
                        },
                      );
                    },
                  ),
                );
              }).toList(),
            ),
    );
  }
}

/// Shipment card — used in both dashboard and list
class _ShipmentCard extends StatelessWidget {
  final Shipment shipment;
  final VoidCallback? onTap;

  const _ShipmentCard({required this.shipment, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border, width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: _statusColor(shipment.status)
                            .withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        _statusIcon(shipment.status),
                        color: _statusColor(shipment.status),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          shipment.shipmentCode,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${shipment.items.length} items',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                StatusBadge(status: shipment.status.value),
              ],
            ),
            if (shipment.eta != null) ...[
              const SizedBox(height: 10),
              const Divider(color: AppColors.border, height: 1),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(Icons.schedule,
                      size: 14, color: AppColors.textMuted),
                  const SizedBox(width: 6),
                  Text(
                    'ETA: ${_formatDate(shipment.eta!)}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  'View details',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.primary.withValues(alpha: 0.8),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(Icons.arrow_forward_ios_rounded,
                    size: 11,
                    color: AppColors.primary.withValues(alpha: 0.6)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _statusColor(ShipmentStatus status) {
    switch (status) {
      case ShipmentStatus.pending:
        return AppColors.pending;
      case ShipmentStatus.inTransit:
        return AppColors.inTransit;
      case ShipmentStatus.delivered:
        return AppColors.delivered;
      case ShipmentStatus.cancelled:
        return AppColors.cancelled;
    }
  }

  IconData _statusIcon(ShipmentStatus status) {
    switch (status) {
      case ShipmentStatus.pending:
        return Icons.pending_actions;
      case ShipmentStatus.inTransit:
        return Icons.local_shipping;
      case ShipmentStatus.delivered:
        return Icons.check_circle;
      case ShipmentStatus.cancelled:
        return Icons.cancel;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}
