class ReviewModel {
  const ReviewModel({
    required this.id,
    required this.serviceId,
    required this.rating,
    required this.comment,
    this.author,
    required this.createdAt,
  });

  final String id;
  final String serviceId;
  final int rating;
  final String comment;
  final String? author;
  final DateTime createdAt;

  factory ReviewModel.fromJson(Map<String, dynamic> json) => ReviewModel(
        id: (json['id'] ?? '').toString(),
        serviceId: (json['service_id'] ?? '').toString(),
        rating: (json['rating'] is int)
            ? json['rating'] as int
            : int.tryParse((json['rating'] ?? '0').toString()) ?? 0,
        comment: (json['comment'] ?? '').toString(),
        author: json['author']?.toString(),
        createdAt: DateTime.tryParse((json['created_at'] ?? DateTime.now().toIso8601String()).toString()) ?? DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'service_id': serviceId,
        'rating': rating,
        'comment': comment,
        'author': author,
        'created_at': createdAt.toIso8601String(),
      };

  static List<ReviewModel> demoFor(String serviceId) {
    return <ReviewModel>[
      ReviewModel(
        id: 'r1-$serviceId',
        serviceId: serviceId,
        rating: 5,
        comment: 'Great service!',
        author: 'Alice',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
      ReviewModel(
        id: 'r2-$serviceId',
        serviceId: serviceId,
        rating: 4,
        comment: 'Professional and on time.',
        author: 'Bob',
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
      ),
    ];
  }
}
