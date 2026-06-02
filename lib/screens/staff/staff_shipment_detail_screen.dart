import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../config/app_theme.dart';
import '../../models/shipment.dart';
import '../../providers/shipment_provider.dart';
import '../../services/shipment_service.dart';
import '../../widgets/status_badge.dart';

/// Staff Shipment Detail Screen — view, assign driver, update status, delete
class StaffShipmentDetailScreen extends ConsumerStatefulWidget {
  final String shipmentId;
  const StaffShipmentDetailScreen({super.key, required this.shipmentId});

  @override
  ConsumerState<StaffShipmentDetailScreen> createState() =>
      _StaffShipmentDetailScreenState();
}

class _StaffShipmentDetailScreenState
    extends ConsumerState<StaffShipmentDetailScreen> {
  final _shipmentService = ShipmentService();
  bool _isLoading = true;
  bool _isUpdating = false;
  Shipment? _shipment;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadShipment();
  }

  Future<void> _loadShipment() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final s = await _shipmentService.getById(widget.shipmentId);
      if (mounted) setState(() => _shipment = s);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _updateStatus(ShipmentStatus newStatus) async {
    setState(() => _isUpdating = true);
    try {
      final s = await _shipmentService.updateStatus(
          widget.shipmentId, newStatus);
      setState(() => _shipment = s);
      ref.read(shipmentProvider.notifier).loadAll();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Status updated to ${newStatus.displayName}'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Error: $e'),
              backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }

  Future<void> _assignDriver() async {
    final driverIdController = TextEditingController();
    final driverId = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Assign Driver',
            style: TextStyle(color: AppColors.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Enter the Driver\'s user ID to assign them to this shipment.',
              style: TextStyle(
                  color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: driverIdController,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: const InputDecoration(
                hintText: 'Driver ID',
                filled: true,
                fillColor: AppColors.background,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final id = driverIdController.text.trim();
              if (id.isNotEmpty) {
                Navigator.pop(ctx, id);
              }
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary),
            child: const Text('Assign',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (driverId != null && driverId.isNotEmpty) {
      setState(() => _isUpdating = true);
      try {
        final s = await _shipmentService.assignDriver(
            widget.shipmentId, driverId);
        setState(() => _shipment = s);
        ref.read(shipmentProvider.notifier).loadAll();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Driver assigned successfully'),
              backgroundColor: AppColors.success,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text('Error: $e'),
                backgroundColor: AppColors.error),
          );
        }
      } finally {
        if (mounted) setState(() => _isUpdating = false);
      }
    }
  }

  Future<void> _cancelShipment() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Cancel Shipment',
            style: TextStyle(color: AppColors.textPrimary)),
        content: const Text(
            'Are you sure you want to cancel this shipment?',
            style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Cancel Shipment',
                style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await _updateStatus(ShipmentStatus.cancelled);
    }
  }

  Future<void> _deleteShipment() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Delete Shipment',
            style: TextStyle(color: AppColors.textPrimary)),
        content: const Text(
            'This will permanently delete this shipment. Are you sure?',
            style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete',
                style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      setState(() => _isUpdating = true);
      try {
        await _shipmentService.deleteShipment(widget.shipmentId);
        ref.read(shipmentProvider.notifier).loadAll();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Shipment deleted'),
              backgroundColor: AppColors.success,
            ),
          );
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text('Error: $e'),
                backgroundColor: AppColors.error),
          );
          setState(() => _isUpdating = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Shipment Details'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadShipment,
          ),
          if (_shipment != null &&
              _shipment!.status == ShipmentStatus.pending)
            IconButton(
              icon: const Icon(Icons.delete_outline,
                  color: AppColors.error),
              onPressed: _deleteShipment,
            ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary))
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline,
                          size: 48, color: AppColors.error),
                      const SizedBox(height: 12),
                      const Text('Failed to load shipment',
                          style: TextStyle(
                              color: AppColors.textSecondary)),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: _loadShipment,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : _buildContent(_shipment!),
    );
  }

  Widget _buildContent(Shipment shipment) {
    final isPending = shipment.status == ShipmentStatus.pending;
    final isInTransit = shipment.status == ShipmentStatus.inTransit;
    final isCancelled = shipment.status == ShipmentStatus.cancelled;
    final isDelivered = shipment.status == ShipmentStatus.delivered;
    final isActive = isPending || isInTransit;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header Card ──
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  _statusColor(shipment.status).withValues(alpha: 0.12),
                  _statusColor(shipment.status).withValues(alpha: 0.04),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: _statusColor(shipment.status)
                      .withValues(alpha: 0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      shipment.shipmentCode,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    StatusBadge(
                        status: shipment.status.value, fontSize: 13),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${shipment.items.length} items',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
                if (shipment.createdAt != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Created: ${shipment.createdAt!.day}/${shipment.createdAt!.month}/${shipment.createdAt!.year}',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textMuted),
                  ),
                ],
              ],
            ),
          ).animate().fadeIn().slideY(begin: 0.05),

          const SizedBox(height: 20),

          // ── Status Timeline ──
          _buildSectionTitle('Status Timeline'),
          const SizedBox(height: 12),
          _buildStatusTimeline(shipment.status),

          const SizedBox(height: 20),

          // ── Driver Assignment ──
          _buildSectionTitle('Driver'),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border, width: 0.5),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: (shipment.driverId != null
                            ? AppColors.success
                            : AppColors.warning)
                        .withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    shipment.driverId != null
                        ? Icons.person_rounded
                        : Icons.person_off_outlined,
                    color: shipment.driverId != null
                        ? AppColors.success
                        : AppColors.warning,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        shipment.driverId != null
                            ? 'Driver: ${shipment.driverId!.length > 12 ? '${shipment.driverId!.substring(0, 12)}...' : shipment.driverId}'
                            : 'No driver assigned',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (shipment.driverId == null)
                        const Text(
                          'Assign a driver to start delivery',
                          style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary),
                        ),
                    ],
                  ),
                ),
                if (isActive)
                  TextButton(
                    onPressed: _isUpdating ? null : _assignDriver,
                    child: Text(
                      shipment.driverId != null
                          ? 'Reassign'
                          : 'Assign',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // ── Location ──
          if (shipment.hasLocation) ...[
            _buildSectionTitle('Last Known Location'),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border, width: 0.5),
              ),
              child: Row(
                children: [
                  const Icon(Icons.location_on_outlined,
                      color: AppColors.accent, size: 20),
                  const SizedBox(width: 10),
                  Text(
                    'Lat: ${shipment.latitude!.toStringAsFixed(4)}, '
                    'Lng: ${shipment.longitude!.toStringAsFixed(4)}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],

          // ── ETA ──
          if (shipment.eta != null) ...[
            _buildSectionTitle('ETA'),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border, width: 0.5),
              ),
              child: Row(
                children: [
                  const Icon(Icons.schedule_rounded,
                      color: AppColors.info, size: 20),
                  const SizedBox(width: 10),
                  Text(
                    '${shipment.eta!.day}/${shipment.eta!.month}/${shipment.eta!.year}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],

          // ── Items ──
          _buildSectionTitle('Items (${shipment.items.length})'),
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
                border: Border.all(color: AppColors.border, width: 0.5),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.inTransit.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        '${i + 1}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.inTransit,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Product: ${item.productId.length > 16 ? '${item.productId.substring(0, 16)}...' : item.productId}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          'Quantity: ${item.quantity}',
                          style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: (80 * i).ms);
          }),

          const SizedBox(height: 24),

          // ── Action Buttons ──
          if (isActive) ...[
            // Advance status
            if (isPending)
              _buildActionButton(
                label: 'Start Transit',
                icon: Icons.local_shipping_rounded,
                color: AppColors.inTransit,
                onPressed: _isUpdating
                    ? null
                    : () =>
                        _updateStatus(ShipmentStatus.inTransit),
              ),
            if (isInTransit)
              _buildActionButton(
                label: 'Mark as Delivered',
                icon: Icons.check_circle_outline_rounded,
                color: AppColors.delivered,
                onPressed: _isUpdating
                    ? null
                    : () =>
                        _updateStatus(ShipmentStatus.delivered),
              ),
            const SizedBox(height: 10),
            // Cancel
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: _isUpdating ? null : _cancelShipment,
                icon: const Icon(Icons.cancel_outlined,
                    color: AppColors.error, size: 18),
                label: const Text('Cancel Shipment',
                    style: TextStyle(color: AppColors.error)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(
                      color: AppColors.error, width: 0.5),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ],

          if (isCancelled || isDelivered) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: (isDelivered ? AppColors.success : AppColors.error)
                    .withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color:
                      (isDelivered ? AppColors.success : AppColors.error)
                          .withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isDelivered
                        ? Icons.check_circle_rounded
                        : Icons.cancel_rounded,
                    color: isDelivered
                        ? AppColors.success
                        : AppColors.error,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    isDelivered
                        ? 'This shipment has been delivered'
                        : 'This shipment has been cancelled',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isDelivered
                          ? AppColors.success
                          : AppColors.error,
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required Color color,
    VoidCallback? onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: _isUpdating
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white),
              )
            : Icon(icon, color: Colors.white),
        label: Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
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

  Widget _buildStatusTimeline(ShipmentStatus current) {
    const statuses = [
      ('pending', Icons.hourglass_empty_rounded),
      ('in_transit', Icons.local_shipping_rounded),
      ('delivered', Icons.check_circle_rounded),
    ];

    final currentIdx = statuses.indexWhere((s) => s.$1 == current.value);

    return Row(
      children: statuses.asMap().entries.map((entry) {
        final i = entry.key;
        final (status, icon) = entry.value;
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
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color:
                      color.withValues(alpha: isCurrent ? 0.22 : 0.08),
                  shape: BoxShape.circle,
                  border: isCurrent
                      ? Border.all(color: color, width: 2.5)
                      : null,
                ),
                child: Icon(icon, size: 18, color: color),
              ),
              const SizedBox(height: 6),
              Text(
                status.replaceAll('_', '\n'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight:
                      isCurrent ? FontWeight.w700 : FontWeight.w500,
                  color: color,
                ),
              ),
            ],
          ),
        );
      }).toList(),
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
}
