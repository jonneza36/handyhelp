import 'package:handyhelp/models/message_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MessageService {
	MessageService({SupabaseClient? client}) : _client = client ?? Supabase.instance.client;

	final SupabaseClient _client;

	Future<void> sendMessage({
		required dynamic bookingId,
		required String senderId,
		required String recipientId,
		required String message,
		String senderRole = 'admin',
	}) async {
		try {
			await _client.from('messages').insert(<String, dynamic>{
				'booking_id': bookingId,
				'sender_id': senderId,
				'recipient_id': recipientId,
				'message': message,
				'sender_role': senderRole,
				'is_read': false,
				'created_at': DateTime.now().toIso8601String(),
			});
		} catch (err) {
			throw Exception('Failed to send message: $err');
		}
	}

	Future<List<MessageModel>> fetchBookingMessages(dynamic bookingId) async {
		try {
			final response = await _client
					.from('messages')
					.select()
					.eq('booking_id', bookingId)
					.order('created_at', ascending: true);

			final data = response as List<dynamic>;
			return data
					.whereType<Map<String, dynamic>>()
					.map(MessageModel.fromJson)
					.toList();
		} catch (err) {
			throw Exception('Failed to fetch messages: $err');
		}
	}

	Future<List<MessageModel>> fetchUserMessages(String userId) async {
		try {
			final response = await _client
					.from('messages')
					.select()
					.or('sender_id.eq.$userId,recipient_id.eq.$userId')
					.order('created_at', ascending: false);

			final data = response as List<dynamic>;
			return data
					.whereType<Map<String, dynamic>>()
					.map(MessageModel.fromJson)
					.toList();
		} catch (err) {
			throw Exception('Failed to fetch user messages: $err');
		}
	}

	Future<void> markMessageAsRead(String messageId) async {
		try {
			await _client
					.from('messages')
					.update(<String, dynamic>{'is_read': true})
					.eq('id', messageId);
		} catch (err) {
			throw Exception('Failed to mark message as read: $err');
		}
	}

	Future<void> markConversationAsRead(dynamic bookingId, String userId) async {
		try {
			await _client
					.from('messages')
					.update(<String, dynamic>{'is_read': true})
					.eq('booking_id', bookingId)
					.eq('recipient_id', userId);
		} catch (err) {
			throw Exception('Failed to mark conversation as read: $err');
		}
	}

	Future<int> getUnreadMessageCount(String userId) async {
		try {
			final response = await _client
					.from('messages')
					.select('id')
					.eq('recipient_id', userId)
					.eq('is_read', false);

			final data = response as List<dynamic>;
			return data.length;
		} catch (err) {
			return 0;
		}
	}
}
