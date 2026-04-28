class UserNotification {
  const UserNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.relatedId,
    required this.isRead,
    required this.createdAt,
    required this.timeLabel,
  });

  final String id;
  final String title;
  final String message;
  final String type; // 'order_placed', 'order_accepted', 'order_rejected', 'order_shipped'
  final String relatedId;
  final bool isRead;
  final DateTime createdAt;
  final String timeLabel;

  UserNotification copyWith({
    String? id,
    String? title,
    String? message,
    String? type,
    String? relatedId,
    bool? isRead,
    DateTime? createdAt,
    String? timeLabel,
  }) {
    return UserNotification(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      type: type ?? this.type,
      relatedId: relatedId ?? this.relatedId,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
      timeLabel: timeLabel ?? this.timeLabel,
    );
  }
}
