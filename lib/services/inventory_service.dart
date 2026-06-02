import '../config/api_config.dart';
import '../core/network/api_client.dart';
import '../models/warehouse.dart';

/// Inventory & Warehouse service — maps to BE inventory-service routes
class InventoryService {
  final _client = ApiClient().dio;

  // ── Stock Operations ────────────────────────────────────────────────────

  /// POST /api/inventory/import
  Future<void> importStock({
    required String productId,
    required String warehouseId,
    required int quantity,
    String? batchNumber,
    DateTime? expirationDate,
    String? notes,
  }) async {
    await _client.post(ApiConfig.inventoryImport, data: {
      'productId': productId,
      'warehouseId': warehouseId,
      'quantity': quantity,
      if (batchNumber != null) 'batchNumber': batchNumber,
      if (expirationDate != null)
        'expirationDate': expirationDate.toIso8601String(),
      if (notes != null) 'notes': notes,
    });
  }

  /// POST /api/inventory/export
  Future<void> exportStock({
    required String productId,
    required String warehouseId,
    required int quantity,
    String? notes,
  }) async {
    await _client.post(ApiConfig.inventoryExport, data: {
      'productId': productId,
      'warehouseId': warehouseId,
      'quantity': quantity,
      if (notes != null) 'notes': notes,
    });
  }

  /// POST /api/inventory/adjust
  Future<void> adjustStock({
    required String productId,
    required String warehouseId,
    required int quantity,
    String? notes,
  }) async {
    await _client.post(ApiConfig.inventoryAdjust, data: {
      'productId': productId,
      'warehouseId': warehouseId,
      'quantity': quantity,
      if (notes != null) 'notes': notes,
    });
  }

  // ── Query Operations ──────────────────────────────────────────────────

  /// GET /api/inventory/logs
  Future<List<InventoryLog>> getLogs({
    String? productId,
    String? warehouseId,
    int page = 1,
    int limit = 20,
  }) async {
    final params = <String, dynamic>{
      'page': page,
      'limit': limit,
    };
    if (productId != null) params['productId'] = productId;
    if (warehouseId != null) params['warehouseId'] = warehouseId;

    final response = await _client.get(
      ApiConfig.inventoryLogs,
      queryParameters: params,
    );
    final data = response.data['data'];
    if (data is List) {
      return data.map((e) => InventoryLog.fromJson(e)).toList();
    }
    if (data is Map && data['data'] is List) {
      return (data['data'] as List)
          .map((e) => InventoryLog.fromJson(e))
          .toList();
    }
    return [];
  }

  /// GET /api/inventory/warehouse/:warehouseId
  Future<dynamic> getWarehouseInventory(String warehouseId) async {
    final response =
        await _client.get(ApiConfig.inventoryWarehouse(warehouseId));
    return response.data['data'];
  }

  // ── Warehouse CRUD ────────────────────────────────────────────────────

  /// GET /api/warehouses
  Future<List<Warehouse>> getAllWarehouses() async {
    final response = await _client.get(ApiConfig.warehouses);
    final data = response.data['data'];
    if (data is List) {
      return data.map((e) => Warehouse.fromJson(e)).toList();
    }
    if (data is Map && data['data'] is List) {
      return (data['data'] as List)
          .map((e) => Warehouse.fromJson(e))
          .toList();
    }
    return [];
  }

  /// GET /api/warehouses/:id
  Future<Warehouse> getWarehouseById(String id) async {
    final response = await _client.get(ApiConfig.warehouseById(id));
    return Warehouse.fromJson(response.data['data']);
  }
}
