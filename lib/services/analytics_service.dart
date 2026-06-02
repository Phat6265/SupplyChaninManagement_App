import '../config/api_config.dart';
import '../core/network/api_client.dart';

/// Dashboard metrics model — maps to BE analytics-service getDashboardMetrics
class DashboardMetrics {
  final int products;
  final int totalShipments;
  final int deliveredShipments;
  final double deliveryRate;
  final int totalInventoryValue;
  final int recentActivity;
  final int totalUsers;
  final int totalCustomers;
  final int totalSuppliers;
  final int totalPurchaseOrders;
  final int totalSalesOrders;
  final double totalRevenue;

  DashboardMetrics({
    required this.products,
    required this.totalShipments,
    required this.deliveredShipments,
    required this.deliveryRate,
    required this.totalInventoryValue,
    required this.recentActivity,
    required this.totalUsers,
    required this.totalCustomers,
    required this.totalSuppliers,
    required this.totalPurchaseOrders,
    required this.totalSalesOrders,
    required this.totalRevenue,
  });

  factory DashboardMetrics.fromJson(Map<String, dynamic> json) {
    return DashboardMetrics(
      products: json['products'] ?? 0,
      totalShipments: json['totalShipments'] ?? 0,
      deliveredShipments: json['deliveredShipments'] ?? 0,
      deliveryRate: (json['deliveryRate'] is String)
          ? double.tryParse(json['deliveryRate']) ?? 0.0
          : (json['deliveryRate'] as num?)?.toDouble() ?? 0.0,
      totalInventoryValue: json['totalInventoryValue'] ?? 0,
      recentActivity: json['recentActivity'] ?? 0,
      totalUsers: json['totalUsers'] ?? 0,
      totalCustomers: json['totalCustomers'] ?? 0,
      totalSuppliers: json['totalSuppliers'] ?? 0,
      totalPurchaseOrders: json['totalPurchaseOrders'] ?? 0,
      totalSalesOrders: json['totalSalesOrders'] ?? 0,
      totalRevenue: (json['totalRevenue'] as num?)?.toDouble() ?? 0.0,
    );
  }

  /// Empty metrics for loading state
  factory DashboardMetrics.empty() => DashboardMetrics(
        products: 0,
        totalShipments: 0,
        deliveredShipments: 0,
        deliveryRate: 0,
        totalInventoryValue: 0,
        recentActivity: 0,
        totalUsers: 0,
        totalCustomers: 0,
        totalSuppliers: 0,
        totalPurchaseOrders: 0,
        totalSalesOrders: 0,
        totalRevenue: 0,
      );
}

/// Shipment analytics model
class ShipmentAnalytics {
  final int totalShipments;
  final int delivered;
  final int inTransit;
  final int pending;
  final int cancelled;
  final double deliveryRate;

  ShipmentAnalytics({
    required this.totalShipments,
    required this.delivered,
    required this.inTransit,
    required this.pending,
    required this.cancelled,
    required this.deliveryRate,
  });

  factory ShipmentAnalytics.fromJson(Map<String, dynamic> json) {
    return ShipmentAnalytics(
      totalShipments: json['totalShipments'] ?? 0,
      delivered: json['delivered'] ?? 0,
      inTransit: json['inTransit'] ?? 0,
      pending: json['pending'] ?? 0,
      cancelled: json['cancelled'] ?? 0,
      deliveryRate: (json['deliveryRate'] is String)
          ? double.tryParse(json['deliveryRate']) ?? 0.0
          : (json['deliveryRate'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

/// Analytics service — maps to BE analytics-service routes
class AnalyticsService {
  final _client = ApiClient().dio;

  /// GET /api/analytics/dashboard
  Future<DashboardMetrics> getDashboardMetrics() async {
    final response = await _client.get(ApiConfig.analyticsDashboard);
    return DashboardMetrics.fromJson(response.data['data']);
  }

  /// GET /api/analytics/shipment
  Future<ShipmentAnalytics> getShipmentAnalytics() async {
    final response = await _client.get(ApiConfig.analyticsShipment);
    return ShipmentAnalytics.fromJson(response.data['data']);
  }

  /// GET /api/analytics/inventory
  Future<Map<String, dynamic>> getInventoryAnalytics(
      {String? warehouseId}) async {
    final params = <String, dynamic>{};
    if (warehouseId != null) params['warehouseId'] = warehouseId;

    final response = await _client.get(
      ApiConfig.analyticsInventory,
      queryParameters: params,
    );
    return response.data['data'] ?? {};
  }
}
