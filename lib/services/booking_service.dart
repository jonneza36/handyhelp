import 'package:flutter/foundation.dart';
import 'package:handyhelp/models/booking_model.dart';
import 'package:handyhelp/models/service_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BookingService {
	BookingService({SupabaseClient? client}) : _client = client ?? Supabase.instance.client;

	final SupabaseClient _client;

	static const List<String> paymentMethods = [
		'Pay Later',
		'Credit / Debit Card',
		'Digital Wallet',
	];

	Future<void> createBooking({
		required ServiceModel service,
		required DateTime bookingDate,
		required String paymentMethod,
		String? notes,
	}) async {
		final user = _client.auth.currentUser;
		if (user == null) {
			throw Exception('Please log in first');
		}

		try {
			await _client.from('bookings').insert(<String, dynamic>{
				'customer_id': user.id,
				'service_id': service.id,
				'service_name': service.name,
				'booking_date': bookingDate.toIso8601String(),
				'status': 'pending',
				'notes': notes,
				'payment_method': paymentMethod,
				'price': service.price,
			});
		} catch (err) {
			throw Exception('Create booking failed: $err');
		}
	}

	Future<List<BookingModel>> fetchBookings() async {
		try {
			final user = _client.auth.currentUser;
			if (user == null) {
				return BookingModel.demoBookings();
			}

			final response = await _client
					.from('bookings')
					.select()
					.eq('customer_id', user.id)
					.order('booking_date', ascending: false);

			final data = response as List<dynamic>;

			if (data.isEmpty) {
				return BookingModel.demoBookings();
			}

			return data
					.whereType<Map<String, dynamic>>()
					.map(BookingModel.fromJson)
					.toList();
		} catch (e) {
			debugPrint('BookingService: Error fetching bookings: $e');
			return BookingModel.demoBookings();
		}
	}

	Future<void> updateBooking({
		required dynamic bookingId,
		DateTime? bookingDate,
		String? status,
		String? paymentMethod,
		String? notes,
		String? serviceId,
		String? serviceName,
		String? providerId,
	}) async {
		// Enforce strict 30-minute booking window policy
		try {
			final response = await _client
					.from('bookings')
					.select('created_at')
					.eq('id', bookingId)
					.single();
			
			final createdAt = DateTime.parse(response['created_at']);
			if (DateTime.now().difference(createdAt).inMinutes < 30) {
				throw Exception('Within 30 Minutes of Booking: You cannot cancel or modify the scheduled service.');
			}
		} catch (e) {
			if (e.toString().contains('Within 30 Minutes')) rethrow;
		}

		final updates = <String, dynamic>{};

		if (bookingDate != null) {
			updates['booking_date'] = bookingDate.toIso8601String();
		}
		if (status != null) {
			updates['status'] = status;
		}
		if (paymentMethod != null) {
			updates['payment_method'] = paymentMethod;
		}
		if (notes != null) {
			updates['notes'] = notes;
		}
		if (serviceId != null) {
			updates['service_id'] = serviceId;
		}
		if (serviceName != null) {
			updates['service_name'] = serviceName;
		}
		if (providerId != null) {
			updates['provider_id'] = providerId;
		}

		if (updates.isEmpty) {
			return;
		}

		try {
			final resp = await _client.from('bookings').update(updates).eq('id', bookingId);
			if (resp is Map && resp.containsKey('message')) {
				throw Exception('Update booking failed: ${resp['message']}');
			}
		} catch (err) {
			throw Exception('Update booking failed: $err');
		}
	}

	Future<void> cancelBooking(dynamic bookingId) async {
		try {
			// Verify 30-minute cancellation rule
			final response = await _client
					.from('bookings')
					.select('created_at')
					.eq('id', bookingId)
					.single();
			
			final createdAt = DateTime.parse(response['created_at']);
			if (DateTime.now().difference(createdAt).inMinutes < 30) {
				throw Exception('Within 30 Minutes of Booking: You cannot cancel or modify the scheduled service.');
			}

			final resp = await _client.from('bookings').update({
				'status': 'cancelled',
				'confirmation_status': 'cancelled',
			}).eq('id', bookingId);

			if (resp is Map && resp.containsKey('message')) {
				throw Exception('Cancel booking failed: ${resp['message']}');
			}
		} catch (err) {
			throw Exception('Cancel booking failed: $err');
		}
	}

	Future<List<BookingModel>> fetchAdminBookings({
		String? status,
		String? confirmationStatus,
	}) async {
		try {
			var query = _client.from('bookings').select();

			if (status != null) {
				query = query.eq('status', status);
			}
			if (confirmationStatus != null) {
				query = query.eq('confirmation_status', confirmationStatus);
			}

			final response = await query.order('booking_date', ascending: false);

			final data = response as List<dynamic>;

			if (data.isEmpty) {
				return <BookingModel>[];
			}

			return data
					.whereType<Map<String, dynamic>>()
					.map(BookingModel.fromJson)
					.toList();
		} catch (e) {
			debugPrint('BookingService: Error fetching admin bookings: $e');
			return <BookingModel>[];
		}
	}

	Future<BookingModel?> getBookingDetails(dynamic bookingId) async {
		try {
			final response = await _client
					.from('bookings')
					.select()
					.eq('id', bookingId)
					.single();

			return BookingModel.fromJson(response as Map<String, dynamic>);
		} catch (err) {
			throw Exception('Failed to fetch booking details: $err');
		}
	}

	Future<void> confirmBooking({
		required dynamic bookingId,
		required String adminId,
		String? adminNotes,
		String? serviceId,
		String? serviceName,
		String? providerId,
	}) async {
		try {
			final updates = <String, dynamic>{
				'status': 'confirmed',
				'confirmation_status': 'confirmed',
				'confirmed_by': adminId,
				'confirmed_at': DateTime.now().toIso8601String(),
			};

			if (adminNotes != null && adminNotes.isNotEmpty) {
				updates['admin_notes'] = adminNotes;
			}
			if (serviceId != null) {
				updates['service_id'] = serviceId;
			}
			if (serviceName != null) {
				updates['service_name'] = serviceName;
			}
			if (providerId != null) {
				updates['provider_id'] = providerId;
			}

			final resp = await _client.from('bookings').update(updates).eq('id', bookingId);

			if (resp is Map && resp.containsKey('message')) {
				throw Exception('Confirm booking failed: ${resp['message']}');
			}
		} catch (err) {
			throw Exception('Confirm booking failed: $err');
		}
	}

	Future<void> declineBooking({
		required dynamic bookingId,
		required String adminId,
		required String declineReason,
		String? adminNotes,
	}) async {
		try {
			final updates = <String, dynamic>{
				'status': 'cancelled',
				'confirmation_status': 'declined',
				'confirmed_by': adminId,
				'confirmed_at': DateTime.now().toIso8601String(),
				'decline_reason': declineReason,
			};

			if (adminNotes != null && adminNotes.isNotEmpty) {
				updates['admin_notes'] = adminNotes;
			}

			final resp = await _client.from('bookings').update(updates).eq('id', bookingId);

			if (resp is Map && resp.containsKey('message')) {
				throw Exception('Decline booking failed: ${resp['message']}');
			}
		} catch (err) {
			throw Exception('Decline booking failed: $err');
		}
	}

	Future<int> getPendingBookingsCount() async {
		try {
			final response = await _client
					.from('bookings')
					.select('id')
					.eq('confirmation_status', 'pending');

			final data = response as List<dynamic>;
			return data.length;
		} catch (err) {
			return 0;
		}
	}
}
