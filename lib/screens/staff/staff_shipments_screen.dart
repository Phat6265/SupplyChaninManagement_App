import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../config/app_theme.dart';
import '../../models/shipment.dart';
import '../../providers/shipment_provider.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/status_badge.dart';
import 'staff_shipment_detail_screen.dart';
import 'create_shipment_screen.dart';

/// Staff Shipments Screen — list all shipments, filter by status, manage
class StaffShipmentsScreen extends ConsumerStatefulWidget {
  const StaffShipmentsScreen({super.key});

  @override
  ConsumerState<StaffShipmentsScreen> createState() =>
      _StaffShipmentsScreenState();
}

class _StaffShipmentsScreenState
    extends ConsumerState<StaffShipmentsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  static const _statusTabs = [
    'All',
    'Pending',
    'In Transit',
    'Delivered',
    'Cancelled',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _statusTabs.length, vsync: this);
    // Load shipments on init
    Future.microtask(() {
      ref.read(shipmentProvider.notifier).loadAll();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<Shipment> _filterByTab(List<Shipment> all, int tabIndex) {
    switch (tabIndex) {
      case 1:
        return all
            .where((s) => s.status == ShipmentStatus.pending)
            .toList();
      case 2:
        return all
            .where((s) => s.status == ShipmentStatus.inTransit)
            .toList();
      case 3:
        return all
            .where((s) => s.status == ShipmentStatus.delivered)
            .toList();
      case 4:
        return all
            .where((s) => s.status == ShipmentStatus.cancelled)
            .toList();
      default:
        return all;
    }
  }

  @override
  Widget build(BuildContext context) {
    final shipState = ref.watch(shipmentProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Shipments'),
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
          isScrollable: true,
          indicatorColor: AppColors.primary,
          indicatorWeight: 2.5,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          labelStyle:
              const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          tabAlignment: TabAlignment.start,
          tabs: _statusTabs.map((t) {
            final count = _filterByTab(shipState.shipments,
                    _statusTabs.indexOf(t))
                .length;
            return Tab(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(t),
                  const SizedBox(width: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '$count',
                      style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
      body: shipState.isLoading && shipState.shipments.isEmpty
          ? const ShimmerLoading(itemCount: 5)
          : TabBarView(
              controller: _tabController,
              children: _statusTabs.asMap().entries.map((entry) {
                final tabIndex = entry.key;
                final filtered =
                    _filterByTab(shipState.shipments, tabIndex);
                return _buildShipmentList(filtered);
              }).toList(),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const CreateShipmentScreen(),
            ),
          ).then((_) => ref.read(shipmentProvider.notifier).loadAll());
        },
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('New Shipment',
            style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _buildShipmentList(List<Shipment> shipments) {
    if (shipments.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.local_shipping_outlined,
        title: 'No shipments found',
        subtitle: 'Create a new shipment or change filter',
      );
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(shipmentProvider.notifier).loadAll(),
      color: AppColors.primary,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: shipments.length,
        itemBuilder: (context, index) {
          final s = shipments[index];
          return _StaffShipmentCard(
            shipment: s,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      StaffShipmentDetailScreen(shipmentId: s.id),
                ),
              ).then((_) =>
                  ref.read(shipmentProvider.notifier).loadAll());
            },
          ).animate().fadeIn(delay: (50 * index).ms).slideX(begin: 0.03);
        },
      ),
    );
  }
}

/// Staff Shipment card — richer than driver's card
class _StaffShipmentCard extends StatelessWidget {
  final Shipment shipment;
  final VoidCallback? onTap;

  const _StaffShipmentCard({required this.shipment, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border, width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row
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
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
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

            const SizedBox(height: 10),
            const Divider(color: AppColors.border, height: 1),
            const SizedBox(height: 10),

            // Info row
            Row(
              children: [
                // Driver assigned?
                Expanded(
                  child: Row(
                    children: [
                      Icon(
                        shipment.driverId != null
                            ? Icons.person_rounded
                            : Icons.person_off_outlined,
                        size: 14,
                        color: shipment.driverId != null
                            ? AppColors.success
                            : AppColors.warning,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        shipment.driverId != null
                            ? 'Driver assigned'
                            : 'No driver',
                        style: TextStyle(
                          fontSize: 11,
                          color: shipment.driverId != null
                              ? AppColors.success
                              : AppColors.warning,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                // Date
                if (shipment.createdAt != null)
                  Text(
                    '${shipment.createdAt!.day}/${shipment.createdAt!.month}/${shipment.createdAt!.year}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
              ],
            ),

            // ETA
            if (shipment.eta != null) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.schedule_rounded,
                      size: 14, color: AppColors.textMuted),
                  const SizedBox(width: 4),
                  Text(
                    'ETA: ${shipment.eta!.day}/${shipment.eta!.month}/${shipment.eta!.year}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],

            // Tap indicator
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(Icons.arrow_forward_ios_rounded,
                    size: 12, color: AppColors.primary.withValues(alpha: 0.6)),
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
}
