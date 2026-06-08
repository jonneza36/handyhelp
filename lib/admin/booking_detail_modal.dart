import 'package:flutter/material.dart';
import 'package:handyhelp/models/booking_model.dart';
import 'package:handyhelp/models/message_model.dart';
import 'package:handyhelp/models/service_model.dart';
import 'package:handyhelp/services/service_service.dart';
import 'package:handyhelp/models/user_model.dart';
import 'package:handyhelp/services/booking_service.dart';
import 'package:handyhelp/services/notification_service.dart';
import 'package:handyhelp/utils/constants.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BookingDetailModal extends StatefulWidget {
	const BookingDetailModal({
		super.key,
		required this.booking,
		required this.currentUser,
		this.onBookingUpdated,
	});

	final BookingModel booking;
	final UserModel currentUser;
	final VoidCallback? onBookingUpdated;

	@override
	State<BookingDetailModal> createState() => _BookingDetailModalState();
}

class _BookingDetailModalState extends State<BookingDetailModal> {
	late final BookingService _bookingService;
	late final NotificationService _notificationService;
	late final ServiceService _serviceService;

	List<ServiceModel> _services = [];
	List<Map<String, dynamic>> _providers = [];
	bool _isLoading = false;
	String _declineReason = '';
	ServiceModel? _assignedService;
	Map<String, dynamic>? _selectedProvider;
	String? _customerName;
	Map<String, dynamic>? _customerProfile;
	bool _showDeclineForm = false;
	bool _showAdminNotesForm = false;

	late TextEditingController _declineController;
	late TextEditingController _notesController;

	@override
	void initState() {
		super.initState();
		_bookingService = BookingService();
		_notificationService = NotificationService();
		_serviceService = ServiceService();
		_declineController = TextEditingController();
		_notesController = TextEditingController(text: widget.booking.adminNotes);
		_loadServices();
		_loadProviders();
		_loadCustomerProfile();
	}

	@override
	void dispose() {
		_declineController.dispose();
		_notesController.dispose();
		super.dispose();
	}

	Future<void> _loadServices() async {
		try {
			final services = await _serviceService.fetchServices();
			if (mounted) {
				setState(() {
					_services = services;
					try {
						_assignedService = services.firstWhere((s) => s.id == widget.booking.serviceId);
					} catch (_) {}
				});
			}
		} catch (_) {}
	}

	Future<void> _loadProviders() async {
		try {
			final response = await Supabase.instance.client
					.from('providers')
					.select()
					.eq('is_active', true)
					.order('full_name');
			if (!mounted) return;
			if (response != null) {
				setState(() => _providers = List<Map<String, dynamic>>.from(response));
			}
		} catch (_) {}
	}

	Future<void> _loadCustomerProfile() async {
		try {
			final response = await Supabase.instance.client
					.from('profiles')
					.select()
					.eq('id', widget.booking.customerId ?? '')
					.single();
			if (mounted) {
				setState(() {
					_customerProfile = response as Map<String, dynamic>;
					_customerName = response['full_name'];
				});
			}
		} catch (_) {}
	}

	// Date/Time formatting helpers
	String _fmtDate(DateTime d) => '${d.day}/${d.month}/${d.year}';
	String _fmtTime(DateTime d) => '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

	Future<void> _confirmBooking() async {
		if (!mounted) return;
		setState(() => _isLoading = true);

		try {
			await _bookingService.confirmBooking(
				bookingId: widget.booking.id,
				adminId: widget.currentUser.id,
				adminNotes: _notesController.text.isNotEmpty ? _notesController.text : null,
				serviceId: _assignedService?.id,
				serviceName: _assignedService?.name,
				providerId: _selectedProvider?['id'],
			);

			await _notificationService.sendNotification(
				bookingId: widget.booking.id,
				customerId: widget.booking.customerId ?? '',
				notificationType: 'confirmation',
				message: 'Your booking for ${widget.booking.serviceName} on ${_fmtDate(widget.booking.bookingDate)} at ${_fmtTime(widget.booking.bookingDate)} has been confirmed.',
			);

			if (mounted) {
				ScaffoldMessenger.of(context).showSnackBar(
					const SnackBar(content: Text('Booking confirmed successfully')),
				);
				widget.onBookingUpdated?.call();
				Navigator.pop(context);
			}
		} catch (e) {
			if (mounted) {
				ScaffoldMessenger.of(context).showSnackBar(
					SnackBar(content: Text('Failed to confirm booking: $e')),
				);
			}
		} finally {
			if (mounted) {
				setState(() => _isLoading = false);
			}
		}
	}

