import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/api_config.dart';
import '../../config/app_theme.dart';
import '../../providers/data_providers.dart';

/// Settings screen — app info, diagnostics, connection status
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final socketService = ref.watch(socketServiceProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Settings'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── App Info ──
            _buildSectionTitle('App Information'),
            const SizedBox(height: 12),
            _buildInfoCard([
              _InfoRow(
                icon: Icons.inventory_2_rounded,
                label: 'App Name',
                value: 'SmartWarehouse',
              ),
              _InfoRow(
                icon: Icons.tag_rounded,
                label: 'Version',
                value: '1.0.0+1',
              ),
              _InfoRow(
                icon: Icons.code_rounded,
                label: 'Platform',
                value: 'Flutter',
              ),
            ]),

            const SizedBox(height: 24),

            // ── Connection ──
            _buildSectionTitle('Connection'),
            const SizedBox(height: 12),
            _buildInfoCard([
              _InfoRow(
                icon: Icons.cloud_rounded,
                label: 'API Gateway',
                value: ApiConfig.baseUrl,
              ),
              _InfoRow(
                icon: Icons.electrical_services_rounded,
                label: 'Socket.IO',
                value: ApiConfig.socketUrl,
              ),
              _InfoRow(
                icon: socketService.isConnected
                    ? Icons.wifi_rounded
                    : Icons.wifi_off_rounded,
                label: 'Realtime Status',
                value: socketService.isConnected
                    ? 'Connected'
                    : 'Disconnected',
                valueColor: socketService.isConnected
                    ? AppColors.success
                    : AppColors.error,
              ),
              _InfoRow(
                icon: Icons.timer_rounded,
                label: 'Timeout',
                value: '${ApiConfig.timeout}ms',
              ),
            ]),

            const SizedBox(height: 24),

            // ── API Endpoints ──
            _buildSectionTitle('API Endpoints'),
            const SizedBox(height: 12),
            _buildEndpointCard([
              ('Auth', ApiConfig.authLogin),
              ('Products', ApiConfig.products),
              ('Warehouses', ApiConfig.warehouses),
              ('Sales Orders', ApiConfig.salesOrders),
              ('Purchase Orders', ApiConfig.purchaseOrders),
              ('Shipments', ApiConfig.shipments),
              ('Notifications', ApiConfig.notifications),
              ('Analytics', ApiConfig.analyticsDashboard),
            ]),

            const SizedBox(height: 24),

            // ── About ──
            _buildSectionTitle('About'),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: AppColors.border, width: 0.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'SmartWarehouse — Supply Chain Management',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Ứng dụng quản lý chuỗi cung ứng dành cho Staff và Driver. '
                    'Quản lý kho, đơn hàng, vận chuyển, và theo dõi thời gian thực.',
                    style: TextStyle(
                        fontSize: 12, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary
                              .withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'Microservices',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.accent
                              .withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'Node.js + Flutter',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.accent,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.info
                              .withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'Socket.IO',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.info,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _buildInfoCard(List<_InfoRow> rows) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        children: rows.asMap().entries.map((entry) {
          final i = entry.key;
          final row = entry.value;
          return Column(
            children: [
              if (i > 0)
                const Divider(color: AppColors.border, height: 16),
              Row(
                children: [
                  Icon(row.icon, size: 18, color: AppColors.textMuted),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      row.label,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textMuted),
                    ),
                  ),
                  Flexible(
                    child: Text(
                      row.value,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color:
                            row.valueColor ?? AppColors.textPrimary,
                      ),
                      textAlign: TextAlign.end,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEndpointCard(List<(String, String)> endpoints) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        children: endpoints.asMap().entries.map((entry) {
          final i = entry.key;
          final (name, path) = entry.value;
          return Column(
            children: [
              if (i > 0)
                const Divider(color: AppColors.border, height: 12),
              Row(
                children: [
                  SizedBox(
                    width: 110,
                    child: Text(
                      name,
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.textMuted),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      path,
                      style: const TextStyle(
                        fontSize: 11,
                        fontFamily: 'monospace',
                        color: AppColors.textSecondary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _InfoRow {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });
}
