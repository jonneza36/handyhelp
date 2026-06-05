import 'package:flutter/material.dart';
import 'package:handyhelp/utils/constants.dart';

class AdminHomeView extends StatelessWidget {
  const AdminHomeView({
    super.key,
    required this.onSectionSelected,
  });

  final ValueChanged<int> onSectionSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Welcome back, admin!',
            style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          const Text(
            'Use the sidebar or the quick action cards below to manage bookings, services, customers, providers, and reviews.',
            style: TextStyle(fontSize: 16, color: Colors.black54, height: 1.4),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 3 / 2,
              children: [
                _buildActionCard(
                  context,
                  icon: Icons.event_note_outlined,
                  title: 'Bookings',
                  description: 'View and manage upcoming bookings',
                  index: 2,
                ),
                _buildActionCard(
                  context,
                  icon: Icons.room_service_outlined,
                  title: 'Services',
                  description: 'Edit service offerings and categories',
                  index: 3,
                ),
                _buildActionCard(
                  context,
                  icon: Icons.people_outline,
                  title: 'Customers',
                  description: 'Inspect customer accounts and activity',
                  index: 4,
                ),
                _buildActionCard(
                  context,
                  icon: Icons.handyman_outlined,
                  title: 'Providers',
                  description: 'Manage service providers and teams',
                  index: 5,
                ),
                _buildActionCard(
                  context,
                  icon: Icons.star_outline,
                  title: 'Reviews',
                  description: 'Monitor feedback and ratings',
                  index: 6,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    required int index,
  }) {
    return InkWell(
      onTap: () => onSectionSelected(index),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Color(0x11000000),
              blurRadius: 18,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppColors.primary, size: 28),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              description,
              style: const TextStyle(fontSize: 14, color: Colors.black54, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}
