import 'package:dio/dio.dart';
import '../../config/api_config.dart';
import '../storage/secure_storage.dart';
import 'api_exceptions.dart';

/// Dio HTTP Client with auth interceptors — mirrors FE api.ts behavior
class ApiClient {
  static ApiClient? _instance;
  late Dio _dio;

  Dio get dio => _dio;

  ApiClient._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: const Duration(milliseconds: ApiConfig.timeout),
        receiveTimeout: const Duration(milliseconds: ApiConfig.timeout),
        sendTimeout: const Duration(milliseconds: ApiConfig.timeout),
        headers: {
          'Content-Type': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(_AuthInterceptor());
    _dio.interceptors.add(_ErrorInterceptor());
  }

  factory ApiClient() {
    _instance ??= ApiClient._internal();
    return _instance!;
  }

  /// Update base URL (e.g. from settings)
  void updateBaseUrl(String newUrl) {
    _dio.options.baseUrl = newUrl;
  }

  /// Reset singleton (for testing or logout)
  static void reset() {
    _instance = null;
  }
}

/// Interceptor that auto-injects Bearer token — mirrors FE api.ts request interceptor
class _AuthInterceptor extends Interceptor {
  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Skip auth for login and refresh endpoints
    final noAuthPaths = [
      ApiConfig.authLogin,
      ApiConfig.authRefreshToken,
    ];

    if (!noAuthPaths.any((path) => options.path.contains(path))) {
      final token = await SecureStorage.getAccessToken();
      if (token != null) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }

    handler.next(options);
  }
}

/// Error interceptor — mirrors FE api.ts response interceptor (401 handling)
class _ErrorInterceptor extends Interceptor {
  bool _isRefreshing = false;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401 && !_isRefreshing) {
      _isRefreshing = true;
      try {
        // Try refreshing the token
        final refreshToken = await SecureStorage.getRefreshToken();
        if (refreshToken != null) {
          final response = await Dio(BaseOptions(
            baseUrl: ApiClient().dio.options.baseUrl,
          )).post(
            ApiConfig.authRefreshToken,
            data: {'refreshToken': refreshToken},
          );

          if (response.data['success'] == true) {
            final newAccessToken = response.data['data']['accessToken'];
            await SecureStorage.saveAccessToken(newAccessToken);

            // Retry the original request
            err.requestOptions.headers['Authorization'] =
                'Bearer $newAccessToken';
            final retryResponse = await ApiClient().dio.fetch(err.requestOptions);
            _isRefreshing = false;
            return handler.resolve(retryResponse);
          }
        }

        // Refresh failed — clear auth
        await SecureStorage.clearAuth();
        _isRefreshing = false;
        return handler.reject(err);
      } catch (_) {
        await SecureStorage.clearAuth();
        _isRefreshing = false;
        return handler.reject(err);
      }
    }

    // Convert DioException to custom ApiException
    final apiException = _mapDioError(err);
    handler.reject(
      DioException(
        requestOptions: err.requestOptions,
        error: apiException,
        response: err.response,
        type: err.type,
      ),
    );
  }

  ApiException _mapDioError(DioException err) {
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return TimeoutException();
      case DioExceptionType.connectionError:
        return NetworkException();
      case DioExceptionType.badResponse:
        final statusCode = err.response?.statusCode;
        final data = err.response?.data;
        final message = data is Map<String, dynamic>
            ? (data['message'] ?? 'Unknown error')
            : (data is String ? 'Server error: $statusCode' : 'Unknown error');
        
        final errors = data is Map<String, dynamic> ? data['errors'] : null;

        switch (statusCode) {
          case 400:
            return ValidationException(
              message: message,
              errors: errors,
            );
          case 401:
            return UnauthorizedException(message: message);
          case 403:
            return ForbiddenException(message: message);
          case 404:
            return NotFoundException(message: message);
          case 500:
            return ServerException(message: message);
          default:
            return ApiException(message: message, statusCode: statusCode);
        }
      default:
        return ApiException(message: err.message ?? 'Unknown error');
    }
  }
}
