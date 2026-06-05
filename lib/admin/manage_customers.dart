import 'package:flutter/material.dart';
import 'package:handyhelp/utils/constants.dart';

class Customer {
	final String name;
	final String email;
	final String phone;
		final DateTime? lastBooking;
	final String? avatarUrl;
	final String note;

	Customer({
		required this.name,
		required this.email,
		required this.phone,
				this.lastBooking,
		this.avatarUrl,
		this.note = '',
	});
}

class ManageCustomers extends StatefulWidget {
	const ManageCustomers({super.key});

	@override
	State<ManageCustomers> createState() => _ManageCustomersState();
}

class _ManageCustomersState extends State<ManageCustomers> {
	final List<Customer> _customers = [
		Customer(name: 'Alice Johnson', email: 'alice@example.com', phone: '+1 555 0101', note: 'Preferred: email', lastBooking: DateTime.now().subtract(const Duration(days: 2, hours: 3))),
		Customer(name: 'Bob Smith', email: 'bob.smith@example.com', phone: '+1 555 0202', note: 'VIP customer', lastBooking: DateTime.now().subtract(const Duration(days: 10, hours: 5))),
		Customer(name: 'Carla Gomez', email: 'carla.gomez@example.com', phone: '+44 20 7946 0958', note: 'Requires accessibility support', lastBooking: DateTime.now().subtract(const Duration(hours: 6))),
	];

	String _query = '';

	List<Customer> get _filtered => _customers.where((c) {
				final q = _query.toLowerCase();
				return c.name.toLowerCase().contains(q) || c.email.toLowerCase().contains(q) || c.phone.toLowerCase().contains(q);
			}).toList();

