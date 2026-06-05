import 'package:handyhelp/models/service_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ServiceService {
	ServiceService({SupabaseClient? client}) : _client = client ?? Supabase.instance.client;

	final SupabaseClient _client;

	Future<List<ServiceModel>> fetchServices() async {
		try {
			final response = await _client.from('services').select().order('id');
			final data = response as List<dynamic>;

			if (data.isEmpty) {
				return ServiceModel.demoServices();
			}

			return data
					.whereType<Map<String, dynamic>>()
					.map(ServiceModel.fromJson)
					.toList();
		} catch (_) {
			return ServiceModel.demoServices();
		}
	}
}
