import '../config/api_config.dart';
import '../core/network/api_client.dart';
import '../models/order.dart';

/// Order service — maps to BE order-service routes
class OrderService {
  final _client = ApiClient().dio;

  // ── Sales Orders ─────────────────────────────────────────────────────────

  /// GET /api/sales-orders
  Future<List<SalesOrder>> getSalesOrders({
    int page = 1,
    int limit = 20,
    String? status,
  }) async {
    final params = <String, dynamic>{
      'page': page,
      'limit': limit,
    };
    if (status != null) params['status'] = status;

    final response = await _client.get(
      ApiConfig.salesOrders,
      queryParameters: params,
    );
    final data = response.data['data'];
    if (data is List) {
      return data.map((e) => SalesOrder.fromJson(e)).toList();
    }
    if (data is Map && data['data'] is List) {
      return (data['data'] as List)
          .map((e) => SalesOrder.fromJson(e))
          .toList();
    }
    return [];
  }

  /// GET /api/sales-orders/:id
  Future<SalesOrder> getSalesOrderById(String id) async {
    final response = await _client.get(ApiConfig.salesOrderById(id));
    return SalesOrder.fromJson(response.data['data']);
  }

  /// POST /api/sales-orders
  Future<SalesOrder> createSalesOrder({
    required String customerId,
    required List<Map<String, dynamic>> items,
    DateTime? expectedDeliveryDate,
    Map<String, String>? shippingAddress,
    String? notes,
  }) async {
    final data = <String, dynamic>{
      'customerId': customerId,
      'items': items,
    };
    if (expectedDeliveryDate != null) {
      data['expectedDeliveryDate'] = expectedDeliveryDate.toIso8601String();
    }
    if (shippingAddress != null) data['shippingAddress'] = shippingAddress;
    if (notes != null && notes.isNotEmpty) data['notes'] = notes;

    final response = await _client.post(ApiConfig.salesOrders, data: data);
    return SalesOrder.fromJson(response.data['data']);
  }

  /// PATCH /api/sales-orders/:id/status
  Future<SalesOrder> updateSalesOrderStatus(
      String id, String status) async {
    final response = await _client.patch(
      ApiConfig.salesOrderStatus(id),
      data: {'status': status},
    );
    return SalesOrder.fromJson(response.data['data']);
  }

  // ── Purchase Orders ──────────────────────────────────────────────────────

  /// GET /api/purchase-orders
  Future<List<PurchaseOrder>> getPurchaseOrders({
    int page = 1,
    int limit = 20,
    String? status,
  }) async {
    final params = <String, dynamic>{
      'page': page,
      'limit': limit,
    };
    if (status != null) params['status'] = status;

    final response = await _client.get(
      ApiConfig.purchaseOrders,
      queryParameters: params,
    );
    final data = response.data['data'];
    if (data is List) {
      return data.map((e) => PurchaseOrder.fromJson(e)).toList();
    }
    if (data is Map && data['data'] is List) {
      return (data['data'] as List)
          .map((e) => PurchaseOrder.fromJson(e))
          .toList();
    }
    return [];
  }

  /// GET /api/purchase-orders/:id
  Future<PurchaseOrder> getPurchaseOrderById(String id) async {
    final response = await _client.get(ApiConfig.purchaseOrderById(id));
    return PurchaseOrder.fromJson(response.data['data']);
  }

  /// POST /api/purchase-orders
  Future<PurchaseOrder> createPurchaseOrder({
    required String supplierId,
    required String warehouseId,
    required List<Map<String, dynamic>> items,
    DateTime? expectedDeliveryDate,
    String? notes,
  }) async {
    final data = <String, dynamic>{
      'supplierId': supplierId,
      'warehouseId': warehouseId,
      'items': items,
    };
    if (expectedDeliveryDate != null) {
      data['expectedDeliveryDate'] = expectedDeliveryDate.toIso8601String();
    }
    if (notes != null && notes.isNotEmpty) data['notes'] = notes;

    final response = await _client.post(ApiConfig.purchaseOrders, data: data);
    return PurchaseOrder.fromJson(response.data['data']);
  }

  /// PATCH /api/purchase-orders/:id/status
  Future<PurchaseOrder> updatePurchaseOrderStatus(
      String id, String status) async {
    final response = await _client.patch(
      ApiConfig.purchaseOrderStatus(id),
      data: {'status': status},
    );
    return PurchaseOrder.fromJson(response.data['data']);
  }
}

