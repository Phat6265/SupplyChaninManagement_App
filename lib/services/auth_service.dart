import '../config/api_config.dart';
import '../core/network/api_client.dart';
import '../models/user.dart';

/// Auth service — maps to BE auth-service routes
class AuthService {
  final _client = ApiClient().dio;

  /// POST /api/auth/login → { user, accessToken, refreshToken }
  Future<LoginResponse> login(String email, String password) async {
    final response = await _client.post(
      ApiConfig.authLogin,
      data: {'email': email, 'password': password},
    );
    return LoginResponse.fromJson(response.data['data']);
  }

  /// POST /api/auth/refresh-token → { accessToken }
  Future<String> refreshToken(String refreshToken) async {
    final response = await _client.post(
      ApiConfig.authRefreshToken,
      data: {'refreshToken': refreshToken},
    );
    return response.data['data']['accessToken'];
  }

  /// GET /api/auth/profile
  Future<User> getProfile() async {
    final response = await _client.get(ApiConfig.authProfile);
    return User.fromJson(response.data['data']);
  }

  /// PUT /api/auth/profile
  Future<User> updateProfile({
    String? firstName,
    String? lastName,
    String? phone,
  }) async {
    final data = <String, dynamic>{};
    if (firstName != null) data['firstName'] = firstName;
    if (lastName != null) data['lastName'] = lastName;
    if (phone != null) data['phone'] = phone;

    final response = await _client.put(ApiConfig.authProfile, data: data);
    return User.fromJson(response.data['data']);
  }

  /// PUT /api/auth/change-password
  Future<void> changePassword(
      String currentPassword, String newPassword) async {
    await _client.put(
      ApiConfig.authChangePassword,
      data: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      },
    );
  }
}
