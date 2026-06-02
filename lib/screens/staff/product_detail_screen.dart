import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../config/app_theme.dart';
import '../../providers/data_providers.dart';
import '../../models/product.dart';
import '../../models/warehouse.dart';
import '../../widgets/common_widgets.dart';

/// Product Detail Screen — product info, inventory by warehouse, logs
class ProductDetailScreen extends ConsumerWidget {
  final String productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productAsync = ref.watch(productDetailProvider(productId));
    final inventoryLogsAsync = ref.watch(
      inventoryLogsProvider((productId: productId, warehouseId: null)),
    );
    final warehousesAsync = ref.watch(warehousesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Product Details'),
        elevation: 0,
      ),
      body: productAsync.when(
        data: (product) => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Product Header ──
              _buildHeader(product).animate().fadeIn().slideY(begin: 0.05),
              const SizedBox(height: 20),

              // ── Product Info ──
              _buildSectionTitle('Product Information'),
              const SizedBox(height: 12),
              _buildInfoCard(product),
              const SizedBox(height: 20),

              // ── Inventory by Warehouse ──
              _buildSectionTitle('Inventory by Warehouse'),
              const SizedBox(height: 12),
              warehousesAsync.when(
                data: (warehouses) => inventoryLogsAsync.when(
                  data: (logs) =>
                      _buildInventorySection(warehouses, logs, product),
                  loading: () => const ShimmerLoading(itemCount: 2),
                  error: (_, __) => const _ErrorCard(
                      message: 'Failed to load inventory'),
                ),
                loading: () => const ShimmerLoading(itemCount: 2),
                error: (_, __) =>
                    const _ErrorCard(message: 'Failed to load warehouses'),
              ),

              const SizedBox(height: 20),

              // ── Recent Inventory Logs ──
              _buildSectionTitle('Recent Activity'),
              const SizedBox(height: 12),
              inventoryLogsAsync.when(
                data: (logs) {
                  if (logs.isEmpty) {
                    return const _EmptyCard(
                        message: 'No inventory activity yet');
                  }
                  final recent = logs.take(10).toList();
                  return Column(
                    children: recent.asMap().entries.map((entry) {
                      final i = entry.key;
                      final log = entry.value;
                      return _LogTile(log: log)
                          .animate()
                          .fadeIn(delay: (60 * i).ms)
                          .slideX(begin: 0.03);
                    }).toList(),
                  );
                },
                loading: () => const ShimmerLoading(itemCount: 3),
                error: (_, __) =>
                    const _ErrorCard(message: 'Failed to load logs'),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (e, _) => Center(
          child: ErrorStateWidget(
            message: 'Failed to load product',
            onRetry: () => ref.invalidate(productDetailProvider(productId)),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(Product product) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.info.withValues(alpha: 0.12),
            AppColors.accent.withValues(alpha: 0.06),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.info.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppColors.info.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.inventory_2_rounded,
                color: AppColors.info, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'SKU: ${product.sku}',
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.textSecondary),
                ),
                if (product.price != null) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '\$${product.price!.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.success,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(Product product) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        children: [
          _InfoRow(label: 'Barcode', value: product.barcode),
          const Divider(color: AppColors.border, height: 16),
          _InfoRow(label: 'Category ID', value: product.categoryId),
          if (product.unit != null) ...[
            const Divider(color: AppColors.border, height: 16),
            _InfoRow(label: 'Unit', value: product.unit!),
          ],
          if (product.description != null &&
              product.description!.isNotEmpty) ...[
            const Divider(color: AppColors.border, height: 16),
            _InfoRow(label: 'Description', value: product.description!),
          ],
          if (product.createdAt != null) ...[
            const Divider(color: AppColors.border, height: 16),
            _InfoRow(
              label: 'Created',
              value:
                  '${product.createdAt!.day}/${product.createdAt!.month}/${product.createdAt!.year}',
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInventorySection(
    List<Warehouse> warehouses,
    List<InventoryLog> logs,
    Product product,
  ) {
    // Aggregate stock per warehouse from logs
    final Map<String, int> stockByWarehouse = {};
    for (final log in logs) {
      if (log.newQuantity != null) {
        stockByWarehouse[log.warehouseId] = log.newQuantity!;
      }
    }

    if (stockByWarehouse.isEmpty) {
      return const _EmptyCard(message: 'No inventory data available');
    }

    return Column(
      children: stockByWarehouse.entries.map((entry) {
        final wId = entry.key;
        final qty = entry.value;
        final warehouse = warehouses.where((w) => w.id == wId).firstOrNull;
        final wName = warehouse?.name ?? wId;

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
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.warehouse_rounded,
                    color: AppColors.accent, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      wName,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (warehouse?.location != null)
                      Text(
                        warehouse!.location,
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.textSecondary),
                      ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: qty > 0
                      ? AppColors.success.withValues(alpha: 0.1)
                      : AppColors.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$qty ${product.unit ?? 'units'}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: qty > 0 ? AppColors.success : AppColors.error,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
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
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: const TextStyle(
                fontSize: 12, color: AppColors.textMuted),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

class _LogTile extends StatelessWidget {
  final InventoryLog log;
  const _LogTile({required this.log});

  @override
  Widget build(BuildContext context) {
    final config = _actionConfig(log.actionType);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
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
              color: config.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(config.icon, color: config.color, size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  config.label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: config.color,
                  ),
                ),
                if (log.notes != null && log.notes!.isNotEmpty)
                  Text(
                    log.notes!,
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.textSecondary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${log.actionType == InventoryActionType.export_ ? '-' : '+'}${log.quantity}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: log.actionType == InventoryActionType.export_
                      ? AppColors.error
                      : AppColors.success,
                ),
              ),
              if (log.createdAt != null)
                Text(
                  '${log.createdAt!.day}/${log.createdAt!.month}',
                  style: const TextStyle(
                      fontSize: 10, color: AppColors.textMuted),
                ),
            ],
          ),
        ],
      ),
    );
  }

  _ActionConfig _actionConfig(InventoryActionType type) {
    switch (type) {
      case InventoryActionType.import_:
        return _ActionConfig('Import', Icons.arrow_downward_rounded,
            AppColors.success);
      case InventoryActionType.export_:
        return _ActionConfig(
            'Export', Icons.arrow_upward_rounded, AppColors.error);
      case InventoryActionType.adjustment:
        return _ActionConfig(
            'Adjustment', Icons.tune_rounded, AppColors.warning);
      case InventoryActionType.transfer:
        return _ActionConfig(
            'Transfer', Icons.swap_horiz_rounded, AppColors.info);
    }
  }
}

class _ActionConfig {
  final String label;
  final IconData icon;
  final Color color;
  _ActionConfig(this.label, this.icon, this.color);
}

class _EmptyCard extends StatelessWidget {
  final String message;
  const _EmptyCard({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        children: [
          const Icon(Icons.inbox_outlined,
              color: AppColors.textMuted, size: 32),
          const SizedBox(height: 8),
          Text(message,
              style: const TextStyle(
                  color: AppColors.textMuted, fontSize: 13)),
        ],
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  final String message;
  const _ErrorCard({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.2)),
      ),
      child: Text(message,
          style: const TextStyle(color: AppColors.error, fontSize: 13)),
    );
  }
}
