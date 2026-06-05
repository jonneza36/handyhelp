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
			backgroundColor: const Color(0xFFF8FAF9),
			appBar: AppBar(
				title: const Text('Admin Console'),
				backgroundColor: AppColors.primaryDark,
				foregroundColor: Colors.white,
				elevation: 0,
			),
			body: Column(
				children: [
					Container(
						width: double.infinity,
						padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
						decoration: const BoxDecoration(
							gradient: LinearGradient(
								colors: [AppColors.primaryDark, AppColors.primary],
								begin: Alignment.topCenter,
								end: Alignment.bottomCenter,
							),
							borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
						),
						child: Column(
							crossAxisAlignment: CrossAxisAlignment.start,
							children: [
								const Text(
									'Manage Bookings',
									style: TextStyle(
										color: Colors.white,
										fontSize: 28,
										fontWeight: FontWeight.w900,
										letterSpacing: -0.5,
									),
								),
								const SizedBox(height: 6),
								Text(
									'Review and confirm service requests from customers.',
									style: TextStyle(
										color: Colors.white.withOpacity(0.8),
										fontSize: 15,
									),
								),
							],
						),
					),
					if (!_isLoading && _allBookings.isNotEmpty)
						Padding(
							padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
							child: Row(
								children: [
									_buildSummaryTile(
										'Pending',
										_allBookings.where((b) => b.confirmationStatus == 'pending').length.toString(),
										Icons.hourglass_empty_outlined,
									),
									const SizedBox(width: 12),
									_buildSummaryTile(
										'Confirmed',
										_allBookings.where((b) => b.confirmationStatus == 'confirmed').length.toString(),
										Icons.verified_outlined,
									),
								],
							),
						),
					Padding(
						padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
						child: Column(
							children: [
								TextField(
									onChanged: _onSearchChanged,
									decoration: InputDecoration(
										hintText: 'Search service or ID...',
										filled: true,
										fillColor: Colors.white,
										prefixIcon: const Icon(Icons.search_outlined, color: AppColors.textSecondary),
										border: OutlineInputBorder(
											borderRadius: BorderRadius.circular(16),
											borderSide: const BorderSide(color: Color(0xFFE8F0EA)),
										),
										enabledBorder: OutlineInputBorder(
											borderRadius: BorderRadius.circular(16),
											borderSide: const BorderSide(color: Color(0xFFE8F0EA)),
										),
										contentPadding: const EdgeInsets.symmetric(vertical: 0),
									),
								),
								const SizedBox(height: 12),
								SingleChildScrollView(
									scrollDirection: Axis.horizontal,
									child: Row(
										children: [
											_buildFilterChip('All', 'all'),
											const SizedBox(width: 8),
											_buildFilterChip('Pending', 'pending'),
											const SizedBox(width: 8),
											_buildFilterChip('Confirmed', 'confirmed'),
											const SizedBox(width: 8),
											_buildFilterChip('Cancelled', 'declined'),
										],
									),
								),
							],
						),
					),
					Expanded(
						child: _isLoading
								? const Center(child: CircularProgressIndicator())
								: _filteredBookings.isEmpty
										? Center(
												child: Column(
													mainAxisAlignment: MainAxisAlignment.center,
													children: [
														Icon(Icons.inbox_outlined, size: 48, color: AppColors.primary.withOpacity(0.3)),
														const SizedBox(height: 12),
														const Text('No bookings found', style: TextStyle(color: AppColors.textSecondary)),
													],
												),
											)
										: ListView.builder(
												padding: const EdgeInsets.symmetric(horizontal: 20),
												itemCount: _filteredBookings.length,
												itemBuilder: (context, index) {
													final booking = _filteredBookings[index];
													return BookingCard(
														booking: booking,
														onTap: () => _showBookingDetails(booking),
													);
												},
											),
					),
				],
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

	Widget _buildSummaryTile(String label, String value, IconData icon) {
		return Expanded(
			child: Container(
				padding: const EdgeInsets.all(16),
				decoration: BoxDecoration(
					color: Colors.white,
					borderRadius: BorderRadius.circular(20),
					border: Border.all(color: const Color(0xFFE8F0EA)),
				),
				child: Row(
					children: [
						Icon(icon, color: AppColors.primary, size: 20),
						const SizedBox(width: 12),
						Column(
							crossAxisAlignment: CrossAxisAlignment.start,
							children: [
								Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
								Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
							],
						),
					],
				),
			),
		);
	}
}
