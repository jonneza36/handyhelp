class NotificationModel {
	const NotificationModel({
		required this.id,
		required this.bookingId,
		required this.customerId,
		required this.notificationType,
		required this.message,
		required this.createdAt,
		this.isRead = false,
	});

	final String id;
	final String bookingId;
	final String customerId;
	final String notificationType;
	final String message;
	final DateTime createdAt;
	final bool isRead;

	factory NotificationModel.fromJson(Map<String, dynamic> json) {
		return NotificationModel(
			id: (json['id'] ?? '').toString(),
			bookingId: (json['booking_id'] ?? '').toString(),
			customerId: (json['customer_id'] ?? '').toString(),
			notificationType: (json['notification_type'] ?? 'message').toString(),
			message: (json['message'] ?? '').toString(),
			createdAt: _parseDate(json['created_at']),
			isRead: json['is_read'] == true || json['is_read'] == 'true',
		);
	}

	Map<String, dynamic> toJson() {
		return <String, dynamic>{
			'id': id,
			'booking_id': bookingId,
			'customer_id': customerId,
			'notification_type': notificationType,
			'message': message,
			'created_at': createdAt.toIso8601String(),
			'is_read': isRead,
		};
	}

	static DateTime _parseDate(dynamic value) {
		if (value is DateTime) return value;
		return DateTime.tryParse(value?.toString() ?? '') ?? DateTime.now();
	}
}
