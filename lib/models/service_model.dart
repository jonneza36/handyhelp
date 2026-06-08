class ServiceModel {
	const ServiceModel({
		required this.id,
		required this.name,
		required this.description,
		required this.price,
		this.category,
		this.imageUrl,
		this.team,
		this.providerName,
	});

	final String id;
	final String name;
	final String description;
	final double price;
	final String? category;
	final String? imageUrl;
	final String? team;
	final String? providerName;

	factory ServiceModel.fromJson(Map<String, dynamic> json) {
		return ServiceModel(
			id: (json['id'] ?? json['service_id'] ?? '').toString(),
			name: (json['name'] ?? json['service_name'] ?? 'Service').toString(),
			description: (json['description'] ?? '').toString(),
			price: _parsePrice(json['price']),
			category: json['category']?.toString(),
			imageUrl: json['image_url']?.toString(),
			team: json['team']?.toString(),
			providerName: json['provider_name']?.toString(),
		);
	}

	Map<String, dynamic> toJson() {
		return <String, dynamic>{
			'id': id,
			'name': name,
			'description': description,
			'price': price,
			'category': category,
			'image_url': imageUrl,
			'team': team,
			'provider_name': providerName,
		};
	}

	static double _parsePrice(dynamic value) {
		if (value is num) return value.toDouble();
		return double.tryParse(value?.toString() ?? '') ?? 0;
	}

	static List<ServiceModel> demoServices() {
		return const <ServiceModel>[
			ServiceModel(
				id: 'demo-cleaning',
				name: 'Home Cleaning',
				description: 'Deep and regular cleaning for homes and apartments.',
				price: 35,
				category: 'Cleaning',
				providerName: 'HandyHelp Team',
			),
			ServiceModel(
				id: 'demo-plumbing',
				name: 'Plumbing Repair',
				description: 'Fix leaks, taps, and basic plumbing issues.',
				price: 50,
				category: 'Repairs',
				providerName: 'HandyHelp Team',
			),
			ServiceModel(
				id: 'demo-electrical',
				name: 'Electrical Support',
				description: 'Light fixtures, sockets, and small electrical jobs.',
				price: 45,
				category: 'Repairs',
				providerName: 'HandyHelp Team',
			),
		];
	}
}
