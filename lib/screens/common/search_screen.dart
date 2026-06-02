import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../config/app_theme.dart';
import '../../providers/data_providers.dart';
import '../../providers/shipment_provider.dart';
import '../../models/product.dart';
import '../../models/order.dart';
import '../../models/shipment.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/status_badge.dart';
import '../staff/product_detail_screen.dart';
import '../staff/sales_order_detail_screen.dart';
import '../staff/staff_shipment_detail_screen.dart';

/// Global search screen — search across products, orders, shipments
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen>
    with SingleTickerProviderStateMixin {
  final _searchController = TextEditingController();
  final _focusNode = FocusNode();
  late TabController _tabController;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    Future.microtask(() => _focusNode.requestFocus());
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _doSearch(String query) {
    setState(() => _query = query.trim().toLowerCase());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        titleSpacing: 0,
        title: Container(
          height: 42,
          margin: const EdgeInsets.only(right: 16),
          child: TextField(
            controller: _searchController,
            focusNode: _focusNode,
            style: const TextStyle(
                color: AppColors.textPrimary, fontSize: 14),
            decoration: InputDecoration(
              hintText: 'Search products, orders, shipments...',
              hintStyle:
                  const TextStyle(fontSize: 13, color: AppColors.textMuted),
              prefixIcon: const Icon(Icons.search,
                  color: AppColors.textMuted, size: 20),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear,
                          size: 16, color: AppColors.textMuted),
                      onPressed: () {
                        _searchController.clear();
                        _doSearch('');
                      },
                    )
                  : null,
              filled: true,
              fillColor: AppColors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 10),
            ),
            onSubmitted: _doSearch,
            textInputAction: TextInputAction.search,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          indicatorWeight: 2.5,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          labelStyle:
              const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Products'),
            Tab(text: 'Orders'),
            Tab(text: 'Shipments'),
          ],
        ),
      ),
      body: _query.isEmpty
          ? _buildEmptySearch()
          : TabBarView(
              controller: _tabController,
              children: [
                _AllResultsTab(query: _query),
                _ProductResultsTab(query: _query),
                _OrderResultsTab(query: _query),
                _ShipmentResultsTab(query: _query),
              ],
            ),
    );
  }

  Widget _buildEmptySearch() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.search_rounded,
                color: AppColors.primary, size: 32),
          ),
          const SizedBox(height: 16),
          const Text(
            'Search SmartWarehouse',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Search by name, SKU, order code, shipment code...',
            style: TextStyle(
                fontSize: 13, color: AppColors.textSecondary),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms);
  }
}

/// All results tab — shows mixed results
class _AllResultsTab extends ConsumerWidget {
  final String query;
  const _AllResultsTab({required this.query});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(productsProvider(query));
    final salesAsync = ref.watch(salesOrdersProvider(null));
    final shipState = ref.watch(shipmentProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Products
          productsAsync.when(
            data: (products) {
              final filtered = products
                  .where((p) =>
                      p.name.toLowerCase().contains(query) ||
                      p.sku.toLowerCase().contains(query) ||
                      p.barcode.toLowerCase().contains(query))
                  .take(5)
                  .toList();
              if (filtered.isEmpty) return const SizedBox.shrink();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionHeader(
                      title: 'Products', count: filtered.length),
                  ...filtered.map((p) => _ProductResultTile(product: p)),
                  const SizedBox(height: 16),
                ],
              );
            },
            loading: () => const ShimmerLoading(itemCount: 2),
            error: (_, __) => const SizedBox.shrink(),
          ),

          // Sales Orders
          salesAsync.when(
            data: (orders) {
              final filtered = orders
                  .where((o) =>
                      o.orderNumber.toLowerCase().contains(query))
                  .take(5)
                  .toList();
              if (filtered.isEmpty) return const SizedBox.shrink();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionHeader(
                      title: 'Sales Orders', count: filtered.length),
                  ...filtered.map((o) => _OrderResultTile(order: o)),
                  const SizedBox(height: 16),
                ],
              );
            },
            loading: () => const ShimmerLoading(itemCount: 2),
            error: (_, __) => const SizedBox.shrink(),
          ),

          // Shipments
          () {
            final filtered = shipState.shipments
                .where((s) =>
                    s.shipmentCode.toLowerCase().contains(query))
                .take(5)
                .toList();
            if (filtered.isEmpty) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionHeader(
                    title: 'Shipments', count: filtered.length),
                ...filtered
                    .map((s) => _ShipmentResultTile(shipment: s)),
              ],
            );
          }(),
        ],
      ),
    );
  }
}

