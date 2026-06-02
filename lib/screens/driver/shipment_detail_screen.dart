import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../config/app_theme.dart';
import '../../providers/shipment_provider.dart';
import '../../models/shipment.dart';
import '../../widgets/common_widgets.dart';
import 'package:geolocator/geolocator.dart';

/// Enhanced Shipment detail screen — Driver view
/// Shows status timeline, customer info, product details, GPS, and actions
class ShipmentDetailScreen extends ConsumerStatefulWidget {
  final String shipmentId;
  const ShipmentDetailScreen({super.key, required this.shipmentId});

  @override
  ConsumerState<ShipmentDetailScreen> createState() =>
      _ShipmentDetailScreenState();
}

class _ShipmentDetailScreenState extends ConsumerState<ShipmentDetailScreen> {
  bool _updatingStatus = false;
  bool _updatingLocation = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(shipmentProvider.notifier).loadById(widget.shipmentId);
    });
  }

  Future<void> _updateStatus(ShipmentStatus newStatus) async {
    setState(() => _updatingStatus = true);
    try {
      await ref
          .read(shipmentProvider.notifier)
          .updateStatus(widget.shipmentId, newStatus);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Status updated to ${newStatus.displayName}'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _updatingStatus = false);
    }
  }

  Future<void> _sendLocation() async {
    setState(() => _updatingLocation = true);
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Location permission denied');
        }
      }
      if (permission == LocationPermission.deniedForever) {
        throw Exception('Location permission permanently denied');
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );

      await ref.read(shipmentProvider.notifier).updateLocation(
            widget.shipmentId,
            position.latitude,
            position.longitude,
          );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Location updated: ${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _updatingLocation = false);
    }
  }

  Future<void> _openMaps(double lat, double lng) async {
    final uri = Uri.parse(
        'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng&travelmode=driving');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final shipState = ref.watch(shipmentProvider);
    final shipment = shipState.selectedShipment;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text(shipment?.shipmentCode ?? 'Shipment'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref
                .read(shipmentProvider.notifier)
                .loadById(widget.shipmentId),
          ),
        ],
      ),
      body: shipState.isLoading && shipment == null
          ? const LoadingWidget(message: 'Loading shipment...')
          : shipment == null
              ? const ErrorStateWidget(message: 'Shipment not found')
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Status Header Card ──
                      _buildStatusHeader(shipment)
                          .animate()
                          .fadeIn()
                          .slideY(begin: 0.05),
                      const SizedBox(height: 20),

                      // ── Status Timeline ──
                      _buildSectionTitle('Delivery Progress'),
                      const SizedBox(height: 12),
                      _buildStatusTimeline(shipment.status),
                      const SizedBox(height: 20),

                      // ── Quick Actions (GPS + Maps) ──
                      if (shipment.isActive) ...[
                        _buildSectionTitle('Quick Actions'),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _QuickActionCard(
                                icon: Icons.my_location_rounded,
                                label: 'Send GPS',
                                color: AppColors.info,
                                isLoading: _updatingLocation,
                                onTap: _sendLocation,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _QuickActionCard(
                                icon: Icons.navigation_rounded,
                                label: 'Navigate',
                                color: AppColors.accent,
                                onTap: shipment.hasLocation
                                    ? () => _openMaps(
                                        shipment.latitude!,
                                        shipment.longitude!)
                                    : null,
                              ),
                            ),
                          ],
                        ).animate().fadeIn(delay: 100.ms),
                        const SizedBox(height: 20),
                      ],

                      // ── Location Info ──
                      if (shipment.hasLocation) ...[
                        _buildSectionTitle('Last Known Location'),
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: AppColors.border, width: 0.5),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: AppColors.accent
                                      .withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                    Icons.location_on_rounded,
                                    color: AppColors.accent,
                                    size: 20),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Lat: ${shipment.latitude!.toStringAsFixed(6)}',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      'Lng: ${shipment.longitude!.toStringAsFixed(6)}',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (shipment.isActive)
                                IconButton(
                                  onPressed: () => _openMaps(
                                      shipment.latitude!,
                                      shipment.longitude!),
                                  icon: const Icon(
                                      Icons.open_in_new_rounded,
                                      color: AppColors.primary,
                                      size: 18),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],

                      // ── Shipment Info ──
                      _buildSectionTitle('Shipment Info'),
                      const SizedBox(height: 12),
                      _buildInfoCard([
                        _InfoItem(
                          icon: Icons.warehouse_outlined,
                          label: 'Origin Warehouse',
                          value: _truncateId(
                              shipment.originWarehouseId),
                        ),
                        if (shipment.destinationWarehouseId != null)
                          _InfoItem(
                            icon: Icons.warehouse_rounded,
                            label: 'Destination',
                            value: _truncateId(
                                shipment.destinationWarehouseId!),
                          ),
                        if (shipment.eta != null)
                          _InfoItem(
                            icon: Icons.schedule_rounded,
                            label: 'ETA',
                            value:
                                '${shipment.eta!.day}/${shipment.eta!.month}/${shipment.eta!.year}',
                          ),
                        if (shipment.createdAt != null)
                          _InfoItem(
                            icon: Icons.calendar_today_outlined,
                            label: 'Created',
                            value:
                                '${shipment.createdAt!.day}/${shipment.createdAt!.month}/${shipment.createdAt!.year}',
                          ),
                      ]),

                      const SizedBox(height: 20),

                      // ── Items List ──
                      _buildSectionTitle(
                          'Items (${shipment.items.length})'),
                      const SizedBox(height: 12),
                      ...shipment.items.asMap().entries.map((entry) {
                        final i = entry.key;
                        final item = entry.value;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: AppColors.border, width: 0.5),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: AppColors.primary
                                      .withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Center(
                                  child: Text(
                                    '${i + 1}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primary,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Product: ${_truncateId(item.productId)}',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.primary
                                      .withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '× ${item.quantity}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                            .animate()
                            .fadeIn(delay: (100 * i).ms)
                            .slideX(begin: 0.03);
                      }),

                      const SizedBox(height: 28),

                      // ── Main Action Buttons ──
                      if (shipment.isActive) ...[
                        if (shipment.status == ShipmentStatus.pending)
                          _buildMainActionButton(
                            label: 'Start Delivery',
                            icon: Icons.local_shipping_rounded,
                            color: AppColors.inTransit,
                            onPressed: _updatingStatus
                                ? null
                                : () => _updateStatus(
                                    ShipmentStatus.inTransit),
                          ),
                        if (shipment.status == ShipmentStatus.inTransit)
                          _buildMainActionButton(
                            label: 'Mark as Delivered',
                            icon: Icons.check_circle_rounded,
                            color: AppColors.delivered,
                            onPressed: _updatingStatus
                                ? null
                                : () => _updateStatus(
                                    ShipmentStatus.delivered),
                          ),
                      ],

                      // ── Completed / Cancelled Banner ──
                      if (!shipment.isActive) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: (shipment.status ==
                                        ShipmentStatus.delivered
                                    ? AppColors.success
                                    : AppColors.error)
                                .withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: (shipment.status ==
                                          ShipmentStatus.delivered
                                      ? AppColors.success
                                      : AppColors.error)
                                  .withValues(alpha: 0.2),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                shipment.status ==
                                        ShipmentStatus.delivered
                                    ? Icons.check_circle_rounded
                                    : Icons.cancel_rounded,
                                color: shipment.status ==
                                        ShipmentStatus.delivered
                                    ? AppColors.success
                                    : AppColors.error,
                                size: 24,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      shipment.status ==
                                              ShipmentStatus.delivered
                                          ? 'Delivery Completed ✅'
                                          : 'Shipment Cancelled',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: shipment.status ==
                                                ShipmentStatus.delivered
                                            ? AppColors.success
                                            : AppColors.error,
                                      ),
                                    ),
                                    if (shipment.updatedAt != null)
                                      Text(
                                        '${shipment.updatedAt!.day}/${shipment.updatedAt!.month}/${shipment.updatedAt!.year}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
    );
  }

  Widget _buildStatusHeader(Shipment shipment) {
    final color = _statusColor(shipment.status);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: 0.15),
            color.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(_statusIcon(shipment.status),
                size: 28, color: color),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  shipment.shipmentCode,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    shipment.status.displayName,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${shipment.items.length} items',
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusTimeline(ShipmentStatus current) {
    const statuses = [
      ('pending', Icons.hourglass_empty_rounded, 'Pending'),
      ('in_transit', Icons.local_shipping_rounded, 'In Transit'),
      ('delivered', Icons.check_circle_rounded, 'Delivered'),
    ];

    final currentIdx = statuses.indexWhere((s) => s.$1 == current.value);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Row(
        children: statuses.asMap().entries.map((entry) {
          final i = entry.key;
          final (status, icon, label) = entry.value;
          final isCompleted = i <= currentIdx;
          final isCurrent = i == currentIdx;
          final color = current == ShipmentStatus.cancelled
              ? AppColors.cancelled
              : isCompleted
                  ? AppColors.success
                  : AppColors.textMuted;

          return Expanded(
            child: Column(
              children: [
                // Connector line + circle
                Stack(
                  alignment: Alignment.center,
                  children: [
                    // Line
                    if (i > 0)
                      Positioned(
                        left: 0,
                        right: 20,
                        child: Container(
                          height: 2,
                          color: isCompleted
                              ? AppColors.success.withValues(alpha: 0.5)
                              : AppColors.border,
                        ),
                      ),
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: color
                            .withValues(alpha: isCurrent ? 0.22 : 0.08),
                        shape: BoxShape.circle,
                        border: isCurrent
                            ? Border.all(color: color, width: 2.5)
                            : null,
                        boxShadow: isCurrent
                            ? [
                                BoxShadow(
                                  color: color.withValues(alpha: 0.25),
                                  blurRadius: 8,
                                  spreadRadius: 1,
                                ),
                              ]
                            : null,
                      ),
                      child: Icon(icon, size: 20, color: color),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight:
                        isCurrent ? FontWeight.w700 : FontWeight.w500,
                    color: color,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildInfoCard(List<_InfoItem> items) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        children: items.asMap().entries.map((entry) {
          final i = entry.key;
          final item = entry.value;
          return Column(
            children: [
              if (i > 0)
                const Divider(color: AppColors.border, height: 16),
              Row(
                children: [
                  Icon(item.icon, size: 18, color: AppColors.textMuted),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.label,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                        Text(
                          item.value,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMainActionButton({
    required String label,
    required IconData icon,
    required Color color,
    VoidCallback? onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: _updatingStatus
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white),
              )
            : Icon(icon, size: 22, color: Colors.white),
        label: Text(
          label,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 2,
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
    );
  }

  String _truncateId(String id) {
    if (id.length > 16) return '${id.substring(0, 16)}...';
    return id;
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

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool isLoading;
  final VoidCallback? onTap;

  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.color,
    this.isLoading = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            isLoading
                ? SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: color),
                  )
                : Icon(icon, color: color, size: 24),
            const SizedBox(height: 6),
            Text(
              isLoading ? 'Sending...' : label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoItem {
  final IconData icon;
  final String label;
  final String value;

  const _InfoItem({
    required this.icon,
    required this.label,
    required this.value,
  });
}
