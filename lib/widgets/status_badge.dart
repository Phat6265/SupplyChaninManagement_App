import 'package:flutter/material.dart';
import '../config/app_theme.dart';

/// Status badge widget — colored chip based on status value
/// Mirrors FE StatusBadge component
class StatusBadge extends StatelessWidget {
  final String status;
  final double fontSize;

  const StatusBadge({super.key, required this.status, this.fontSize = 11});

  @override
  Widget build(BuildContext context) {
    final config = _getConfig(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: config.color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: config.color.withValues(alpha: 0.3), width: 0.5),
      ),
      child: Text(
        config.label,
        style: TextStyle(
          color: config.color,
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.3,
        ),
      ),
    );
  }

  static _StatusConfig _getConfig(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return _StatusConfig('Pending', AppColors.pending);
      case 'confirmed':
        return _StatusConfig('Confirmed', AppColors.confirmed);
      case 'processing':
        return _StatusConfig('Processing', AppColors.processing);
      case 'shipped':
        return _StatusConfig('Shipped', AppColors.shipped);
      case 'in_transit':
        return _StatusConfig('In Transit', AppColors.inTransit);
      case 'delivered':
        return _StatusConfig('Delivered', AppColors.delivered);
      case 'cancelled':
        return _StatusConfig('Cancelled', AppColors.cancelled);
      case 'draft':
        return _StatusConfig('Draft', AppColors.textMuted);
      case 'approved':
        return _StatusConfig('Approved', AppColors.success);
      case 'received':
        return _StatusConfig('Received', AppColors.delivered);
      case 'rejected':
        return _StatusConfig('Rejected', AppColors.error);
      case 'completed':
        return _StatusConfig('Completed', AppColors.success);
      case 'import':
        return _StatusConfig('Import', AppColors.success);
      case 'export':
        return _StatusConfig('Export', AppColors.warning);
      case 'adjustment':
        return _StatusConfig('Adjust', AppColors.info);
      case 'transfer':
        return _StatusConfig('Transfer', AppColors.accent);
      default:
        return _StatusConfig(status, AppColors.textSecondary);
    }
  }
}

class _StatusConfig {
  final String label;
  final Color color;
  _StatusConfig(this.label, this.color);
}
