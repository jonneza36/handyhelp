import 'package:flutter/material.dart';
import 'package:handyhelp/admin/admin_service.dart';
import 'package:handyhelp/utils/constants.dart';

class ManageProviders extends StatefulWidget {
  const ManageProviders({super.key});

  @override
  State<ManageProviders> createState() => _ManageProvidersState();
}

class _ManageProvidersState extends State<ManageProviders> {
  final AdminService _adminService = AdminService();
  List<Map<String, dynamic>> _providers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProviders();
  }

  Future<void> _loadProviders() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final data = await _adminService.fetchProviders();
      if (!mounted) return;
      setState(() => _providers = data);
    } catch (e) {
      debugPrint('DEBUG: Failed to load providers: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showProviderForm([Map<String, dynamic>? provider]) {
    final fNameController = TextEditingController(text: provider?['first_name'] ?? '');
    final mNameController = TextEditingController(text: provider?['middle_name'] ?? '');
    final lNameController = TextEditingController(text: provider?['last_name'] ?? '');
    final staffIdController = TextEditingController(text: provider?['staff_id'] ?? '');
    final emailController = TextEditingController(text: provider?['email'] ?? '');
    final phoneController = TextEditingController(text: provider?['phone'] ?? '');
    final skillsController = TextEditingController(text: provider?['expertise'] ?? '');
    final scheduleController = TextEditingController(text: provider?['work_schedule'] ?? '');
    final locationController = TextEditingController(text: provider?['location_unit'] ?? '');
    String currentStatus = provider?['availability_status'] ?? 'Off Duty';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(provider == null ? 'Register Staff' : 'Update Staff Details', 
              style: const TextStyle(fontWeight: FontWeight.w900)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _formHeading('Identity'),
                Row(children: [
                  Expanded(child: TextField(controller: fNameController, decoration: const InputDecoration(labelText: 'First Name'))),
                  const SizedBox(width: 8),
                  Expanded(child: TextField(controller: mNameController, decoration: const InputDecoration(labelText: 'Middle Name'))),
                ]),
                TextField(controller: lNameController, decoration: const InputDecoration(labelText: 'Last Name')),
                TextField(controller: staffIdController, decoration: const InputDecoration(labelText: 'Staff ID / Employee Number')),
                
                _formHeading('Contact'),
                TextField(controller: emailController, decoration: const InputDecoration(labelText: 'Email Address')),
                TextField(controller: phoneController, decoration: const InputDecoration(labelText: 'Phone Number')),
                
                _formHeading('Assignment'),
                TextField(controller: skillsController, decoration: const InputDecoration(labelText: 'Skill Tags (e.g. Plumbing, HVAC)')),
                TextField(controller: scheduleController, decoration: const InputDecoration(labelText: 'Work Schedule')),
                TextField(controller: locationController, decoration: const InputDecoration(labelText: 'Assigned Unit/Location')),
                
                _formHeading('Availability Status'),
                DropdownButtonFormField<String>(
                  value: currentStatus,
                  items: ['Active (On Duty)', 'On Assignment', 'Off Duty', 'On Leave']
                      .map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                  onChanged: (val) => setDialogState(() => currentStatus = val!),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                try {
                  final data = {
                    'first_name': fNameController.text,
                    'middle_name': mNameController.text,
                    'last_name': lNameController.text,
                    'full_name': '${fNameController.text} ${lNameController.text}',
                    'staff_id': staffIdController.text,
                    'email': emailController.text,
                    'phone': phoneController.text,
                    'expertise': skillsController.text,
                    'work_schedule': scheduleController.text,
                    'location_unit': locationController.text,
                    'availability_status': currentStatus.trim(),
                  };
                  if (provider == null) {
                    await _adminService.createProvider(data);
                  } else {
                    await _adminService.updateProvider(provider['id'], data);
                  }
                  if (mounted) {
                    Navigator.pop(context);
                    _loadProviders();
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Failed to save staff: $e')),
                    );
                  }
                }
              },
              child: const Text('Confirm Registration'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _formHeading(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(text.toUpperCase(), 
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.primary, letterSpacing: 1)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    padding: const EdgeInsets.all(32),
                    itemCount: _providers.length,
                    itemBuilder: (context, index) => _buildProviderCard(_providers[index]),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showProviderForm(),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.person_add_rounded, color: Colors.white),
        label: const Text('Register Staff', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildHeader() {
    final activeCount = _providers.where((p) => p['availability_status'] == 'Active (On Duty)').length;
    return Container(
      padding: const EdgeInsets.fromLTRB(32, 40, 32, 32),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
        boxShadow: [BoxShadow(color: Color(0x08000000), blurRadius: 20, offset: Offset(0, 10))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Text('WORKFORCE', style: TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
          ),
          const SizedBox(height: 8),
          const Text('Staff Management', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: -1.2, color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          const Text('Register, track, and monitor service provider availability.', style: TextStyle(fontSize: 15, color: AppColors.textSecondary)),
          const SizedBox(height: 20),
          Row(
            children: [
              _headerStat('Total Staff', _providers.length.toString(), Colors.blue),
              const SizedBox(width: 12),
              _headerStat('Currently On Duty', activeCount.toString(), Colors.green),
            ],
          ),
        ],
      ),
    );
  }

  Widget _headerStat(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(12)),
      child: Text('$label: $value', style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 13)),
    );
  }

  Widget _buildProviderCard(Map<String, dynamic> provider) {
    final status = provider['availability_status'] ?? 'Off Duty';
    final skills = (provider['expertise'] ?? '').toString().split(',');

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black.withOpacity(0.05)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: AppColors.primary.withOpacity(0.1),
                child: const Icon(Icons.person_rounded, color: AppColors.primary, size: 32),
              ),
              const SizedBox(height: 12),
              _statusBadge(status),
            ],
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(provider['full_name'] ?? 'New Staff', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                    Text('ID: ${provider['staff_id'] ?? '---'}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textSecondary, fontSize: 13)),
                  ],
                ),
                const SizedBox(height: 6),
                Row(children: [
                  const Icon(Icons.mail_outline, size: 14, color: AppColors.textSecondary),
                  const SizedBox(width: 6),
                  Text(provider['email'] ?? '---', style: const TextStyle(color: AppColors.textSecondary)),
                  const SizedBox(width: 16),
                  const Icon(Icons.phone_outlined, size: 14, color: AppColors.textSecondary),
                  const SizedBox(width: 6),
                  Text(provider['phone'] ?? '---', style: const TextStyle(color: AppColors.textSecondary)),
                ]),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  children: skills.map((s) => _skillChip(s.trim())).toList(),
                ),
                const Divider(height: 32),
                Row(
                  children: [
                    _metaInfo(Icons.schedule, provider['work_schedule'] ?? 'No schedule'),
                    const SizedBox(width: 24),
                    _metaInfo(Icons.location_on_outlined, provider['location_unit'] ?? 'Unassigned'),
                    const Spacer(),
                    TextButton(onPressed: () => _showProviderForm(provider), child: const Text('Edit Profile')),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusBadge(String status) {
    Color color = Colors.grey;
    if (status.contains('Active')) color = Colors.green;
    if (status.contains('Assignment')) color = Colors.blue;
    if (status.contains('Leave')) color = Colors.orange;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
      child: Text(status, textAlign: TextAlign.center, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w900)),
    );
  }

  Widget _skillChip(String label) {
    if (label.isEmpty) return const SizedBox.shrink();
    return Chip(
      label: Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
      backgroundColor: const Color(0xFFF0F2F5),
      padding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
    );
  }

  Widget _metaInfo(IconData icon, String text) {
    return Row(children: [
      Icon(icon, size: 16, color: AppColors.primary),
      const SizedBox(width: 6),
      Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
    ]);
  }
}