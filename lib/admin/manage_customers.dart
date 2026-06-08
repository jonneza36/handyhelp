import 'package:flutter/material.dart';
import 'package:handyhelp/services/notification_service.dart';
import 'package:handyhelp/utils/constants.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ManageCustomers extends StatefulWidget {
  const ManageCustomers({super.key});

  @override
  State<ManageCustomers> createState() => _ManageCustomersState();
}

class _ManageCustomersState extends State<ManageCustomers> {
  final _supabase = Supabase.instance.client;
  late final NotificationService _notificationService;
  List<Map<String, dynamic>> _customers = [];
  bool _isLoading = true;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _notificationService = NotificationService();
    _loadCustomers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCustomers() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final response = await _supabase
          .from('profiles')
          .select()
          .eq('role', 'customer')
          .order('created_at', ascending: false);
      
      if (mounted) {
        setState(() {
          _customers = List<Map<String, dynamic>>.from(response);
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading customers: $e')),
        );
      }
    }
  }

  void _showNotificationDialog(Map<String, dynamic> customer) {
    final messageController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Notify ${customer['full_name'] ?? 'Customer'}', style: const TextStyle(fontWeight: FontWeight.w900)),
        content: TextField(
          controller: messageController,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Enter alert message...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (messageController.text.trim().isEmpty) return;
              try {
                await _notificationService.sendNotification(
                  customerId: customer['id'],
                  notificationType: 'admin_broadcast',
                  message: messageController.text.trim(),
                );
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Notification sent successfully')));
                }
              } catch (e) {
                if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
              }
            },
            child: const Text('Send Alert'),
          ),
        ],
      ),
    );
  }

  Future<void> _toggleCustomerStatus(String id, bool currentStatus) async {
    try {
      await _supabase
          .from('profiles')
          .update({'is_active': !currentStatus})
          .eq('id', id);
      
      _loadCustomers();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update status: $e')),
        );
      }
    }
  }

  List<Map<String, dynamic>> get _filteredCustomers {
    if (_searchQuery.isEmpty) return _customers;
    final query = _searchQuery.toLowerCase();
    return _customers.where((c) {
      return (c['full_name'] ?? '').toString().toLowerCase().contains(query) ||
             (c['email'] ?? '').toString().toLowerCase().contains(query) ||
             (c['phone'] ?? '').toString().toLowerCase().contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      appBar: AppBar(
        title: const Text('Customer Management', style: TextStyle(fontWeight: FontWeight.w900)),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        actions: [
          IconButton(onPressed: _loadCustomers, icon: const Icon(Icons.refresh_rounded)),
        ],
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    itemCount: _filteredCustomers.length,
                    itemBuilder: (context, index) => _buildCustomerCard(_filteredCustomers[index]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      child: TextField(
        controller: _searchController,
        onChanged: (value) => setState(() => _searchQuery = value),
        decoration: InputDecoration(
          hintText: 'Search by name, email, or phone...',
          prefixIcon: const Icon(Icons.search_rounded),
          filled: true,
          fillColor: const Color(0xFFF4F7FB),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        ),
      ),
    );
  }

  Widget _buildCustomerCard(Map<String, dynamic> customer) {
    final bool isActive = customer['is_active'] ?? true;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: AppColors.primary.withOpacity(0.1),
            child: Text(
              (customer['full_name'] ?? 'U').toString().substring(0, 1).toUpperCase(),
              style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  customer['full_name'] ?? 'Unknown User',
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                ),
                const SizedBox(height: 4),
                Text(customer['email'] ?? 'No email', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                Text(customer['phone'] ?? 'No phone', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: () => _showNotificationDialog(customer),
                icon: const Icon(Icons.notification_add_outlined, color: AppColors.primary),
                tooltip: 'Send Notification',
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Active', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                  Transform.scale(
                    scale: 0.7,
                    child: Switch(
                      value: isActive,
                      activeColor: AppColors.primary,
                      onChanged: (val) => _toggleCustomerStatus(customer['id'], isActive),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}