import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../config/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/data_providers.dart';
import '../../widgets/common_widgets.dart';
import '../common/profile_screen.dart';
import '../common/notifications_screen.dart';
import '../common/search_screen.dart';
import '../common/settings_screen.dart';
import 'product_list_screen.dart';
import 'inventory_screen.dart';
import 'orders_screen.dart';
import 'staff_shipments_screen.dart';

/// Staff Dashboard — main screen for staff/warehouse_manager role
class StaffDashboard extends ConsumerStatefulWidget {
  const StaffDashboard({super.key});

  @override
  ConsumerState<StaffDashboard> createState() => _StaffDashboardState();
}

class _StaffDashboardState extends ConsumerState<StaffDashboard> {
  int _currentIndex = 0;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      const _StaffHome(),
      const ProductListScreen(),
      const InventoryScreen(),
      const OrdersScreen(),
      const StaffShipmentsScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(authProvider);

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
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
          selectedFontSize: 11,
          unselectedFontSize: 11,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_rounded),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.inventory_2_rounded),
              label: 'Products',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.warehouse_rounded),
              label: 'Inventory',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long_rounded),
              label: 'Orders',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.local_shipping_rounded),
              label: 'Shipments',
            ),
          ],
        ),
      ),
    );
  }
}

/// Staff Home tab with summary stats
class _StaffHome extends ConsumerWidget {
  const _StaffHome();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.user;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello, ${user?.firstName ?? 'Staff'} 👋',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              user?.role.value.replaceAll('_', ' ').toUpperCase() ?? 'STAFF',
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
        actions: [
          // Search
          IconButton(
            icon: const Icon(Icons.search_rounded,
                color: AppColors.textSecondary),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const SearchScreen()),
              );
            },
          ),
          // Notifications
          IconButton(
            icon: const Icon(Icons.notifications_outlined,
                color: AppColors.textSecondary),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const NotificationsScreen()),
              );
            },
          ),
          // Profile
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
            child: Container(
              width: 36,
              height: 36,
              margin: const EdgeInsets.only(right: 16),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(
                  (user?.firstName.isNotEmpty == true)
                      ? user!.firstName[0].toUpperCase()
                      : 'S',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // Refresh all data
          ref.invalidate(warehousesProvider);
          ref.invalidate(dashboardMetricsProvider);
        },
        color: AppColors.primary,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Quick Stats ─────────────────────────────
              const Text(
                'Overview',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ).animate().fadeIn(),
              const SizedBox(height: 12),
              ref.watch(dashboardMetricsProvider).when(
                    data: (metrics) => GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.3,
                      children: [
                        StatCard(
                          icon: Icons.inventory_2_outlined,
                          label: 'Products',
                          value: '${metrics.products}',
                          color: AppColors.info,
                        ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1),
                        StatCard(
                          icon: Icons.receipt_long_outlined,
                          label: 'Sales Orders',
                          value: '${metrics.totalSalesOrders}',
                          color: AppColors.accent,
                        ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),
                        StatCard(
                          icon: Icons.shopping_cart_outlined,
                          label: 'Purchase Orders',
                          value: '${metrics.totalPurchaseOrders}',
                          color: AppColors.warning,
                        ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1),
                        StatCard(
                          icon: Icons.local_shipping_outlined,
                          label: 'Shipments',
                          value: '${metrics.totalShipments}',
                          color: AppColors.success,
                        ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1),
                      ],
                    ),
                    loading: () => GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.3,
                      children: const [
                        StatCard(
                          icon: Icons.inventory_2_outlined,
                          label: 'Products',
                          value: '...',
                          color: AppColors.info,
                        ),
                        StatCard(
                          icon: Icons.receipt_long_outlined,
                          label: 'Sales Orders',
                          value: '...',
                          color: AppColors.accent,
                        ),
                        StatCard(
                          icon: Icons.shopping_cart_outlined,
                          label: 'Purchase Orders',
                          value: '...',
                          color: AppColors.warning,
                        ),
                        StatCard(
                          icon: Icons.local_shipping_outlined,
                          label: 'Shipments',
                          value: '...',
                          color: AppColors.success,
                        ),
                      ],
                    ),
                    error: (_, __) => GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.3,
                      children: const [
                        StatCard(
                          icon: Icons.inventory_2_outlined,
                          label: 'Products',
                          value: '—',
                          color: AppColors.info,
                        ),
                        StatCard(
                          icon: Icons.receipt_long_outlined,
                          label: 'Sales Orders',
                          value: '—',
                          color: AppColors.accent,
                        ),
                        StatCard(
                          icon: Icons.shopping_cart_outlined,
                          label: 'Purchase Orders',
                          value: '—',
                          color: AppColors.warning,
                        ),
                        StatCard(
                          icon: Icons.local_shipping_outlined,
                          label: 'Shipments',
                          value: '—',
                          color: AppColors.success,
                        ),
                      ],
                    ),
                  ),

              const SizedBox(height: 28),

              // ── Quick Actions ─────────────────────────
              const Text(
                'Quick Actions',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ).animate().fadeIn(delay: 500.ms),
              const SizedBox(height: 12),
              _QuickActionRow(
                actions: [
                  _QuickAction(
                    icon: Icons.add_box_outlined,
                    label: 'Import Stock',
                    color: AppColors.success,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const InventoryActionScreen(type: 'import'),
                        ),
                      );
                    },
                  ),
                  _QuickAction(
                    icon: Icons.outbox_outlined,
                    label: 'Export Stock',
                    color: AppColors.warning,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const InventoryActionScreen(type: 'export'),
                        ),
                      );
                    },
                  ),
                  _QuickAction(
                    icon: Icons.tune_outlined,
                    label: 'Adjust',
                    color: AppColors.info,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const InventoryActionScreen(type: 'adjust'),
                        ),
                      );
                    },
                  ),
                  _QuickAction(
                    icon: Icons.settings_outlined,
                    label: 'Settings',
                    color: AppColors.textSecondary,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SettingsScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ).animate().fadeIn(delay: 600.ms),

              const SizedBox(height: 28),

              // ── Warehouses ─────────────────────────────
              const Text(
                'Warehouses',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ).animate().fadeIn(delay: 700.ms),
              const SizedBox(height: 12),
              ref.watch(warehousesProvider).when(
                    data: (warehouses) {
                      if (warehouses.isEmpty) {
                        return const EmptyStateWidget(
                          icon: Icons.warehouse_outlined,
                          title: 'No warehouses',
                        );
                      }
                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: warehouses.length,
                        itemBuilder: (context, index) {
                          final w = warehouses[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                  color: AppColors.border, width: 0.5),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: AppColors.accent.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(Icons.warehouse,
                                      color: AppColors.accent, size: 22),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        w.name,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        w.location,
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
                                    Text(
                                      '${w.currentStock}/${w.capacity}',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    SizedBox(
                                      width: 60,
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(4),
                                        child: LinearProgressIndicator(
                                          value: w.usagePercent / 100,
                                          backgroundColor: AppColors.border,
                                          color: w.usagePercent > 80
                                              ? AppColors.error
                                              : w.usagePercent > 50
                                                  ? AppColors.warning
                                                  : AppColors.success,
                                          minHeight: 4,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ).animate().fadeIn(delay: (800 + index * 100).ms);
                        },
                      );
                    },
                    loading: () => const ShimmerLoading(itemCount: 3, height: 70),
                    error: (e, _) => ErrorStateWidget(
                      message: 'Failed to load warehouses',
                      onRetry: () => ref.invalidate(warehousesProvider),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionRow extends StatelessWidget {
  final List<_QuickAction> actions;
  const _QuickActionRow({required this.actions});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: actions.map((action) {
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: actions.last == action ? 0 : 10,
            ),
            child: GestureDetector(
              onTap: action.onTap,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: action.color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                  border:
                      Border.all(color: action.color.withValues(alpha: 0.2), width: 0.5),
                ),
                child: Column(
                  children: [
                    Icon(action.icon, color: action.color, size: 24),
                    const SizedBox(height: 8),
                    Text(
                      action.label,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: action.color,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _QuickAction {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;
  const _QuickAction(
      {required this.icon,
      required this.label,
      required this.color,
      this.onTap});
}
