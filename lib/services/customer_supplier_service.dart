import '../config/api_config.dart';
import '../core/network/api_client.dart';
import '../models/customer_supplier.dart';

/// Customer & Supplier service — maps to BE order-service routes
class CustomerSupplierService {
  final _client = ApiClient().dio;

  // ── Customers ────────────────────────────────────────────────────────────

  /// GET /api/customers
  Future<List<Customer>> getCustomers({
    int page = 1,
    int limit = 50,
    String? search,
  }) async {
    final params = <String, dynamic>{'page': page, 'limit': limit};
    if (search != null && search.isNotEmpty) params['search'] = search;

    final response = await _client.get(
      ApiConfig.customers,
      queryParameters: params,
    );
    final data = response.data['data'];
    if (data is List) {
      return data.map((e) => Customer.fromJson(e)).toList();
    }
    if (data is Map && data['data'] is List) {
      return (data['data'] as List)
          .map((e) => Customer.fromJson(e))
          .toList();
    }
    return [];
  }

  /// GET /api/customers/:id
  Future<Customer> getCustomerById(String id) async {
    final response = await _client.get(ApiConfig.customerById(id));
    return Customer.fromJson(response.data['data']);
  }

  /// POST /api/customers
  Future<Customer> createCustomer(Map<String, dynamic> data) async {
    final response = await _client.post(ApiConfig.customers, data: data);
    return Customer.fromJson(response.data['data']);
  }

  // ── Suppliers ────────────────────────────────────────────────────────────

  /// GET /api/suppliers
  Future<List<Supplier>> getSuppliers({
    int page = 1,
    int limit = 50,
    String? search,
  }) async {
    final params = <String, dynamic>{'page': page, 'limit': limit};
    if (search != null && search.isNotEmpty) params['search'] = search;

    final response = await _client.get(
      ApiConfig.suppliers,
      queryParameters: params,
    );
    final data = response.data['data'];
    if (data is List) {
      return data.map((e) => Supplier.fromJson(e)).toList();
    }
    if (data is Map && data['data'] is List) {
      return (data['data'] as List)
          .map((e) => Supplier.fromJson(e))
          .toList();
    }
    return [];
  }

  /// GET /api/suppliers/:id
  Future<Supplier> getSupplierById(String id) async {
    final response = await _client.get(ApiConfig.supplierById(id));
    return Supplier.fromJson(response.data['data']);
  }

  /// POST /api/suppliers
  Future<Supplier> createSupplier(Map<String, dynamic> data) async {
    final response = await _client.post(ApiConfig.suppliers, data: data);
    return Supplier.fromJson(response.data['data']);
  }
}
