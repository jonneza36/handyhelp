import 'package:handyhelp/models/notification_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NotificationService {
	NotificationService({SupabaseClient? client}) : _client = client ?? Supabase.instance.client;

	final SupabaseClient _client;

	Future<void> sendNotification({
		required String bookingId,
		required String customerId,
		required String notificationType,
		required String message,
	}) async {
		try {
			await _client.from('notifications').insert(<String, dynamic>{
				'booking_id': bookingId,
				'customer_id': customerId,
				'notification_type': notificationType,
				'message': message,
				'is_read': false,
				'created_at': DateTime.now().toIso8601String(),
			});
		} catch (err) {
			throw Exception('Failed to send notification: $err');
		}
	}

	Future<List<NotificationModel>> fetchNotifications(String userId) async {
		try {
			final response = await _client
					.from('notifications')
					.select()
					.eq('customer_id', userId)
					.order('created_at', ascending: false);

			final data = response as List<dynamic>;
			return data
					.whereType<Map<String, dynamic>>()
					.map(NotificationModel.fromJson)
					.toList();
		} catch (err) {
			throw Exception('Failed to fetch notifications: $err');
		}
	}

	Future<List<NotificationModel>> fetchUnreadNotifications(String userId) async {
		try {
			final response = await _client
					.from('notifications')
					.select()
					.eq('customer_id', userId)
					.eq('is_read', false)
					.order('created_at', ascending: false);

			final data = response as List<dynamic>;
			return data
					.whereType<Map<String, dynamic>>()
					.map(NotificationModel.fromJson)
					.toList();
		} catch (err) {
			throw Exception('Failed to fetch unread notifications: $err');
		}
	}

	Future<void> markAsRead(String notificationId) async {
		try {
			await _client
					.from('notifications')
					.update(<String, dynamic>{'is_read': true})
					.eq('id', notificationId);
		} catch (err) {
			throw Exception('Failed to mark notification as read: $err');
		}
	}

	Future<void> markAllAsRead(String userId) async {
		try {
			await _client
					.from('notifications')
					.update(<String, dynamic>{'is_read': true})
					.eq('customer_id', userId);
		} catch (err) {
			throw Exception('Failed to mark all notifications as read: $err');
		}
	}

	Future<int> getUnreadCount(String userId) async {
		try {
			final response = await _client
					.from('notifications')
					.select('id')
					.eq('customer_id', userId)
					.eq('is_read', false);

			final data = response as List<dynamic>;
			return data.length;
		} catch (err) {
			return 0;
		}
	}
}
