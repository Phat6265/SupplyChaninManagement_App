import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/product.dart';
import '../models/warehouse.dart';
import '../models/order.dart';
import '../models/notification_model.dart';
import '../models/customer_supplier.dart';
import '../services/product_service.dart';
import '../services/inventory_service.dart';
import '../services/order_service.dart';
import '../services/notification_service.dart';
import '../services/analytics_service.dart';
import '../services/customer_supplier_service.dart';
import '../services/socket_service.dart';

// ── Service Providers ─────────────────────────────────────────────────────────
final productServiceProvider = Provider((ref) => ProductService());
final inventoryServiceProvider = Provider((ref) => InventoryService());
final orderServiceProvider = Provider((ref) => OrderService());
final notificationServiceProvider = Provider((ref) => NotificationService());
final analyticsServiceProvider = Provider((ref) => AnalyticsService());
final customerSupplierServiceProvider =
    Provider((ref) => CustomerSupplierService());

// ── Dashboard Metrics ─────────────────────────────────────────────────────────
final dashboardMetricsProvider = FutureProvider<DashboardMetrics>((ref) async {
  final service = ref.read(analyticsServiceProvider);
  return service.getDashboardMetrics();
});

// ── Products ──────────────────────────────────────────────────────────────────
final productsProvider =
    FutureProvider.family<List<Product>, String?>((ref, search) async {
  final service = ref.read(productServiceProvider);
  return service.getAll(search: search);
});

final productDetailProvider =
    FutureProvider.family<Product, String>((ref, id) async {
  final service = ref.read(productServiceProvider);
  return service.getById(id);
});

final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  final service = ref.read(productServiceProvider);
  return service.getCategories();
});

// ── Warehouses ────────────────────────────────────────────────────────────────
final warehousesProvider = FutureProvider<List<Warehouse>>((ref) async {
  final service = ref.read(inventoryServiceProvider);
  return service.getAllWarehouses();
});

final warehouseDetailProvider =
    FutureProvider.family<Warehouse, String>((ref, id) async {
  final service = ref.read(inventoryServiceProvider);
  return service.getWarehouseById(id);
});

// ── Inventory Logs ────────────────────────────────────────────────────────────
final inventoryLogsProvider = FutureProvider.family<List<InventoryLog>,
    ({String? productId, String? warehouseId})>((ref, params) async {
  final service = ref.read(inventoryServiceProvider);
  return service.getLogs(
    productId: params.productId,
    warehouseId: params.warehouseId,
  );
});

// ── Sales Orders ──────────────────────────────────────────────────────────────
final salesOrdersProvider =
    FutureProvider.family<List<SalesOrder>, String?>((ref, status) async {
  final service = ref.read(orderServiceProvider);
  return service.getSalesOrders(status: status);
});

final salesOrderDetailProvider =
    FutureProvider.family<SalesOrder, String>((ref, id) async {
  final service = ref.read(orderServiceProvider);
  return service.getSalesOrderById(id);
});

// ── Purchase Orders ───────────────────────────────────────────────────────────
final purchaseOrdersProvider =
    FutureProvider.family<List<PurchaseOrder>, String?>((ref, status) async {
  final service = ref.read(orderServiceProvider);
  return service.getPurchaseOrders(status: status);
});

final purchaseOrderDetailProvider =
    FutureProvider.family<PurchaseOrder, String>((ref, id) async {
  final service = ref.read(orderServiceProvider);
  return service.getPurchaseOrderById(id);
});

// ── Customers ─────────────────────────────────────────────────────────────────
final customersProvider = FutureProvider<List<Customer>>((ref) async {
  final service = ref.read(customerSupplierServiceProvider);
  return service.getCustomers();
});

// ── Suppliers ─────────────────────────────────────────────────────────────────
final suppliersProvider = FutureProvider<List<Supplier>>((ref) async {
  final service = ref.read(customerSupplierServiceProvider);
  return service.getSuppliers();
});

// ── Notifications ─────────────────────────────────────────────────────────
class NotificationState {
  final List<AppNotification> notifications;
  final bool isLoading;
  final String? error;

  const NotificationState({
    this.notifications = const [],
    this.isLoading = false,
    this.error,
  });

  int get unreadCount => notifications.where((n) => !n.isRead).length;
}

class NotificationNotifier extends StateNotifier<NotificationState> {
  final NotificationService _service;

  NotificationNotifier(this._service) : super(const NotificationState());

  Future<void> load() async {
    state = NotificationState(
      notifications: state.notifications,
      isLoading: true,
    );
    try {
      final list = await _service.getAll();
      state = NotificationState(notifications: list);
    } catch (e) {
      state = NotificationState(
        notifications: state.notifications,
        error: e.toString(),
      );
    }
  }

  /// Add a notification received from Socket.IO in real-time
  void addFromSocket(AppNotification notification) {
    // Insert at the top (most recent)
    final updated = [notification, ...state.notifications];
    state = NotificationState(notifications: updated);
  }

  Future<void> markAsRead(String id) async {
    try {
      await _service.markAsRead(id);
      final updated = state.notifications.map((n) {
        return n.id == id
            ? AppNotification(
                id: n.id,
                title: n.title,
                message: n.message,
                type: n.type,
                targetUserId: n.targetUserId,
                relatedEntity: n.relatedEntity,
                isRead: true,
                createdAt: n.createdAt,
              )
            : n;
      }).toList();
      state = NotificationState(notifications: updated);
    } catch (_) {}
  }

  Future<void> markAllAsRead() async {
    try {
      await _service.markAllAsRead();
      final updated = state.notifications
          .map((n) => AppNotification(
                id: n.id,
                title: n.title,
                message: n.message,
                type: n.type,
                targetUserId: n.targetUserId,
                relatedEntity: n.relatedEntity,
                isRead: true,
                createdAt: n.createdAt,
              ))
          .toList();
      state = NotificationState(notifications: updated);
    } catch (_) {}
  }

  Future<void> deleteNotification(String id) async {
    try {
      await _service.deleteNotification(id);
      final updated =
          state.notifications.where((n) => n.id != id).toList();
      state = NotificationState(notifications: updated);
    } catch (_) {}
  }
}

final notificationProvider =
    StateNotifierProvider<NotificationNotifier, NotificationState>((ref) {
  return NotificationNotifier(ref.read(notificationServiceProvider));
});

// ── Socket.IO Provider ────────────────────────────────────────────────────
final socketServiceProvider = Provider<SocketService>((ref) {
  return SocketService();
});
