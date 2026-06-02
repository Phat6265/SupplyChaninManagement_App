/// Maps to BE notification-service Notification model
/// See: services/notification-service/src/models/Notification.ts
enum NotificationType {
  orderStatus('order_status'),
  shipmentStatus('shipment_status'),
  inventoryAlert('inventory_alert'),
  system('system');

  final String value;
  const NotificationType(this.value);

  static NotificationType fromString(String value) {
    return NotificationType.values.firstWhere(
      (e) => e.value == value,
      orElse: () => NotificationType.system,
    );
  }
}

class RelatedEntity {
  final String? kind;
  final String? id;
  final String? code;

  RelatedEntity({this.kind, this.id, this.code});

  factory RelatedEntity.fromJson(Map<String, dynamic> json) {
    return RelatedEntity(
      kind: json['kind'],
      id: json['id'],
      code: json['code'],
    );
  }
}

class AppNotification {
  final String id;
  final String title;
  final String message;
  final NotificationType type;
  final String? targetUserId;
  final RelatedEntity? relatedEntity;
  final bool isRead;
  final DateTime? createdAt;

  AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    this.targetUserId,
    this.relatedEntity,
    this.isRead = false,
    this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['_id'] ?? json['id'] ?? '',
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      type: NotificationType.fromString(json['type'] ?? 'system'),
      targetUserId: json['targetUserId'],
      relatedEntity: json['relatedEntity'] != null
          ? RelatedEntity.fromJson(json['relatedEntity'])
          : null,
      isRead: json['isRead'] ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
    );
  }
}
