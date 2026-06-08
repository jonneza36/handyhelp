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

  // --- Customer Management ---

  Future<List<Map<String, dynamic>>> fetchCustomers() async {
    final response = await _client
        .from('profiles')
        .select()
        .eq('role', 'customer')
        .order('full_name');
    return List<Map<String, dynamic>>.from(response);
  }

  Future<void> updateCustomerStatus(String id, bool isActive) async {
    await _client.from('profiles').update({'is_active': isActive}).eq('id', id);
  }

  // --- Provider Management ---

  Future<List<Map<String, dynamic>>> fetchProviders() async {
    final response = await _client.from('providers').select().order('full_name');
    return List<Map<String, dynamic>>.from(response);
  }

  Future<void> createProvider(Map<String, dynamic> data) async {
    await _client.from('providers').insert(data);
  }

  Future<void> updateProvider(String id, Map<String, dynamic> data) async {
    await _client.from('providers').update(data).eq('id', id);
  }
}