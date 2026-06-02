/// API Configuration for connecting to SmartWarehouse Backend
class ApiConfig {
  /// Base URL for API Gateway
  /// Android Emulator: http://10.0.2.2:8888
  /// iOS Simulator: http://localhost:8888
  /// Physical device: http://<your-ip>:8000
  static const String baseUrl = 'http://10.0.2.2:8000';

  /// API prefix
  static const String apiPrefix = '/api';

  /// Request timeout in milliseconds (matches FE)
  static const int timeout = 15000;

  /// Full API endpoints
  static const String authLogin = '$apiPrefix/auth/login';
  static const String authRefreshToken = '$apiPrefix/auth/refresh-token';
  static const String authProfile = '$apiPrefix/auth/profile';
  static const String authChangePassword = '$apiPrefix/auth/change-password';

  /// Socket.IO URL — direct connection to notification-service
  /// API Gateway does NOT proxy WebSocket, so connect directly
  /// Android Emulator: http://10.0.2.2:3006
  /// Physical device: http://<your-ip>:3006
  static const String socketUrl = 'http://10.0.2.2:3006';

  static const String products = '$apiPrefix/products';
  static const String categories = '$apiPrefix/categories';

  static const String inventoryImport = '$apiPrefix/inventory/import';
  static const String inventoryExport = '$apiPrefix/inventory/export';
  static const String inventoryAdjust = '$apiPrefix/inventory/adjust';
  static const String inventoryLogs = '$apiPrefix/inventory/logs';
  static String inventoryWarehouse(String id) =>
      '$apiPrefix/inventory/warehouse/$id';

  static const String warehouses = '$apiPrefix/warehouses';
  static String warehouseById(String id) => '$apiPrefix/warehouses/$id';
  static String warehouseCapacity(String id) =>
      '$apiPrefix/warehouses/$id/capacity';

  static const String salesOrders = '$apiPrefix/sales-orders';
  static String salesOrderById(String id) => '$apiPrefix/sales-orders/$id';
  static String salesOrderStatus(String id) =>
      '$apiPrefix/sales-orders/$id/status';

  static const String purchaseOrders = '$apiPrefix/purchase-orders';
  static String purchaseOrderById(String id) =>
      '$apiPrefix/purchase-orders/$id';
  static String purchaseOrderStatus(String id) =>
      '$apiPrefix/purchase-orders/$id/status';

  static const String shipments = '$apiPrefix/shipments';
  static String shipmentById(String id) => '$apiPrefix/shipments/$id';
  static String shipmentByCode(String code) =>
      '$apiPrefix/shipments/code/$code';
  static String shipmentsByStatus(String status) =>
      '$apiPrefix/shipments/status/$status';
  static String shipmentStatus(String id) =>
      '$apiPrefix/shipments/$id/status';
  static String shipmentLocation(String id) =>
      '$apiPrefix/shipments/$id/location';
  static String shipmentAssignDriver(String id) =>
      '$apiPrefix/shipments/$id/driver';

  static const String notifications = '$apiPrefix/notifications';
  static String notificationRead(String id) =>
      '$apiPrefix/notifications/$id/read';
  static const String notificationReadAll = '$apiPrefix/notifications/read-all';

  static const String customers = '$apiPrefix/customers';
  static String customerById(String id) => '$apiPrefix/customers/$id';
  static const String suppliers = '$apiPrefix/suppliers';
  static String supplierById(String id) => '$apiPrefix/suppliers/$id';

  // Analytics
  static const String analyticsDashboard = '$apiPrefix/analytics/dashboard';
  static const String analyticsShipment = '$apiPrefix/analytics/shipment';
  static const String analyticsInventory = '$apiPrefix/analytics/inventory';
  static const String analyticsTopProducts =
      '$apiPrefix/analytics/products/top-moving';
  static const String analyticsMonthlyStats =
      '$apiPrefix/analytics/monthly-stats';
}