	Future<void> _declineBooking() async {
		if (_declineReason.isEmpty) {
			ScaffoldMessenger.of(context).showSnackBar(
				const SnackBar(content: Text('Please provide a decline reason')),
			);
			return;
		}

		if (!mounted) return;
		setState(() => _isLoading = true);

		try {
			await _bookingService.declineBooking(
				bookingId: widget.booking.id,
				adminId: widget.currentUser.id,
				declineReason: _declineReason,
				adminNotes: _notesController.text.isNotEmpty ? _notesController.text : null,
			);

			await _notificationService.sendNotification(
				bookingId: widget.booking.id,
				customerId: widget.booking.customerId ?? '',
				notificationType: 'decline',
				message: 'Your booking for ${widget.booking.serviceName} on ${_fmtDate(widget.booking.bookingDate)} has been declined. Reason: $_declineReason',
			);

			if (mounted) {
				ScaffoldMessenger.of(context).showSnackBar(
					const SnackBar(content: Text('Booking declined successfully')),
				);
				widget.onBookingUpdated?.call();
				Navigator.pop(context);
			}
		} catch (e) {
			if (mounted) {
				ScaffoldMessenger.of(context).showSnackBar(
					SnackBar(content: Text('Failed to decline booking: $e')),
				);
			}
		} finally {
			if (mounted) {
				setState(() => _isLoading = false);
			}
		}
	}

	@override
	Widget build(BuildContext context) {
		return Dialog(
			insetPadding: const EdgeInsets.all(16),
			child: SingleChildScrollView(
				child: Container(
					decoration: BoxDecoration(
						color: Colors.white,
						borderRadius: BorderRadius.circular(24),
					),
					child: Column(
						mainAxisSize: MainAxisSize.min,
						children: [
							Container(
								padding: const EdgeInsets.all(20),
								decoration: BoxDecoration(
									gradient: const LinearGradient(
										colors: [AppColors.primaryDark, AppColors.primary],
										begin: Alignment.topLeft,
										end: Alignment.bottomRight,
									),
									borderRadius: const BorderRadius.only(
										topLeft: Radius.circular(24),
										topRight: Radius.circular(24),
									),
								),
								child: Row(
									children: [
										Expanded(
											child: Column(
												crossAxisAlignment: CrossAxisAlignment.start,
												children: [
													Text(
														widget.booking.serviceName,
														style: const TextStyle(
															color: Colors.white,
															fontSize: 20,
															fontWeight: FontWeight.w800,
														),
													),
													const SizedBox(height: 4),
													Text(
														'Booking ID: ${widget.booking.id}',
														style: const TextStyle(
															color: Colors.white70,
															fontSize: 12,
														),
													),
												],
											),
										),
										GestureDetector(
											onTap: () => Navigator.pop(context),
											child: Container(
												padding: const EdgeInsets.all(8),
												decoration: BoxDecoration(
													color: Colors.white.withOpacity(0.2),
													borderRadius: BorderRadius.circular(8),
												),
												child: const Icon(Icons.close, color: Colors.white, size: 20),
											),
										),
									],
								),
							),
							Padding(
								padding: const EdgeInsets.all(20),
								child: Column(
									crossAxisAlignment: CrossAxisAlignment.start,
									children: [
										_buildInfoSection(),
										const SizedBox(height: 20),
										if (widget.booking.confirmationStatus == 'pending') ...[
											_buildActionButtons(),
											const SizedBox(height: 20),
										],
									],
								),
							),
						],
					),
				),
			),
		);
	}

