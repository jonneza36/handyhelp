import 'package:flutter/material.dart';
import 'package:handyhelp/customer/profile_screen.dart';
import 'package:handyhelp/services/auth_service.dart';
import 'package:handyhelp/screens/settings_screen.dart';
import 'package:handyhelp/utils/constants.dart';

import 'admin_sidebar.dart';
import 'components/admin_home_view.dart';
import 'manage_bookings.dart';
import 'manage_customers.dart';
import 'manage_providers.dart';
import 'manage_services.dart';
import 'manage_reviews.dart';

class AdminDashboard extends StatefulWidget {
	const AdminDashboard({super.key});

	@override
	State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
	final AuthService _authService = AuthService();
	int _selectedIndex = 0;

	Future<void> _logout() async {
		await _authService.logout();
		if (!mounted) return;
		Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
	}

	void _openProfile() {
		Navigator.push(
			context,
			MaterialPageRoute(builder: (context) => const ProfileScreen()),
		);
	}

	void _showSettings() {
		Navigator.push(
			context,
			MaterialPageRoute(builder: (context) => const SettingsScreen()),
		);
	}

	Widget _buildContent() {
		switch (_selectedIndex) {
      case 0:
      case 1:
        return AdminHomeView(
          onSectionSelected: (index) => setState(() => _selectedIndex = index),
        );
      case 2:
        return const ManageBookings();
      case 3:
        return const ManageServices();
      case 4:
        return const ManageCustomers();
      case 5:
        return const ManageProviders();
      case 6:
        return const ManageReviews();
      default:
        return AdminHomeView(
          onSectionSelected: (index) => setState(() => _selectedIndex = index),
        );
		}
	}

	@override
	Widget build(BuildContext context) {
		return Scaffold(
			backgroundColor: const Color(0xFFF4F7FB),
			body: Row(
				children: [
					AdminSidebar(
						selectedIndex: _selectedIndex,
						onItemSelected: (index) => setState(() => _selectedIndex = index),
						onProfileTap: _openProfile,
						onSettingsTap: _showSettings,
						onLogoutTap: _logout,
					),
					Expanded(
						child: Column(
							children: [
								// Only show this header for Dashboard index (1)
								// Home (0) has its own welcome header in AdminHomeView
								if (_selectedIndex == 1)
									Container(
										padding: const EdgeInsets.fromLTRB(24, 22, 24, 18),
										child: Row(
											children: [
												Container(
													padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
													decoration: BoxDecoration(
														color: const Color(0xFFEAF5EF),
														borderRadius: BorderRadius.circular(999),
													),
													child: const Text(
														'Premium workspace',
														style: TextStyle(
															color: AppColors.primary,
															fontWeight: FontWeight.w700,
															fontSize: 12,
														),
													),
												),
												const SizedBox(width: 12),
												const Text(
													'Dashboard Overview',
													style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
												),
											],
										),
									),
								Expanded(
									child: _buildContent(),
								),
							],
						),
					),
				],
			),
		);
	}
}
