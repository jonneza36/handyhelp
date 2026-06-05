import 'package:handyhelp/models/review_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ReviewService {
	ReviewService({SupabaseClient? client}) : _client = client ?? Supabase.instance.client;

	final SupabaseClient _client;

	Future<List<ReviewModel>> fetchForService(String serviceId) async {
		try {
			final response = await _client.from('reviews').select().eq('service_id', serviceId).order('created_at', ascending: false);
			final data = response as List<dynamic>;
			if (data.isEmpty) return ReviewModel.demoFor(serviceId);
			return data.whereType<Map<String, dynamic>>().map(ReviewModel.fromJson).toList();
		} catch (_) {
			return ReviewModel.demoFor(serviceId);
		}
	}

	Future<void> createReview({
		required String serviceId,
		required int rating,
		required String comment,
	}) async {
		final user = _client.auth.currentUser;
		final author = user?.email ?? user?.id;

		await _client.from('reviews').insert(<String, dynamic>{
			'service_id': serviceId,
			'rating': rating,
			'comment': comment,
			'author': author,
			'created_at': DateTime.now().toIso8601String(),
		});
	}
}

