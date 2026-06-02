/// Maps to BE shipment-service Shipment model
/// See: services/shipment-service/src/models/Shipment.ts
enum ShipmentStatus {
  pending('pending'),
  inTransit('in_transit'),
  delivered('delivered'),
  cancelled('cancelled');

  final String value;
  const ShipmentStatus(this.value);

  static ShipmentStatus fromString(String value) {
    return ShipmentStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => ShipmentStatus.pending,
    );
  }

  String get displayName {
    switch (this) {
      case ShipmentStatus.pending:
        return 'Pending';
      case ShipmentStatus.inTransit:
        return 'In Transit';
      case ShipmentStatus.delivered:
        return 'Delivered';
      case ShipmentStatus.cancelled:
        return 'Cancelled';
    }
  }
}

class ShipmentItem {
  final String productId;
  final int quantity;

  ShipmentItem({required this.productId, required this.quantity});

  factory ShipmentItem.fromJson(Map<String, dynamic> json) {
    return ShipmentItem(
      productId: json['productId'] ?? '',
      quantity: json['quantity'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'productId': productId,
        'quantity': quantity,
      };
}

class Shipment {
  final String id;
  final String shipmentCode;
  final String originWarehouseId;
  final String? destinationWarehouseId;
  final String? salesOrderId;
  final String? customerId;
  final ShipmentStatus status;
  final String? driverId;
  final double? latitude;
  final double? longitude;
  final DateTime? eta;
  final List<ShipmentItem> items;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Shipment({
    required this.id,
    required this.shipmentCode,
    required this.originWarehouseId,
    this.destinationWarehouseId,
    this.salesOrderId,
    this.customerId,
    required this.status,
    this.driverId,
    this.latitude,
    this.longitude,
    this.eta,
    required this.items,
    this.createdAt,
    this.updatedAt,
  });

  bool get hasLocation => latitude != null && longitude != null;

  bool get isActive =>
      status == ShipmentStatus.pending || status == ShipmentStatus.inTransit;

  factory Shipment.fromJson(Map<String, dynamic> json) {
    return Shipment(
      id: json['_id'] ?? json['id'] ?? '',
      shipmentCode: json['shipmentCode'] ?? '',
      originWarehouseId: json['originWarehouseId'] ?? '',
      destinationWarehouseId: json['destinationWarehouseId'],
      salesOrderId: json['salesOrderId'] is Map
          ? json['salesOrderId']['_id']
          : json['salesOrderId'],
      customerId: json['customerId'] is Map
          ? json['customerId']['_id']
          : json['customerId'],
      status: ShipmentStatus.fromString(json['status'] ?? 'pending'),
      driverId: json['driverId'],
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      eta: json['eta'] != null ? DateTime.tryParse(json['eta']) : null,
      items: (json['items'] as List?)
              ?.map((e) => ShipmentItem.fromJson(e))
              .toList() ??
          [],
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'])
          : null,
    );
  }
}
