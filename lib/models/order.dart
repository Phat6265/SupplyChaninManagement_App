/// Maps to BE order-service SalesOrder model
/// See: services/order-service/src/models/SalesOrder.ts
enum SalesOrderStatus {
  pending('pending'),
  confirmed('confirmed'),
  processing('processing'),
  shipped('shipped'),
  delivered('delivered'),
  cancelled('cancelled');

  final String value;
  const SalesOrderStatus(this.value);

  static SalesOrderStatus fromString(String value) {
    return SalesOrderStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => SalesOrderStatus.pending,
    );
  }
}

class OrderItem {
  final String productId;
  final int quantity;
  final double unitPrice;
  final double totalPrice;

  OrderItem({
    required this.productId,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      productId: json['productId'] ?? '',
      quantity: json['quantity'] ?? 0,
      unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0,
      totalPrice: (json['totalPrice'] as num?)?.toDouble() ?? 0,
    );
  }
}

class ShippingAddress {
  final String street;
  final String city;
  final String state;
  final String zipCode;
  final String country;

  ShippingAddress({
    required this.street,
    required this.city,
    required this.state,
    required this.zipCode,
    required this.country,
  });

  String get fullAddress => '$street, $city, $state $zipCode, $country';

  factory ShippingAddress.fromJson(Map<String, dynamic> json) {
    return ShippingAddress(
      street: json['street'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      zipCode: json['zipCode'] ?? '',
      country: json['country'] ?? '',
    );
  }
}

class SalesOrder {
  final String id;
  final String orderNumber;
  final String customerId;
  final List<OrderItem> items;
  final double totalAmount;
  final SalesOrderStatus status;
  final DateTime? expectedDeliveryDate;
  final ShippingAddress? shippingAddress;
  final String? notes;
  final String createdBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  SalesOrder({
    required this.id,
    required this.orderNumber,
    required this.customerId,
    required this.items,
    required this.totalAmount,
    required this.status,
    this.expectedDeliveryDate,
    this.shippingAddress,
    this.notes,
    required this.createdBy,
    this.createdAt,
    this.updatedAt,
  });

  factory SalesOrder.fromJson(Map<String, dynamic> json) {
    return SalesOrder(
      id: json['_id'] ?? json['id'] ?? '',
      orderNumber: json['orderNumber'] ?? '',
      customerId: json['customerId'] ?? '',
      items: (json['items'] as List?)
              ?.map((e) => OrderItem.fromJson(e))
              .toList() ??
          [],
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0,
      status: SalesOrderStatus.fromString(json['status'] ?? 'pending'),
      expectedDeliveryDate: json['expectedDeliveryDate'] != null
          ? DateTime.tryParse(json['expectedDeliveryDate'])
          : null,
      shippingAddress: json['shippingAddress'] != null
          ? ShippingAddress.fromJson(json['shippingAddress'])
          : null,
      notes: json['notes'],
      createdBy: json['createdBy'] ?? '',
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt']) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.tryParse(json['updatedAt']) : null,
    );
  }
}

/// Maps to BE order-service PurchaseOrder model
enum PurchaseOrderStatus {
  draft('draft'),
  pending('pending'),
  approved('approved'),
  received('received'),
  cancelled('cancelled');

  final String value;
  const PurchaseOrderStatus(this.value);

  static PurchaseOrderStatus fromString(String value) {
    return PurchaseOrderStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => PurchaseOrderStatus.draft,
    );
  }
}

class PurchaseOrder {
  final String id;
  final String poNumber;
  final String supplierId;
  final String warehouseId;
  final List<OrderItem> items;
  final double totalAmount;
  final PurchaseOrderStatus status;
  final DateTime? expectedDeliveryDate;
  final String? notes;
  final String createdBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  PurchaseOrder({
    required this.id,
    required this.poNumber,
    required this.supplierId,
    required this.warehouseId,
    required this.items,
    required this.totalAmount,
    required this.status,
    this.expectedDeliveryDate,
    this.notes,
    required this.createdBy,
    this.createdAt,
    this.updatedAt,
  });

  factory PurchaseOrder.fromJson(Map<String, dynamic> json) {
    return PurchaseOrder(
      id: json['_id'] ?? json['id'] ?? '',
      poNumber: json['poNumber'] ?? '',
      supplierId: json['supplierId'] ?? '',
      warehouseId: json['warehouseId'] ?? '',
      items: (json['items'] as List?)
              ?.map((e) => OrderItem.fromJson(e))
              .toList() ??
          [],
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0,
      status: PurchaseOrderStatus.fromString(json['status'] ?? 'draft'),
      expectedDeliveryDate: json['expectedDeliveryDate'] != null
          ? DateTime.tryParse(json['expectedDeliveryDate'])
          : null,
      notes: json['notes'],
      createdBy: json['createdBy'] ?? '',
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt']) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.tryParse(json['updatedAt']) : null,
    );
  }
}
