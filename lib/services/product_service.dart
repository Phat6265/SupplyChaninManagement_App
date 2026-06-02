import '../config/api_config.dart';
import '../core/network/api_client.dart';
import '../models/product.dart';

/// Product service — maps to BE product-service routes
class ProductService {
  final _client = ApiClient().dio;

  /// GET /api/products
  Future<List<Product>> getAll({int page = 1, int limit = 20, String? search}) async {
    final params = <String, dynamic>{
      'page': page,
      'limit': limit,
    };
    if (search != null && search.isNotEmpty) params['search'] = search;

    final response = await _client.get(
      ApiConfig.products,
      queryParameters: params,
    );

    final data = response.data['data'];
    if (data is List) {
      return data.map((e) => Product.fromJson(e)).toList();
    }
    // Paginated format: { data: [...], meta: {...} }
    if (data is Map && data['data'] is List) {
      return (data['data'] as List).map((e) => Product.fromJson(e)).toList();
    }
    return [];
  }

  /// GET /api/products/:id
  Future<Product> getById(String id) async {
    final response = await _client.get('${ApiConfig.products}/$id');
    return Product.fromJson(response.data['data']);
  }

  /// GET /api/products/barcode/:barcode
  Future<Product?> getByBarcode(String barcode) async {
    try {
      final response = await _client.get('${ApiConfig.products}/barcode/$barcode');
      return Product.fromJson(response.data['data']);
    } catch (e) {
      return null;
    }
  }

  /// GET /api/categories
  Future<List<Category>> getCategories() async {
    final response = await _client.get(ApiConfig.categories);
    final data = response.data['data'];
    if (data is List) {
      return data.map((e) => Category.fromJson(e)).toList();
    }
    if (data is Map && data['data'] is List) {
      return (data['data'] as List).map((e) => Category.fromJson(e)).toList();
    }
    return [];
  }
}
