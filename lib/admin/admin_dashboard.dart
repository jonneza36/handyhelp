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
      case 1:
        return const ManageBookings();
      case 2:
        return const ManageServices();
      case 3:
        return const ManageCustomers();
      case 4:
        return const ManageProviders();
      case 0:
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
							children: [Expanded(child: _buildContent())],
						),
					),
				],
			),
		);
	}
}
