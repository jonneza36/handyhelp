class BookingModel {
	const BookingModel({
		required this.id,
		required this.serviceName,
		required this.bookingDate,
		required this.status,
		this.serviceId,
		this.notes,
		this.customerId,
		this.paymentMethod,
		this.confirmationStatus = 'pending',
		this.confirmedBy,
		this.confirmedAt,
		this.declineReason,
		this.adminNotes,
		this.price,
	});

	final String id;
	final String serviceName;
	final DateTime bookingDate;
	final String status;
	final String? serviceId;
	final String? notes;
	final String? customerId;
	final String? paymentMethod;
	final String confirmationStatus;
	final String? confirmedBy;
	final DateTime? confirmedAt;
	final String? declineReason;
	final String? adminNotes;
	final double? price;

	factory BookingModel.fromJson(Map<String, dynamic> json) {
		return BookingModel(
			id: (json['id'] ?? json['booking_id'] ?? '').toString(),
			serviceName:
					(json['service_name'] ?? json['service'] ?? 'Booking').toString(),
			bookingDate: _parseDate(json['booking_date'] ?? json['date']),
			status: (json['status'] ?? 'pending').toString(),
			serviceId: json['service_id']?.toString(),
			notes: json['notes']?.toString(),
			customerId: json['customer_id']?.toString(),
			paymentMethod: json['payment_method']?.toString(),
			confirmationStatus: (json['confirmation_status'] ?? 'pending').toString(),
			confirmedBy: json['confirmed_by']?.toString(),
			confirmedAt: json['confirmed_at'] != null ? _parseDate(json['confirmed_at']) : null,
			declineReason: json['decline_reason']?.toString(),
			adminNotes: json['admin_notes']?.toString(),
			price: json['price'] != null ? (json['price'] is num ? (json['price'] as num).toDouble() : double.tryParse(json['price'].toString())) : null,
		);
	}

	Map<String, dynamic> toJson() {
		return <String, dynamic>{
			'id': id,
			'service_id': serviceId,
			'service_name': serviceName,
			'booking_date': bookingDate.toIso8601String(),
			'status': status,
			'notes': notes,
			'payment_method': paymentMethod,
			'customer_id': customerId,
			'confirmation_status': confirmationStatus,
			'confirmed_by': confirmedBy,
			'confirmed_at': confirmedAt?.toIso8601String(),
			'decline_reason': declineReason,
			'admin_notes': adminNotes,
			'price': price,
		};
	}

	static DateTime _parseDate(dynamic value) {
		if (value is DateTime) return value;
		return DateTime.tryParse(value?.toString() ?? '') ?? DateTime.now();
	}

	static List<BookingModel> demoBookings() {
		return <BookingModel>[
			BookingModel(
				id: 'demo-booking-1',
				serviceName: 'Home Cleaning',
				bookingDate: DateTime.now().add(const Duration(days: 2)),
				status: 'confirmed',
				paymentMethod: 'Pay after service',
				price: 1500.0,
			),
			BookingModel(
				id: 'demo-booking-2',
				serviceName: 'Plumbing Repair',
				bookingDate: DateTime.now().add(const Duration(days: 5)),
				status: 'pending',
				paymentMethod: 'GCash',
				price: 850.0,
			),
		];
	}
}
