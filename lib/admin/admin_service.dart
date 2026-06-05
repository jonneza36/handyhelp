import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:handyhelp/models/booking_model.dart';

class AdminService {
  final SupabaseClient _client = Supabase.instance.client;

  // --- Service Catalog Management ---

  Future<List<Map<String, dynamic>>> fetchServices() async {
    final response = await _client.from('services').select().order('name');
    return List<Map<String, dynamic>>.from(response);
  }

  Future<void> createService(Map<String, dynamic> data) async {
    await _client.from('services').insert(data);
  }

  Future<void> updateService(String id, Map<String, dynamic> data) async {
    await _client.from('services').update(data).eq('id', id);
  }

  Future<void> deleteService(String id) async {
    await _client.from('services').delete().eq('id', id);
  }

  // --- Enhanced Booking Management (Admin) ---

  /// Fetches all customer bookings across the platform.
  Future<List<BookingModel>> fetchAllBookings() async {
    try {
      final response = await _client
          .from('bookings')
          .select()
          .order('booking_date', ascending: false);

      return (response as List)
          .whereType<Map<String, dynamic>>()
          .map(BookingModel.fromJson)
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Updates the status of any booking (e.g., from 'pending' to 'confirmed').
  Future<void> updateBookingStatus(String bookingId, String status) async {
    await _client
        .from('bookings')
        .update({'status': status})
        .eq('id', bookingId);
  }

  /// Deletes a booking from the system.
  Future<void> deleteBooking(dynamic id) async {
    await _client.from('bookings').delete().eq('id', id);
  }

  /// Confirms a booking with admin notes.
  Future<void> confirmBooking(dynamic id, String adminId, {String? notes}) async {
    await _client.from('bookings').update({
      'confirmation_status': 'confirmed',
      'status': 'confirmed',
      'confirmed_by': adminId,
      'confirmed_at': DateTime.now().toIso8601String(),
      if (notes != null) 'admin_notes': notes,
    }).eq('id', id);
  }
}