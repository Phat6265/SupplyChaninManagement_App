import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../config/app_theme.dart';
import '../../models/shipment.dart';
import '../../providers/shipment_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/status_badge.dart';
import 'shipment_detail_screen.dart';

/// Delivery History Screen — completed & cancelled shipments + stats
class DeliveryHistoryScreen extends ConsumerWidget {
  const DeliveryHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shipState = ref.watch(shipmentProvider);
    final authState = ref.watch(authProvider);
    final user = authState.user;

    final myShipments = user != null
        ? shipState.forDriver(user.id)
        : shipState.shipments;

    final delivered = myShipments
        .where((s) => s.status == ShipmentStatus.delivered)
        .toList();
    final cancelled = myShipments
        .where((s) => s.status == ShipmentStatus.cancelled)
        .toList();
    final total = myShipments.length;
    final successRate =
        total > 0 ? (delivered.length / total * 100) : 0.0;

    final history = [...delivered, ...cancelled];
    // Sort by updatedAt desc
    history.sort((a, b) {
      final aDate = a.updatedAt ?? a.createdAt ?? DateTime(2000);
      final bDate = b.updatedAt ?? b.createdAt ?? DateTime(2000);
      return bDate.compareTo(aDate);
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Delivery History'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () =>
                ref.read(shipmentProvider.notifier).loadAll(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(shipmentProvider.notifier).loadAll(),
        color: AppColors.primary,
        child: shipState.isLoading && myShipments.isEmpty
            ? const ShimmerLoading(itemCount: 4)
            : SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Stats Summary ──
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primary.withValues(alpha: 0.12),
                            AppColors.accent.withValues(alpha: 0.06),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color:
                                AppColors.primary.withValues(alpha: 0.2)),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'Performance Overview',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              _StatBubble(
                                value: '${myShipments.length}',
                                label: 'Total',
                                color: AppColors.accent,
                              ),
                              _StatBubble(
                                value: '${delivered.length}',
                                label: 'Delivered',
                                color: AppColors.delivered,
                              ),
                              _StatBubble(
                                value: '${cancelled.length}',
                                label: 'Cancelled',
                                color: AppColors.cancelled,
                              ),
                              _StatBubble(
                                value:
                                    '${successRate.toStringAsFixed(0)}%',
                                label: 'Success',
                                color: successRate >= 80
                                    ? AppColors.success
                                    : AppColors.warning,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ).animate().fadeIn().slideY(begin: 0.05),

                    const SizedBox(height: 16),

                    // ── Success Rate Bar ──
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: AppColors.border, width: 0.5),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Success Rate',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                '${successRate.toStringAsFixed(1)}%',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: successRate >= 80
                                      ? AppColors.success
                                      : AppColors.warning,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: successRate / 100,
                              backgroundColor:
                                  AppColors.border.withValues(alpha: 0.3),
                              color: successRate >= 80
                                  ? AppColors.success
                                  : AppColors.warning,
                              minHeight: 8,
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(delay: 100.ms),

                    const SizedBox(height: 24),

                    // ── History List ──
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Completed Shipments',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          '${history.length} shipments',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    if (history.isEmpty)
                      const EmptyStateWidget(
                        icon: Icons.history_rounded,
                        title: 'No history yet',
                        subtitle: 'Completed deliveries will appear here',
                      )
                    else
                      ...history.asMap().entries.map((entry) {
                        final i = entry.key;
                        final s = entry.value;
                        return _HistoryCard(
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
                        )
                            .animate()
                            .fadeIn(delay: (50 * i).ms)
                            .slideX(begin: 0.03);
                      }),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
      ),
    );
  }
}

class _StatBubble extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const _StatBubble({
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final Shipment shipment;
  final VoidCallback? onTap;

  const _HistoryCard({required this.shipment, this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDelivered = shipment.status == ShipmentStatus.delivered;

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
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: (isDelivered ? AppColors.delivered : AppColors.cancelled)
                    .withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                isDelivered ? Icons.check_circle : Icons.cancel,
                color:
                    isDelivered ? AppColors.delivered : AppColors.cancelled,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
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
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                StatusBadge(status: shipment.status.value),
                const SizedBox(height: 4),
                if (shipment.updatedAt != null)
                  Text(
                    '${shipment.updatedAt!.day}/${shipment.updatedAt!.month}/${shipment.updatedAt!.year}',
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.textMuted,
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
