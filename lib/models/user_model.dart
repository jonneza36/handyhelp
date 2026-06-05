class UserModel {
	const UserModel({
		required this.id,
		required this.email,
		this.fullName,
		this.phone,
		this.role = 'user',
		this.profileImage,
	});

	final String id;
	final String email;
	final String? fullName;
	final String? phone;
	final String role;
	final String? profileImage;

	factory UserModel.fromJson(Map<String, dynamic> json) {
		return UserModel(
			id: (json['id'] ?? '').toString(),
			email: (json['email'] ?? '').toString(),
			fullName: json['full_name']?.toString(),
			phone: json['phone']?.toString(),
			role: (json['role'] ?? 'user').toString(),
			profileImage: json['profile_image']?.toString(),
		);
	}

	Map<String, dynamic> toJson() {
		return <String, dynamic>{
			'id': id,
			'email': email,
			'full_name': fullName,
			'phone': phone,
			'role': role,
			'profile_image': profileImage,
		};
	}
}