/// Products only tab
class _ProductResultsTab extends ConsumerWidget {
  final String query;
  const _ProductResultsTab({required this.query});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(productsProvider(query));
    return productsAsync.when(
      data: (products) {
        final filtered = products
            .where((p) =>
                p.name.toLowerCase().contains(query) ||
                p.sku.toLowerCase().contains(query) ||
                p.barcode.toLowerCase().contains(query))
            .toList();
        if (filtered.isEmpty) {
          return const EmptyStateWidget(
            icon: Icons.inventory_2_outlined,
            title: 'No products found',
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: filtered.length,
          itemBuilder: (_, i) => _ProductResultTile(product: filtered[i])
              .animate()
              .fadeIn(delay: (40 * i).ms),
        );
      },
      loading: () => const ShimmerLoading(itemCount: 5),
      error: (_, __) => const ErrorStateWidget(
          message: 'Failed to search products'),
    );
  }
}

/// Orders only tab
class _OrderResultsTab extends ConsumerWidget {
  final String query;
  const _OrderResultsTab({required this.query});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final salesAsync = ref.watch(salesOrdersProvider(null));
    return salesAsync.when(
      data: (orders) {
        final filtered = orders
            .where(
                (o) => o.orderNumber.toLowerCase().contains(query))
            .toList();
        if (filtered.isEmpty) {
          return const EmptyStateWidget(
            icon: Icons.receipt_long_outlined,
            title: 'No orders found',
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: filtered.length,
          itemBuilder: (_, i) => _OrderResultTile(order: filtered[i])
              .animate()
              .fadeIn(delay: (40 * i).ms),
        );
      },
      loading: () => const ShimmerLoading(itemCount: 5),
      error: (_, __) =>
          const ErrorStateWidget(message: 'Failed to search orders'),
    );
  }
}

/// Shipments only tab
class _ShipmentResultsTab extends ConsumerWidget {
  final String query;
  const _ShipmentResultsTab({required this.query});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shipState = ref.watch(shipmentProvider);
    final filtered = shipState.shipments
        .where(
            (s) => s.shipmentCode.toLowerCase().contains(query))
        .toList();
    if (filtered.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.local_shipping_outlined,
        title: 'No shipments found',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filtered.length,
      itemBuilder: (_, i) => _ShipmentResultTile(shipment: filtered[i])
          .animate()
          .fadeIn(delay: (40 * i).ms),
    );
  }
}

// ── Result tile widgets ──

class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;
  const _SectionHeader({required this.title, required this.count});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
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
  }
}

class _ProductResultTile extends StatelessWidget {
  final Product product;
  const _ProductResultTile({required this.product});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                ProductDetailScreen(productId: product.id),
          ),
        );
      },
      child: Container(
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
                color: AppColors.info.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.inventory_2,
                  color: AppColors.info, size: 16),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    'SKU: ${product.sku}',
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            if (product.price != null)
              Text(
                '\$${product.price!.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.success,
                ),
              ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.textMuted, size: 16),
          ],
        ),
      ),
    );
  }
}

class _OrderResultTile extends StatelessWidget {
  final SalesOrder order;
  const _OrderResultTile({required this.order});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                SalesOrderDetailScreen(orderId: order.id),
          ),
        );
      },
      child: Container(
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
                color: AppColors.accent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.receipt_long,
                  color: AppColors.accent, size: 16),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.orderNumber,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    '\$${order.totalAmount.toStringAsFixed(2)}',
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            StatusBadge(status: order.status.value),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.textMuted, size: 16),
          ],
        ),
      ),
    );
  }
}

class _ShipmentResultTile extends StatelessWidget {
  final Shipment shipment;
  const _ShipmentResultTile({required this.shipment});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => StaffShipmentDetailScreen(
                shipmentId: shipment.id),
          ),
        );
      },
      child: Container(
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
                color: AppColors.inTransit.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.local_shipping,
                  color: AppColors.inTransit, size: 16),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    shipment.shipmentCode,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    '${shipment.items.length} items',
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            StatusBadge(status: shipment.status.value),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.textMuted, size: 16),
          ],
        ),
      ),
    );
  }
}
