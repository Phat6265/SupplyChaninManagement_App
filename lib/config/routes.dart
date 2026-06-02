/// Route path constants for GoRouter
class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';

  // Staff routes
  static const String staffDashboard = '/staff';
  static const String products = '/staff/products';
  static const String productDetail = '/staff/products/:id';
  static const String inventoryImport = '/staff/inventory/import';
  static const String inventoryExport = '/staff/inventory/export';
  static const String inventoryAdjust = '/staff/inventory/adjust';
  static const String inventoryLogs = '/staff/inventory/logs';
  static const String salesOrders = '/staff/sales-orders';
  static const String salesOrderDetail = '/staff/sales-orders/:id';
  static const String purchaseOrders = '/staff/purchase-orders';
  static const String purchaseOrderDetail = '/staff/purchase-orders/:id';

  // Driver routes
  static const String driverDashboard = '/driver';
  static const String shipments = '/driver/shipments';
  static const String shipmentDetail = '/driver/shipments/:id';
  static const String deliveryTracking = '/driver/tracking/:id';

  // Common routes
  static const String profile = '/profile';
  static const String changePassword = '/change-password';
  static const String notifications = '/notifications';
  static const String settings = '/settings';
}
