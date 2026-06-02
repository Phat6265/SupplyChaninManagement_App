/// Generic API response wrapper — matches BE response format:
/// { success: bool, message: string, data: T, timestamp: string }
class ApiResponse<T> {
  final bool success;
  final String message;
  final T? data;
  final String? timestamp;

  ApiResponse({
    required this.success,
    required this.message,
    this.data,
    this.timestamp,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? fromJsonT,
  ) {
    return ApiResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null && fromJsonT != null
          ? fromJsonT(json['data'])
          : json['data'] as T?,
      timestamp: json['timestamp'],
    );
  }
}

/// Paginated response — matches BE { data: [...], meta: { total, page, limit, totalPages } }
class PaginatedData<T> {
  final List<T> data;
  final PaginationMeta meta;

  PaginatedData({required this.data, required this.meta});

  factory PaginatedData.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonT,
  ) {
    final rawData = json['data'] as List? ?? [];
    return PaginatedData(
      data: rawData.map((e) => fromJsonT(e as Map<String, dynamic>)).toList(),
      meta: json['meta'] != null
          ? PaginationMeta.fromJson(json['meta'])
          : PaginationMeta(total: rawData.length, page: 1, limit: 20, totalPages: 1),
    );
  }
}

class PaginationMeta {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  PaginationMeta({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory PaginationMeta.fromJson(Map<String, dynamic> json) {
    return PaginationMeta(
      total: json['total'] ?? 0,
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 20,
      totalPages: json['totalPages'] ?? 1,
    );
  }
}
