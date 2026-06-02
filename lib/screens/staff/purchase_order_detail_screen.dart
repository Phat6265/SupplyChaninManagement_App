import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../config/app_theme.dart';
import '../../models/order.dart';
import '../../providers/data_providers.dart';
import '../../widgets/status_badge.dart';

/// Purchase Order detail screen — view details + update status
class PurchaseOrderDetailScreen extends ConsumerStatefulWidget {
  final String orderId;
  const PurchaseOrderDetailScreen({super.key, required this.orderId});

  @override
  ConsumerState<PurchaseOrderDetailScreen> createState() =>
      _PurchaseOrderDetailScreenState();
}

class _PurchaseOrderDetailScreenState
    extends ConsumerState<PurchaseOrderDetailScreen> {
  bool _isUpdating = false;

  /// Status flow: pending → approved → received
  String? _getNextStatus(String current) {
    const flow = ['pending', 'approved', 'received'];
    final idx = flow.indexOf(current);
    if (idx >= 0 && idx < flow.length - 1) return flow[idx + 1];
    return null;
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'pending':
        return 'Approve PO';
      case 'approved':
        return 'Mark as Received';
      default:
        return 'Update';
    }
  }

  String _statusHint(String nextStatus) {
    if (nextStatus == 'received') {
      return '📦 Inventory will be auto-imported when received';
    }
    return '';
  }

  Future<void> _updateStatus(String orderId, String newStatus) async {
    setState(() => _isUpdating = true);
    try {
      final service = ref.read(orderServiceProvider);
      await service.updatePurchaseOrderStatus(orderId, newStatus);
      ref.invalidate(purchaseOrderDetailProvider(widget.orderId));
      ref.invalidate(purchaseOrdersProvider(null));
      ref.invalidate(dashboardMetricsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('PO updated to ${newStatus.replaceAll('_', ' ')}'),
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
      if (mounted) setState(() => _isUpdating = false);
    }
  }

  Future<void> _cancelOrder(String orderId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Cancel PO',
            style: TextStyle(color: AppColors.textPrimary)),
        content: const Text(
            'Are you sure you want to cancel this purchase order?',
            style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Cancel PO',
                style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await _updateStatus(orderId, 'cancelled');
    }
  }

  @override
  Widget build(BuildContext context) {
    final orderAsync =
        ref.watch(purchaseOrderDetailProvider(widget.orderId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Purchase Order'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref
                .invalidate(purchaseOrderDetailProvider(widget.orderId)),
          ),
        ],
      ),
      body: orderAsync.when(
        data: (order) => _buildContent(order),
        loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary)),
        error: (e, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline,
                  size: 48, color: AppColors.error),
              const SizedBox(height: 12),
              const Text('Failed to load PO',
                  style: TextStyle(color: AppColors.textSecondary)),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => ref
                    .invalidate(purchaseOrderDetailProvider(widget.orderId)),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(PurchaseOrder order) {
    final nextStatus = _getNextStatus(order.status.value);
    final isCancelled = order.status == PurchaseOrderStatus.cancelled;
    final isReceived = order.status == PurchaseOrderStatus.received;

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
                  AppColors.info.withValues(alpha: 0.12),
                  AppColors.primary.withValues(alpha: 0.06),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: AppColors.info.withValues(alpha: 0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      order.poNumber,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    StatusBadge(status: order.status.value, fontSize: 13),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.attach_money,
                        size: 18, color: AppColors.info),
                    const SizedBox(width: 4),
                    Text(
                      '\$${order.totalAmount.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.info,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (order.createdAt != null)
                  Text(
                    'Created: ${order.createdAt!.day}/${order.createdAt!.month}/${order.createdAt!.year}',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary),
                  ),
              ],
            ),
          ).animate().fadeIn().slideY(begin: 0.05),

          const SizedBox(height: 20),

          // ── Status Timeline ──
          _buildSectionTitle('Status'),
          const SizedBox(height: 12),
          _buildStatusTimeline(order.status),

          const SizedBox(height: 20),

          // ── Items ──
          _buildSectionTitle('Items (${order.items.length})'),
          const SizedBox(height: 12),
          ...order.items.asMap().entries.map((entry) {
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
                      color: AppColors.info.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        '${i + 1}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.info,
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
                          'Product: ${item.productId.length > 12 ? '${item.productId.substring(0, 12)}...' : item.productId}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          'Qty: ${item.quantity} × \$${item.unitPrice.toStringAsFixed(2)}',
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '\$${item.totalPrice.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.info,
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: (100 * i).ms);
          }),

          const SizedBox(height: 20),

          // ── Notes ──
          if (order.notes != null && order.notes!.isNotEmpty) ...[
            _buildSectionTitle('Notes'),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border, width: 0.5),
              ),
              child: Text(
                order.notes!,
                style: const TextStyle(
                    fontSize: 13, color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(height: 20),
          ],

          // ── Action Buttons ──
          if (!isCancelled && !isReceived) ...[
            if (nextStatus != null) ...[
              // Hint for received status
              if (nextStatus == 'received')
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                        color: AppColors.warning.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline,
                          color: AppColors.warning, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _statusHint(nextStatus),
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.warning),
                        ),
                      ),
                    ],
                  ),
                ),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _isUpdating
                      ? null
                      : () => _updateStatus(order.id, nextStatus),
                  icon: _isUpdating
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.arrow_forward_rounded,
                          color: Colors.white),
                  label: Text(
                    _statusLabel(order.status.value),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: _isUpdating ? null : () => _cancelOrder(order.id),
                icon: const Icon(Icons.cancel_outlined,
                    color: AppColors.error, size: 18),
                label: const Text('Cancel PO',
                    style: TextStyle(color: AppColors.error)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(
                      color: AppColors.error, width: 0.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],

          const SizedBox(height: 32),
        ],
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

  Widget _buildStatusTimeline(PurchaseOrderStatus current) {
    const statuses = [
      ('pending', Icons.hourglass_empty_rounded),
      ('approved', Icons.check_circle_outline),
      ('received', Icons.archive_outlined),
    ];

    final currentIdx =
        statuses.indexWhere((s) => s.$1 == current.value);

    return Row(
      children: statuses.asMap().entries.map((entry) {
        final i = entry.key;
        final (status, icon) = entry.value;
        final isCompleted = i <= currentIdx;
        final isCurrent = i == currentIdx;
        final color = current == PurchaseOrderStatus.cancelled
            ? AppColors.cancelled
            : isCompleted
                ? AppColors.success
                : AppColors.textMuted;

        return Expanded(
          child: Column(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: isCurrent ? 0.2 : 0.08),
                  shape: BoxShape.circle,
                  border:
                      isCurrent ? Border.all(color: color, width: 2) : null,
                ),
                child: Icon(icon, size: 18, color: color),
              ),
              const SizedBox(height: 6),
              Text(
                status,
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
    );
  }
}
