import '../config/api_config.dart';
import '../core/network/api_client.dart';
import '../models/notification_model.dart';

/// Notification service — maps to BE notification-service routes
class NotificationService {
  final _client = ApiClient().dio;

  /// GET /api/notifications
  Future<List<AppNotification>> getAll() async {
    final response = await _client.get(ApiConfig.notifications);
    final data = response.data['data'];
    if (data is List) {
      return data.map((e) => AppNotification.fromJson(e)).toList();
    }
    if (data is Map && data['data'] is List) {
      return (data['data'] as List)
          .map((e) => AppNotification.fromJson(e))
          .toList();
    }
    return [];
  }

  /// PATCH /api/notifications/:id/read
  Future<void> markAsRead(String id) async {
    await _client.patch(ApiConfig.notificationRead(id));
  }

  /// PATCH /api/notifications/read-all
  Future<void> markAllAsRead() async {
    await _client.patch(ApiConfig.notificationReadAll);
  }

  /// DELETE /api/notifications/:id
  Future<void> deleteNotification(String id) async {
    await _client.delete('${ApiConfig.notifications}/$id');
  }
}

