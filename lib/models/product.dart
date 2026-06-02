/// Maps to BE product-service Product model
/// See: services/product-service/src/models/Product.ts
class Product {
  final String id;
  final String name;
  final String sku;
  final String barcode;
  final String categoryId;
  final String? description;
  final double? price;
  final String? unit;
  final String? imageUrl;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Product({
    required this.id,
    required this.name,
    required this.sku,
    required this.barcode,
    required this.categoryId,
    this.description,
    this.price,
    this.unit,
    this.imageUrl,
    this.createdAt,
    this.updatedAt,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      sku: json['sku'] ?? '',
      barcode: json['barcode'] ?? '',
      categoryId: json['categoryId'] ?? '',
      description: json['description'],
      price: (json['price'] as num?)?.toDouble(),
      unit: json['unit'],
      imageUrl: json['imageUrl'],
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt']) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.tryParse(json['updatedAt']) : null,
    );
  }
}

/// Maps to BE product-service Category model
class Category {
  final String id;
  final String name;
  final String? description;
  final String? parentId;
  final bool isActive;

  Category({
    required this.id,
    required this.name,
    this.description,
    this.parentId,
    this.isActive = true,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'],
      parentId: json['parentId'],
      isActive: json['isActive'] ?? true,
    );
  }
}
