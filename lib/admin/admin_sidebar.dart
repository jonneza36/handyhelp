import 'package:flutter/material.dart';
import 'package:handyhelp/utils/constants.dart';

class AdminSidebar extends StatelessWidget {
  const AdminSidebar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
    required this.onProfileTap,
    required this.onSettingsTap,
    required this.onLogoutTap,
  });

  final int selectedIndex;
  final Function(int) onItemSelected;
  final VoidCallback onProfileTap;
  final VoidCallback onSettingsTap;
  final VoidCallback onLogoutTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 230,
      decoration: const BoxDecoration(
        color: AppColors.primary,
        boxShadow: [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 16,
            offset: Offset(4, 0),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 18, 20, 8),
              child: Text(
                'HandyHelp',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Divider(color: Colors.white54, height: 24),
            ),
            const SizedBox(height: 6),
            _buildSidebarItem(0, 'Home', Icons.home_outlined),
            _buildSidebarItem(1, 'Dashboard', Icons.dashboard_outlined),
            _buildSidebarItem(2, 'Bookings', Icons.event_note_outlined),
            _buildSidebarItem(3, 'Services', Icons.room_service_outlined),
            _buildSidebarItem(4, 'Customers', Icons.people_outline),
            _buildSidebarItem(5, 'Providers', Icons.handyman_outlined),
            _buildSidebarItem(6, 'Reviews', Icons.star_outline),
            const Spacer(),
            _buildSidebarAction('Profile', Icons.person_outline, onProfileTap),
            _buildSidebarAction('Settings', Icons.settings_outlined, onSettingsTap),
            _buildSidebarAction('Logout', Icons.logout, onLogoutTap),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildSidebarItem(int index, String title, IconData icon) {
    final isSelected = selectedIndex == index;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => onItemSelected(index),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(icon, color: isSelected ? AppColors.primary : Colors.white),
              const SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  color: isSelected ? AppColors.primary : Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSidebarAction(String title, IconData icon, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        onTap: onTap,
        dense: true,
        leading: Icon(icon, color: Colors.white),
        title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
    );
  }
}