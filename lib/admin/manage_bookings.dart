import 'package:flutter/material.dart';
import 'package:handyhelp/admin/booking_card.dart';
import 'package:handyhelp/admin/booking_detail_modal.dart';

import 'package:handyhelp/models/booking_model.dart';
import 'package:handyhelp/models/user_model.dart';
import 'package:handyhelp/admin/admin_service.dart';
import 'package:handyhelp/utils/constants.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ManageBookings extends StatefulWidget {
	const ManageBookings({super.key});

	@override
	State<ManageBookings> createState() => _ManageBookingsState();
}

class _ManageBookingsState extends State<ManageBookings> {
	final AdminService _adminService = AdminService();
	List<BookingModel> _allBookings = [];
	List<BookingModel> _filteredBookings = [];
	String _selectedFilter = 'all';
	bool _isLoading = false;
	String _searchQuery = '';

	@override
	void initState() {
		super.initState();
		_loadBookings();
	}

	Future<void> _loadBookings() async {
		if (!mounted) return;
		setState(() => _isLoading = true);

		try {
			final bookings = await _adminService.fetchAllBookings();
			if (mounted) {
				setState(() {
					_allBookings = bookings;
					_applyFilters();
				});
			}
		} catch (e) {
			if (mounted) {
				ScaffoldMessenger.of(context).showSnackBar(
					SnackBar(content: Text('Failed to load bookings: $e')),
				);
			}
		} finally {
			if (mounted) {
				setState(() => _isLoading = false);
			}
		}
	}

	void _applyFilters() {
		_filteredBookings = _allBookings.where((booking) {
			final matchesStatus = _selectedFilter == 'all' || booking.confirmationStatus == _selectedFilter;
			final matchesSearch = _searchQuery.isEmpty ||
				booking.serviceName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
				booking.customerId?.toLowerCase().contains(_searchQuery.toLowerCase()) == true;
			return matchesStatus && matchesSearch;
		}).toList();
	}

	void _onFilterChanged(String filter) {
		setState(() {
			_selectedFilter = filter;
			_applyFilters();
		});
	}

	void _onSearchChanged(String query) {
		setState(() {
			_searchQuery = query;
			_applyFilters();
		});
	}

	void _showBookingDetails(BookingModel booking) {
		final currentUser = UserModel(
			id: Supabase.instance.client.auth.currentUser?.id ?? '',
			email: Supabase.instance.client.auth.currentUser?.email ?? '',
			role: 'admin',
		);

		showDialog(
			context: context,
			builder: (context) => BookingDetailModal(
				booking: booking,
				currentUser: currentUser,
				onBookingUpdated: _loadBookings,
			),
		);
	}