	Widget _buildInfoSection() {
		return Container(
			padding: const EdgeInsets.all(16),
			decoration: BoxDecoration(
				color: const Color(0xFFF8FBF9),
				borderRadius: BorderRadius.circular(12),
				border: Border.all(color: const Color(0xFFDCE7DF)),
			),
			child: Column(
				crossAxisAlignment: CrossAxisAlignment.start,
				children: [
					_buildInfoRow('Service', widget.booking.serviceName),
					_buildInfoRow('Customer', _customerName ?? widget.booking.customerId ?? 'N/A'),
					if (_customerProfile != null) ...[
						_buildInfoRow('Email', _customerProfile!['email'] ?? 'N/A'),
						_buildInfoRow('Phone', _customerProfile!['phone'] ?? 'N/A'),
						_buildInfoRow('ID Number', _customerProfile!['id_number'] ?? 'N/A'),
					],
					_buildInfoRow(
						'Date',
						'${widget.booking.bookingDate.day}/${widget.booking.bookingDate.month}/${widget.booking.bookingDate.year}',
					),
					_buildInfoRow(
						'Time',
						'${widget.booking.bookingDate.hour.toString().padLeft(2, '0')}:${widget.booking.bookingDate.minute.toString().padLeft(2, '0')}',
					),
					_buildInfoRow('Payment Method', widget.booking.paymentMethod ?? 'N/A'),
					_buildInfoRow('Status', widget.booking.confirmationStatus.toUpperCase()),
					if (widget.booking.notes != null && widget.booking.notes!.isNotEmpty)
						_buildInfoRow('Customer Notes', widget.booking.notes!),
					if (widget.booking.declineReason != null && widget.booking.declineReason!.isNotEmpty)
						_buildInfoRow('Decline Reason', widget.booking.declineReason!),
				],
			),
		);
	}

	Widget _buildInfoRow(String label, String value) {
		return Column(
			children: [
				Row(
					mainAxisAlignment: MainAxisAlignment.spaceBetween,
					children: [
						Text(
							label,
							style: const TextStyle(
								fontSize: 12,
								color: AppColors.textSecondary,
								fontWeight: FontWeight.w600,
							),
						),
						Expanded(
							child: Text(
								value,
								textAlign: TextAlign.right,
								style: const TextStyle(
									fontSize: 12,
									color: AppColors.textPrimary,
									fontWeight: FontWeight.w700,
								),
								maxLines: 2,
								overflow: TextOverflow.ellipsis,
							),
						),
					],
				),
				const SizedBox(height: 12),
			],
		);
	}

