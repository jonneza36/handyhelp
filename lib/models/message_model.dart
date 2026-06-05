class MessageModel {
	const MessageModel({
		required this.id,
		required this.bookingId,
		required this.senderId,
		required this.recipientId,
		required this.message,
		required this.createdAt,
		this.isRead = false,
		this.senderRole = 'admin',
	});

	final String id;
	final String bookingId;
	final String senderId;
	final String recipientId;
	final String message;
	final DateTime createdAt;
	final bool isRead;
	final String senderRole;

	factory MessageModel.fromJson(Map<String, dynamic> json) {
		return MessageModel(
			id: (json['id'] ?? '').toString(),
			bookingId: (json['booking_id'] ?? '').toString(),
			senderId: (json['sender_id'] ?? '').toString(),
			recipientId: (json['recipient_id'] ?? '').toString(),
			message: (json['message'] ?? '').toString(),
			createdAt: _parseDate(json['created_at']),
			isRead: json['is_read'] == true || json['is_read'] == 'true',
			senderRole: (json['sender_role'] ?? 'admin').toString(),
		);
	}

	Map<String, dynamic> toJson() {
		return <String, dynamic>{
			'id': id,
			'booking_id': bookingId,
			'sender_id': senderId,
			'recipient_id': recipientId,
			'message': message,
			'created_at': createdAt.toIso8601String(),
			'is_read': isRead,
			'sender_role': senderRole,
		};
	}

	static DateTime _parseDate(dynamic value) {
		if (value is DateTime) return value;
		return DateTime.tryParse(value?.toString() ?? '') ?? DateTime.now();
	}
}
