/// Maps to BE inventory-service Warehouse model
/// See: services/inventory-service/src/models/Warehouse.ts
class Warehouse {
  final String id;
  final String name;
  final String location;
  final String? address;
  final int capacity;
  final int currentStock;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Warehouse({
    required this.id,
    required this.name,
    required this.location,
    this.address,
    required this.capacity,
    this.currentStock = 0,
    this.createdAt,
    this.updatedAt,
  });

  double get usagePercent =>
      capacity > 0 ? (currentStock / capacity * 100) : 0;

  factory Warehouse.fromJson(Map<String, dynamic> json) {
    return Warehouse(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      location: json['location'] ?? '',
      address: json['address'],
      capacity: json['capacity'] ?? 0,
      currentStock: json['currentStock'] ?? 0,
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt']) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.tryParse(json['updatedAt']) : null,
    );
  }
}

/// Maps to BE inventory-service InventoryLog model
/// See: services/inventory-service/src/models/InventoryLog.ts
enum InventoryActionType {
  import_('import'),
  export_('export'),
  adjustment('adjustment'),
  transfer('transfer');

  final String value;
  const InventoryActionType(this.value);

  static InventoryActionType fromString(String value) {
    return InventoryActionType.values.firstWhere(
      (e) => e.value == value,
      orElse: () => InventoryActionType.import_,
    );
  }
}

class InventoryLog {
  final String id;
  final String productId;
  final String warehouseId;
  final InventoryActionType actionType;
  final int quantity;
  final int? previousQuantity;
  final int? newQuantity;
  final String? batchNumber;
  final DateTime? expirationDate;
  final String? createdBy;
  final String? notes;
  final DateTime? createdAt;

  InventoryLog({
    required this.id,
    required this.productId,
    required this.warehouseId,
    required this.actionType,
    required this.quantity,
    this.previousQuantity,
    this.newQuantity,
    this.batchNumber,
    this.expirationDate,
    this.createdBy,
    this.notes,
    this.createdAt,
  });

  factory InventoryLog.fromJson(Map<String, dynamic> json) {
    return InventoryLog(
      id: json['_id'] ?? json['id'] ?? '',
      productId: json['productId'] ?? '',
      warehouseId: json['warehouseId'] ?? '',
      actionType: InventoryActionType.fromString(json['actionType'] ?? 'import'),
      quantity: json['quantity'] ?? 0,
      previousQuantity: json['previousQuantity'],
      newQuantity: json['newQuantity'],
      batchNumber: json['batchNumber'],
      expirationDate: json['expirationDate'] != null
          ? DateTime.tryParse(json['expirationDate'])
          : null,
      createdBy: json['createdBy'],
      notes: json['notes'],
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
    );
  }
}
