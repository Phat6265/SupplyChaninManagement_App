/// Maps to BE order-service Customer model
class Customer {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String? companyName;
  final String? taxId;
  final CustomerAddress? address;
  final bool isActive;
  final DateTime? createdAt;

  Customer({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.companyName,
    this.taxId,
    this.address,
    this.isActive = true,
    this.createdAt,
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      companyName: json['companyName'],
      taxId: json['taxId'],
      address: json['address'] != null
          ? CustomerAddress.fromJson(json['address'])
          : null,
      isActive: json['isActive'] ?? true,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
    );
  }
}

/// Maps to BE order-service Supplier model
class Supplier {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String? taxId;
  final int rating;
  final CustomerAddress? address;
  final bool isActive;
  final DateTime? createdAt;

  Supplier({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.taxId,
    this.rating = 5,
    this.address,
    this.isActive = true,
    this.createdAt,
  });

  factory Supplier.fromJson(Map<String, dynamic> json) {
    return Supplier(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      taxId: json['taxId'],
      rating: json['rating'] ?? 5,
      address: json['address'] != null
          ? CustomerAddress.fromJson(json['address'])
          : null,
      isActive: json['isActive'] ?? true,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
    );
  }
}

/// Shared address model for Customer/Supplier
class CustomerAddress {
  final String street;
  final String city;
  final String state;
  final String zipCode;
  final String country;

  CustomerAddress({
    required this.street,
    required this.city,
    required this.state,
    required this.zipCode,
    required this.country,
  });

  String get fullAddress => '$street, $city, $state $zipCode, $country';

  factory CustomerAddress.fromJson(Map<String, dynamic> json) {
    return CustomerAddress(
      street: json['street'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      zipCode: json['zipCode'] ?? '',
      country: json['country'] ?? '',
    );
  }

  Map<String, String> toJson() => {
        'street': street,
        'city': city,
        'state': state,
        'zipCode': zipCode,
        'country': country,
      };
}