	@override
	Widget build(BuildContext context) {
		return Scaffold(
			backgroundColor: const Color(0xFFF4F7FB),
			body: RefreshIndicator(
				onRefresh: _loadBookings,
				color: AppColors.primary,
				child: CustomScrollView(
					slivers: [
						SliverToBoxAdapter(
							child: Container(
								padding: const EdgeInsets.fromLTRB(32, 48, 32, 24),
								decoration: const BoxDecoration(
									color: Colors.white,
									borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
									boxShadow: [
										BoxShadow(
											color: Color(0x0A000000),
											blurRadius: 25,
											offset: Offset(0, 12),
										),
									],
								),
								child: Column(
									crossAxisAlignment: CrossAxisAlignment.start,
									children: [
										Row(
											mainAxisAlignment: MainAxisAlignment.spaceBetween,
											children: [
												Container(
													padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
													decoration: BoxDecoration(
														color: AppColors.primary.withOpacity(0.1),
														borderRadius: BorderRadius.circular(6),
													),
													child: const Text('OPERATIONS', style: TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
												),
												IconButton(
													onPressed: _loadBookings,
													icon: const Icon(Icons.refresh_rounded, color: AppColors.primary),
													style: IconButton.styleFrom(
														backgroundColor: AppColors.primary.withOpacity(0.1),
													),
												),
											],
										),
										const SizedBox(height: 12),
										const Text(
											'Booking Requests',
											style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: -1.2, color: AppColors.textPrimary),
										),
										const SizedBox(height: 4),
										const Text(
											'Verify and approve service requests from customers.',
											style: TextStyle(fontSize: 15, color: AppColors.textSecondary),
										),
										const SizedBox(height: 28),
										if (!_isLoading)
											Row(
												children: [
													_buildStatCard(
														'Pending Requests',
														_allBookings.where((b) => b.confirmationStatus == 'pending').length.toString(),
														Icons.hourglass_empty_rounded,
														Colors.orange,
													),
													const SizedBox(width: 20),
													_buildStatCard(
														'Confirmed Bookings',
														_allBookings.where((b) => b.confirmationStatus == 'confirmed').length.toString(),
														Icons.verified_user_rounded,
														AppColors.primary,
													),
												],
											),
									],
								),
							),
						),
						SliverToBoxAdapter(
							child: Padding(
								padding: const EdgeInsets.fromLTRB(32, 32, 32, 16),
								child: Column(
									crossAxisAlignment: CrossAxisAlignment.start,
									children: [
										Row(
											children: [
												Expanded(
													child: Container(
														decoration: BoxDecoration(
															boxShadow: [
																BoxShadow(
																	color: Colors.black.withOpacity(0.03),
																	blurRadius: 10,
																	offset: const Offset(0, 4),
																),
															],
														),
														child: TextField(
															onChanged: _onSearchChanged,
															decoration: InputDecoration(
																hintText: 'Search by service name or customer ID...',
																filled: true,
																fillColor: Colors.white,
																prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary),
																border: OutlineInputBorder(
																	borderRadius: BorderRadius.circular(16),
																	borderSide: BorderSide.none,
																),
																enabledBorder: OutlineInputBorder(
																	borderRadius: BorderRadius.circular(16),
																	borderSide: BorderSide.none,
																),
															),
														),
													),
												),
											],
										),
										const SizedBox(height: 20),
										SingleChildScrollView(
											scrollDirection: Axis.horizontal,
											child: Row(
												children: [
													_buildFilterChip('All Requests', 'all'),
													const SizedBox(width: 12),
													_buildFilterChip('Pending', 'pending'),
													const SizedBox(width: 12),
													_buildFilterChip('Confirmed', 'confirmed'),
													const SizedBox(width: 12),
													_buildFilterChip('Cancelled', 'declined'),
												],
											),
										),
									],
								),
							),
						),
						if (_isLoading)
							const SliverFillRemaining(
								child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
							)
						else if (_filteredBookings.isEmpty)
							SliverFillRemaining(
								child: Center(
									child: Column(
										mainAxisAlignment: MainAxisAlignment.center,
										children: [
											Icon(Icons.inbox_rounded, size: 64, color: AppColors.primary.withOpacity(0.2)),
											const SizedBox(height: 16),
											const Text(
												'No bookings match your criteria',
												style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
											),
										],
									),
								),
							)
						else
							SliverPadding(
								padding: const EdgeInsets.fromLTRB(32, 0, 32, 40),
								sliver: SliverList(
									delegate: SliverChildBuilderDelegate(
										(context, index) {
											final booking = _filteredBookings[index];
											return Padding(
												padding: const EdgeInsets.only(bottom: 16),
												child: BookingCard(
													booking: booking,
													onTap: () => _showBookingDetails(booking),
												),
											);
										},
										childCount: _filteredBookings.length,
									),
								),
							),
					],
				),
			),
		);
	}

	String _getStatusDisplayName(String status) {
		switch (status) {
			case 'confirmed':
				return 'confirmed customer';
			case 'declined':
				return 'customer cancelled';
			case 'pending':
				return 'pending';
			case 'all':
			default:
				return 'total';
		}
	}

	Widget _buildFilterChip(String label, String value) {
		final isSelected = _selectedFilter == value;
		return GestureDetector(
			onTap: () => _onFilterChanged(value),
			child: Container(
				padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
				decoration: BoxDecoration(
					color: isSelected ? AppColors.primary : const Color(0xFFEAF5EF),
					borderRadius: BorderRadius.circular(999),
					border: isSelected ? null : Border.all(color: AppColors.primary.withOpacity(0.2)),
				),
				child: Text(
					label,
					style: TextStyle(
						fontSize: 12,
						fontWeight: FontWeight.w700,
						color: isSelected ? Colors.white : AppColors.primary,
					),
				),
			),
		);
	}

	Widget _buildStatCard(String label, String value, IconData icon, Color color) {
		return Expanded(
			child: Container(
				padding: const EdgeInsets.all(24),
				decoration: BoxDecoration(
					color: Colors.white,
					borderRadius: BorderRadius.circular(24),
					boxShadow: [
						BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: const Offset(0, 8)),
					],
				),
				child: Row(
					children: [
						Container(
							padding: const EdgeInsets.all(12),
							decoration: BoxDecoration(
								color: color.withOpacity(0.1),
								borderRadius: BorderRadius.circular(16),
							),
							child: Icon(icon, color: color, size: 28),
						),
						const SizedBox(width: 20),
						Column(
							crossAxisAlignment: CrossAxisAlignment.start,
							children: [
								Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
								const SizedBox(height: 4),
								Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 24, color: AppColors.textPrimary)),
							],
						),
					],
				),
			),
		);
	}
}
