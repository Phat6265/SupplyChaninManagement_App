import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../config/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/data_providers.dart';
import '../../models/user.dart';

/// Splash screen — checks stored auth, connects socket, routes by role
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    await Future.delayed(const Duration(milliseconds: 1500));

    if (!mounted) return;

    final authState = ref.read(authProvider);

    if (authState.isAuthenticated && authState.user != null) {
      _connectSocketAndNavigate(authState.user!);
    } else {
      // Try loading from storage
      await ref.read(authProvider.notifier).loadFromStorage();
      if (!mounted) return;

      final updatedState = ref.read(authProvider);
      if (updatedState.isAuthenticated && updatedState.user != null) {
        _connectSocketAndNavigate(updatedState.user!);
      } else {
        Navigator.of(context).pushReplacementNamed('/login');
      }
    }
  }

  /// Connect Socket.IO for realtime notifications, then navigate
  void _connectSocketAndNavigate(User user) {
    // Connect socket
    final socketService = ref.read(socketServiceProvider);
    socketService.onNotification = (notification) {
      // Inject into notification state
      ref.read(notificationProvider.notifier).addFromSocket(notification);
    };
    socketService.connect(userId: user.id, role: user.role.value);

    _navigateByRole(user.role);
  }

  void _navigateByRole(UserRole role) {
    switch (role) {
      case UserRole.staff:
      case UserRole.warehouseManager:
        Navigator.of(context).pushReplacementNamed('/staff');
        break;
      case UserRole.driver:
        Navigator.of(context).pushReplacementNamed('/driver');
        break;
      default:
        // Admin role — show staff dashboard as fallback for mobile
        Navigator.of(context).pushReplacementNamed('/staff');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.darkGradient,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo / Icon
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      blurRadius: 30,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.warehouse_rounded,
                  size: 50,
                  color: Colors.white,
                ),
              )
                  .animate()
                  .fadeIn(duration: 600.ms)
                  .scale(begin: const Offset(0.5, 0.5)),
              const SizedBox(height: 24),
              const Text(
                'SmartWarehouse',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.5,
                ),
              ).animate().fadeIn(delay: 300.ms, duration: 600.ms),
              const SizedBox(height: 8),
              const Text(
                'Supply Chain Management',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                  letterSpacing: 0.5,
                ),
              ).animate().fadeIn(delay: 500.ms, duration: 600.ms),
              const SizedBox(height: 48),
              const SizedBox(
                width: 32,
                height: 32,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppColors.primary,
                ),
              ).animate().fadeIn(delay: 700.ms),
            ],
          ),
        ),
      ),
    );
  }
}