	Widget _buildActionButtons() {
		return Column(
			crossAxisAlignment: CrossAxisAlignment.start,
			children: [
				const Text(
					'Admin Actions',
					style: TextStyle(
						fontSize: 14,
						fontWeight: FontWeight.w700,
						color: AppColors.textPrimary,
					),
				),
				const SizedBox(height: 12),
				const Text(
					'Assign Service',
					style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
				),
				const SizedBox(height: 8),
				DropdownButtonFormField<ServiceModel>(
					value: _assignedService,
					decoration: InputDecoration(
						filled: true,
						fillColor: const Color(0xFFF8FBF9),
						contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
						border: OutlineInputBorder(
							borderRadius: BorderRadius.circular(8),
							borderSide: const BorderSide(color: Color(0xFFDCE7DF)),
						),
					),
					hint: const Text('Select a service'),
					items: _services.map((service) {
						return DropdownMenuItem(
							value: service,
							child: Text(service.name, style: const TextStyle(fontSize: 14)),
						);
					}).toList(),
					onChanged: (value) {
						setState(() {
							_assignedService = value;
						});
					},
				),
				const SizedBox(height: 12),
				const Text(
					'Assign Provider',
					style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
				),
				const SizedBox(height: 8),
				DropdownButtonFormField<Map<String, dynamic>>(
					value: _selectedProvider,
					decoration: InputDecoration(
						filled: true,
						fillColor: const Color(0xFFF8FBF9),
						contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
						border: OutlineInputBorder(
							borderRadius: BorderRadius.circular(8),
							borderSide: const BorderSide(color: Color(0xFFDCE7DF)),
						),
					),
					hint: const Text('Select a pro'),
					items: _providers.map((p) {
						return DropdownMenuItem(
							value: p,
							child: Text(p['full_name'] ?? 'Provider', style: const TextStyle(fontSize: 14)),
						);
					}).toList(),
					onChanged: (value) {
						setState(() {
							_selectedProvider = value;
						});
					},
				),
				const SizedBox(height: 12),
				Row(
					children: [
						Expanded(
							child: ElevatedButton.icon(
								onPressed: _isLoading ? null : _confirmBooking,
								icon: const Icon(Icons.check_circle_outline, size: 16),
								label: _isLoading
									? const SizedBox(
										width: 16,
										height: 16,
										child: CircularProgressIndicator(
											strokeWidth: 2,
											valueColor: AlwaysStoppedAnimation(Colors.white),
										),
									)
									: const Text('Confirm'),
								style: ElevatedButton.styleFrom(
									backgroundColor: const Color(0xFF4CAF50),
									foregroundColor: Colors.white,
									padding: const EdgeInsets.symmetric(vertical: 12),
									shape: RoundedRectangleBorder(
										borderRadius: BorderRadius.circular(8),
									),
								),
							),
						),
						const SizedBox(width: 8),
						Expanded(
							child: OutlinedButton.icon(
								onPressed: _isLoading
									? null
									: () {
										setState(() => _showDeclineForm = !_showDeclineForm);
									},
								icon: const Icon(Icons.close_outlined, size: 16),
								label: const Text('Decline'),
								style: OutlinedButton.styleFrom(
									foregroundColor: const Color(0xFFC24545),
									side: const BorderSide(color: Color(0xFFC24545)),
									padding: const EdgeInsets.symmetric(vertical: 12),
									shape: RoundedRectangleBorder(
										borderRadius: BorderRadius.circular(8),
									),
								),
							),
						),
					],
				),
				if (_showDeclineForm) ...[
					const SizedBox(height: 12),
					TextField(
						controller: _declineController,
						maxLines: 3,
						onChanged: (value) => _declineReason = value,
						decoration: InputDecoration(
							hintText: 'Decline reason (required)',
							border: OutlineInputBorder(
								borderRadius: BorderRadius.circular(8),
							),
							contentPadding: const EdgeInsets.all(12),
						),
					),
					const SizedBox(height: 8),
					SizedBox(
						width: double.infinity,
						child: ElevatedButton(
							onPressed: _isLoading ? null : _declineBooking,
							style: ElevatedButton.styleFrom(
								backgroundColor: const Color(0xFFC24545),
								foregroundColor: Colors.white,
								padding: const EdgeInsets.symmetric(vertical: 12),
								shape: RoundedRectangleBorder(
									borderRadius: BorderRadius.circular(8),
								),
							),
							child: _isLoading
								? const SizedBox(
									width: 16,
									height: 16,
									child: CircularProgressIndicator(
										strokeWidth: 2,
										valueColor: AlwaysStoppedAnimation(Colors.white),
									),
								)
								: const Text('Confirm Decline'),
						),
					),
				],
				const SizedBox(height: 12),
				GestureDetector(
					onTap: () => setState(() => _showAdminNotesForm = !_showAdminNotesForm),
					child: Row(
						children: [
							Icon(
								_showAdminNotesForm ? Icons.expand_less : Icons.expand_more,
								color: AppColors.primary,
								size: 20,
							),
							const SizedBox(width: 8),
							const Text(
								'Admin Notes',
								style: TextStyle(
									fontSize: 12,
									fontWeight: FontWeight.w700,
									color: AppColors.primary,
								),
							),
						],
					),
				),
				if (_showAdminNotesForm) ...[
					const SizedBox(height: 8),
					TextField(
						controller: _notesController,
						maxLines: 2,
						decoration: InputDecoration(
							hintText: 'Add internal notes',
							border: OutlineInputBorder(
								borderRadius: BorderRadius.circular(8),
							),
							contentPadding: const EdgeInsets.all(12),
						),
					),
				],
			],
		);
	}
}