	void _showContactSheet(Customer c) {
		showModalBottomSheet(
			context: context,
			shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
			builder: (_) {
				return Padding(
					padding: const EdgeInsets.all(20),
					child: Column(
						mainAxisSize: MainAxisSize.min,
						crossAxisAlignment: CrossAxisAlignment.start,
						children: [
							Row(
								children: [
									CircleAvatar(radius: 28, child: Text(c.name.split(' ').map((s) => s[0]).take(2).join())),
									const SizedBox(width: 12),
									Expanded(
										child: Column(
											crossAxisAlignment: CrossAxisAlignment.start,
											children: [
												Text(c.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
												const SizedBox(height: 4),
												Text(c.note, style: const TextStyle(color: AppColors.textSecondary)),
											],
										),
									),
								],
							),
							const SizedBox(height: 12),
							ListTile(
								leading: const Icon(Icons.email_outlined),
								title: Text(c.email),
								onTap: () {
									// Placeholder: integrate mailer or url_launcher if desired
									Navigator.of(context).pop();
								},
							),
							ListTile(
								leading: const Icon(Icons.phone_outlined),
								title: Text(c.phone),
								onTap: () {
									// Placeholder: integrate phone dialer via url_launcher
									Navigator.of(context).pop();
								},
							),
							if (c.lastBooking != null)
								Padding(
									padding: const EdgeInsets.only(left: 8.0, top: 8.0, bottom: 4.0),
									child: Text('Last booking: ${_formatDate(c.lastBooking!)}', style: const TextStyle(color: AppColors.textSecondary)),
								),
							const SizedBox(height: 8),
							Row(
								children: [
									Expanded(
										child: ElevatedButton.icon(
											onPressed: () {},
											icon: const Icon(Icons.message_outlined),
											label: const Text('Message'),
										),
									),
									const SizedBox.shrink(),
								],
							),
							const SizedBox(height: 12),
						],
					),
				);
			},
		);
	}

	String _formatDate(DateTime dt) {
		const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
		String two(int v) => v.toString().padLeft(2, '0');
		return '${months[dt.month - 1]} ${dt.day}, ${dt.year} ${two(dt.hour)}:${two(dt.minute)}';
	}

	@override
	Widget build(BuildContext context) {
		return Scaffold(
			backgroundColor: AppColors.surface,
			appBar: AppBar(
				title: const Text('Manage Customers'),
				backgroundColor: Colors.white,
				foregroundColor: AppColors.textPrimary,
				elevation: 0,
			),
			body: ListView(
				padding: const EdgeInsets.all(18),
				children: [
					Container(
						padding: const EdgeInsets.all(20),
						decoration: BoxDecoration(
							gradient: const LinearGradient(
								colors: [AppColors.primaryDark, AppColors.primary, AppColors.primaryLight],
								begin: Alignment.topLeft,
								end: Alignment.bottomRight,
							),
							borderRadius: BorderRadius.circular(26),
							boxShadow: [
								BoxShadow(
									color: AppColors.primary.withOpacity(0.18),
									blurRadius: 24,
									offset: const Offset(0, 12),
								),
							],
						),
						child: Row(
							children: [
								Container(
									width: 56,
									height: 56,
									decoration: BoxDecoration(
										color: Colors.white.withOpacity(0.16),
										borderRadius: BorderRadius.circular(18),
									),
									child: const Icon(Icons.people_outline, color: Colors.white, size: 30),
								),
								const SizedBox(width: 14),
								Expanded(
									child: Column(
										crossAxisAlignment: CrossAxisAlignment.start,
										children: const [
											Text(
												'Manage Customers',
												style: TextStyle(
													color: Colors.white,
													fontSize: 22,
													fontWeight: FontWeight.w800,
												),
											),
											SizedBox(height: 6),
											Text(
												'Review customer profiles, contact them, and manage account details.',
												style: TextStyle(color: Colors.white70, height: 1.35),
											),
										],
									),
								),
							],
						),
					),
					const SizedBox(height: 14),
					Container(
						padding: const EdgeInsets.all(16),
						decoration: BoxDecoration(
							color: Colors.white,
							borderRadius: BorderRadius.circular(24),
							border: Border.all(color: const Color(0xFFDCE7DF)),
							boxShadow: [
								BoxShadow(
									color: AppColors.primary.withOpacity(0.05),
									blurRadius: 16,
									offset: const Offset(0, 8),
								),
							],
						),
						child: Column(
							crossAxisAlignment: CrossAxisAlignment.start,
							children: [
								Row(
									children: [
										Container(
											padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
											decoration: BoxDecoration(
												color: const Color(0xFFEAF5EF),
												borderRadius: BorderRadius.circular(999),
											),
											child: Row(
												mainAxisSize: MainAxisSize.min,
												children: const [
													Icon(Icons.search_outlined, color: AppColors.primary, size: 16),
													SizedBox(width: 6),
													Text('Search', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 12)),
												],
											),
										),
										const SizedBox(width: 10),
										Container(
											padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
											decoration: BoxDecoration(
												color: const Color(0xFFEAF5EF),
												borderRadius: BorderRadius.circular(999),
											),
											child: Row(
												mainAxisSize: MainAxisSize.min,
												children: const [
													Icon(Icons.filter_alt_outlined, color: AppColors.primary, size: 16),
													SizedBox(width: 6),
													Text('Filter', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 12)),
												],
											),
										),
										const Spacer(),
										const SizedBox.shrink(),
									],
								),
								const SizedBox(height: 12),
								TextField(
									decoration: const InputDecoration(
										hintText: 'Search by name, email or phone',
										prefixIcon: Icon(Icons.search_outlined),
										border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
										isDense: true,
										contentPadding: EdgeInsets.all(12),
									),
									onChanged: (v) => setState(() => _query = v),
								),
								const SizedBox(height: 16),
								if (_filtered.isEmpty)
									Container(
										width: double.infinity,
										padding: const EdgeInsets.all(22),
										decoration: BoxDecoration(
											color: const Color(0xFFF8FBF9),
											borderRadius: BorderRadius.circular(22),
											border: Border.all(color: const Color(0xFFDCE7DF)),
										),
										child: Column(
											children: [
												Icon(Icons.inbox_outlined, size: 48, color: AppColors.primary.withOpacity(0.9)),
												const SizedBox(height: 12),
												const Text(
													'No customers yet',
													style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
												),
												const SizedBox(height: 8),
												const Text('Add customers to get started. Use the button above to create a new customer.'),
											],
										),
									)
								else
									ListView.separated(
										shrinkWrap: true,
										physics: const NeverScrollableScrollPhysics(),
										itemCount: _filtered.length,
										separatorBuilder: (_, __) => const SizedBox(height: 12),
										itemBuilder: (context, index) {
											final c = _filtered[index];
											return Card(
												shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
												child: InkWell(
													borderRadius: BorderRadius.circular(14),
													onTap: () => _showContactSheet(c),
													child: Padding(
														padding: const EdgeInsets.all(12),
														child: Row(
															children: [
																CircleAvatar(radius: 26, child: Text(c.name.split(' ').map((s) => s[0]).take(2).join())),
																const SizedBox(width: 12),
																Expanded(
																	child: Column(
																		crossAxisAlignment: CrossAxisAlignment.start,
																		children: [
																			Text(c.name, style: const TextStyle(fontWeight: FontWeight.w700)),
																			const SizedBox(height: 4),
																			Text(c.email, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
																			const SizedBox(height: 4),
																			Text(c.phone, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
																			if (c.lastBooking != null) ...[
																				const SizedBox(height: 6),
																				Text('Last booking: ${_formatDate(c.lastBooking!)}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
																			],
																		],
																	),
																),
																IconButton(
																	onPressed: () => _showContactSheet(c),
																	icon: const Icon(Icons.more_horiz),
																),
															],
														),
													),
												),
											);
										},
									),
							],
						),
					),
				],
			),
		);
	}
}
