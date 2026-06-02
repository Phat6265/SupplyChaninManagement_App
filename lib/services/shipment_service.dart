import '../config/api_config.dart';
import '../core/network/api_client.dart';
import '../models/shipment.dart';

/// Shipment service — maps to BE shipment-service routes
/// Used by both Staff (manage) and Driver (deliver)
class ShipmentService {
  final _client = ApiClient().dio;

  /// GET /api/shipments
  Future<List<Shipment>> getAll({int page = 1, int limit = 20}) async {
    final response = await _client.get(
      ApiConfig.shipments,
      queryParameters: {'page': page, 'limit': limit},
    );
    final data = response.data['data'];
    // Response format: { data: { data: [...], page, limit } }
    if (data is Map && data['data'] is List) {
      return (data['data'] as List)
          .map((e) => Shipment.fromJson(e))
          .toList();
    }
    if (data is List) {
      return data.map((e) => Shipment.fromJson(e)).toList();
    }
    return [];
  }

  /// GET /api/shipments/:id
  Future<Shipment> getById(String id) async {
    final response = await _client.get(ApiConfig.shipmentById(id));
    return Shipment.fromJson(response.data['data']);
  }

  /// GET /api/shipments/code/:code
  Future<Shipment> getByCode(String code) async {
    final response = await _client.get(ApiConfig.shipmentByCode(code));
    return Shipment.fromJson(response.data['data']);
  }

  /// GET /api/shipments/status/:status
  Future<List<Shipment>> getByStatus(String status,
      {int page = 1, int limit = 20}) async {
    final response = await _client.get(
      ApiConfig.shipmentsByStatus(status),
      queryParameters: {'page': page, 'limit': limit},
    );
    final data = response.data['data'];
    if (data is Map && data['data'] is List) {
      return (data['data'] as List)
          .map((e) => Shipment.fromJson(e))
          .toList();
    }
    if (data is List) {
      return data.map((e) => Shipment.fromJson(e)).toList();
    }
    return [];
  }

  /// POST /api/shipments — Staff creates a new shipment
  Future<Shipment> createShipment({
    required String shipmentCode,
    required String originWarehouseId,
    String? destinationWarehouseId,
    String? salesOrderId,
    String? customerId,
    required List<Map<String, dynamic>> items,
    DateTime? eta,
  }) async {
    final data = <String, dynamic>{
      'shipmentCode': shipmentCode,
      'originWarehouseId': originWarehouseId,
      'items': items,
    };
    if (destinationWarehouseId != null) {
      data['destinationWarehouseId'] = destinationWarehouseId;
    }
    if (salesOrderId != null) data['salesOrderId'] = salesOrderId;
    if (customerId != null) data['customerId'] = customerId;
    if (eta != null) data['eta'] = eta.toIso8601String();

    final response = await _client.post(ApiConfig.shipments, data: data);
    return Shipment.fromJson(response.data['data']);
  }

  /// PATCH /api/shipments/:id/status
  /// Used by driver to update: pending → in_transit → delivered
  Future<Shipment> updateStatus(String id, ShipmentStatus status) async {
    final response = await _client.patch(
      ApiConfig.shipmentStatus(id),
      data: {'status': status.value},
    );
    return Shipment.fromJson(response.data['data']);
  }

  /// PATCH /api/shipments/:id/location
  /// Used by driver to send GPS position
  Future<Shipment> updateLocation(
      String id, double latitude, double longitude) async {
    final response = await _client.patch(
      ApiConfig.shipmentLocation(id),
      data: {'latitude': latitude, 'longitude': longitude},
    );
    return Shipment.fromJson(response.data['data']);
  }

  /// PATCH /api/shipments/:id/driver — Staff assigns a driver
  Future<Shipment> assignDriver(String id, String driverId) async {
    final response = await _client.patch(
      ApiConfig.shipmentAssignDriver(id),
      data: {'driverId': driverId},
    );
    return Shipment.fromJson(response.data['data']);
  }

  /// PUT /api/shipments/:id — Staff updates shipment fields
  Future<Shipment> updateShipment(
      String id, Map<String, dynamic> data) async {
    final response = await _client.put(
      ApiConfig.shipmentById(id),
      data: data,
    );
    return Shipment.fromJson(response.data['data']);
  }

  /// DELETE /api/shipments/:id — Staff deletes a shipment
  Future<void> deleteShipment(String id) async {
    await _client.delete(ApiConfig.shipmentById(id));
  }
}
