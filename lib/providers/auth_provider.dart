import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../core/storage/secure_storage.dart';
import '../core/network/api_client.dart';

/// Auth state — mirrors FE authStore.ts
class AuthState {
  final User? user;
  final bool isAuthenticated;
  final bool isLoading;
  final String? error;

  const AuthState({
    this.user,
    this.isAuthenticated = false,
    this.isLoading = false,
    this.error,
  });

  AuthState copyWith({
    User? user,
    bool? isAuthenticated,
    bool? isLoading,
    String? error,
    bool clearError = false,
    bool clearUser = false,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthService _authService;

  AuthNotifier(this._authService) : super(const AuthState());

  /// Try to restore session from secure storage
  Future<void> loadFromStorage() async {
    final token = await SecureStorage.getAccessToken();
    final userStr = await SecureStorage.getUserData();

    if (token != null && userStr != null) {
      try {
        final user = User.fromJson(jsonDecode(userStr));
        state = AuthState(
          user: user,
          isAuthenticated: true,
        );
      } catch (_) {
        await SecureStorage.clearAuth();
      }
    }
  }

  /// Login — mirrors FE authStore.login
  Future<void> login(String email, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final loginResponse = await _authService.login(email, password);

      // Save tokens and user to secure storage
      await SecureStorage.saveAccessToken(loginResponse.accessToken);
      await SecureStorage.saveRefreshToken(loginResponse.refreshToken);
      await SecureStorage.saveUserData(
          jsonEncode(loginResponse.user.toJson()));

      state = AuthState(
        user: loginResponse.user,
        isAuthenticated: true,
        isLoading: false,
      );
    } catch (e) {
      String message = 'Login failed';
      if (e is Exception) {
        message = e.toString().replaceAll('Exception: ', '');
      }
      state = state.copyWith(isLoading: false, error: message);
      rethrow;
    }
  }

  /// Logout — mirrors FE authStore.logout
  Future<void> logout() async {
    await SecureStorage.clearAuth();
    ApiClient.reset();
    state = const AuthState();
  }

  /// Refresh profile from API
  Future<void> refreshProfile() async {
    try {
      final user = await _authService.getProfile();
      await SecureStorage.saveUserData(jsonEncode(user.toJson()));
      state = state.copyWith(user: user);
    } catch (_) {
      // Silently fail — profile refresh is not critical
    }
  }

  /// Update profile
  Future<void> updateProfile({
    String? firstName,
    String? lastName,
    String? phone,
  }) async {
    state = state.copyWith(isLoading: true);
    try {
      final user = await _authService.updateProfile(
        firstName: firstName,
        lastName: lastName,
        phone: phone,
      );
      await SecureStorage.saveUserData(jsonEncode(user.toJson()));
      state = state.copyWith(user: user, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      rethrow;
    }
  }

  /// Change password
  Future<void> changePassword(
      String currentPassword, String newPassword) async {
    state = state.copyWith(isLoading: true);
    try {
      await _authService.changePassword(currentPassword, newPassword);
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      rethrow;
    }
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }
}

// ── Providers ──────────────────────────────────────────────────────────────
final authServiceProvider = Provider((ref) => AuthService());

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.read(authServiceProvider));
});
