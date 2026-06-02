/// Custom API exceptions for consistent error handling
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic data;

  ApiException({required this.message, this.statusCode, this.data});

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class UnauthorizedException extends ApiException {
  UnauthorizedException({String message = 'Unauthorized'})
      : super(message: message, statusCode: 401);
}

class ForbiddenException extends ApiException {
  ForbiddenException({String message = 'Insufficient permissions'})
      : super(message: message, statusCode: 403);
}

class NotFoundException extends ApiException {
  NotFoundException({String message = 'Not found'})
      : super(message: message, statusCode: 404);
}

class ValidationException extends ApiException {
  final List<dynamic>? errors;

  ValidationException({String message = 'Validation failed', this.errors})
      : super(message: message, statusCode: 400);
}

class NetworkException extends ApiException {
  NetworkException({String message = 'Network error. Please check your connection.'})
      : super(message: message, statusCode: null);
}

class ServerException extends ApiException {
  ServerException({String message = 'Internal server error'})
      : super(message: message, statusCode: 500);
}

class TimeoutException extends ApiException {
  TimeoutException({String message = 'Request timed out'})
      : super(message: message, statusCode: 408);
}
