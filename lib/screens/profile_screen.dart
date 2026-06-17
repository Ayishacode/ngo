// profile_screen.dart
// Task 9 – Profile Screen
// Displays volunteer info, events joined, and allows editing profile.

import 'package:flutter/material.dart';
import '../models/volunteer.dart';
import '../services/api_service.dart';
import '../config/app_config.dart';
import '../widgets/loading_widget.dart' as lw;

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ApiService _apiService = ApiService();

  Volunteer? _volunteer;
  List<Event> _registeredEvents = [];
  bool _isLoading = true;
  bool _isEditing = false;

  // Edit form controllers
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  final _cityController = TextEditingController();
  final _interestsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _cityController.dispose();
    _interestsController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    setState(() => _isLoading = true);

    try {
      final volunteer = await _apiService.loadVolunteerProfile();
      final registeredIds = await _apiService.loadRegisteredEventIds();
      final allEvents = await _apiService.fetchEvents();

      final myEvents =
          allEvents.where((e) => registeredIds.contains(e.id)).toList();

      if (mounted) {
        setState(() {
          _volunteer = volunteer;
          _registeredEvents = myEvents;
          _isLoading = false;
        });

        if (volunteer != null) {
          _nameController.text = volunteer.fullName;
          _emailController.text = volunteer.email;
          _mobileController.text = volunteer.mobileNumber;
          _cityController.text = volunteer.city;
          _interestsController.text = volunteer.interests;
        }
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final updated = _volunteer!.copyWith(
      fullName: _nameController.text.trim(),
      email: _emailController.text.trim(),
      mobileNumber: _mobileController.text.trim(),
      city: _cityController.text.trim(),
      interests: _interestsController.text.trim(),
    );

    await _apiService.saveVolunteerProfile(updated);

    if (mounted) {
      setState(() {
        _volunteer = updated;
        _isEditing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully!'),
          backgroundColor: Color(0xFF2E7D32),
        ),
      );
    }
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await _apiService.clearAllData();
              if (!mounted) return;
              Navigator.pop(ctx);
              // ignore: use_build_context_synchronously
              Navigator.pushReplacementNamed(context, '/login');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        title: const Text(
          'My Profile',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (!_isLoading && _volunteer != null)
            IconButton(
              icon: Icon(_isEditing ? Icons.close : Icons.edit),
              tooltip: _isEditing ? 'Cancel' : 'Edit Profile',
              onPressed: () => setState(() => _isEditing = !_isEditing),
            ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: _logout,
          ),
        ],
      ),
      body: _isLoading
          ? const lw.LoadingWidget(message: 'Loading profile...')
          : _volunteer == null
              ? _buildNoProfile()
              : _isEditing
                  ? _buildEditForm()
                  : _buildProfileView(),
    );
  }

  Widget _buildNoProfile() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.person_off, size: 64, color: Colors.grey),
          const SizedBox(height: 12),
          const Text('No profile found.',
              style: TextStyle(fontSize: 16, color: Colors.grey)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () =>
                Navigator.pushReplacementNamed(context, '/login'),
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2E7D32),
                foregroundColor: Colors.white),
            child: const Text('Register'),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConfig.defaultPadding),
      child: Column(
        children: [
          // Avatar + name
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 48,
                  backgroundColor: const Color(0xFF2E7D32),
                  child: Text(
                    _volunteer!.fullName.isNotEmpty
                        ? _volunteer!.fullName[0].toUpperCase()
                        : '?',
                    style: const TextStyle(
                        fontSize: 36,
                        color: Colors.white,
                        fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _volunteer!.fullName,
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  _volunteer!.city,
                  style: const TextStyle(
                      fontSize: 14, color: Color(0xFF757575)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Info card
          Card(
            elevation: 3,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _profileRow(Icons.email, 'Email', _volunteer!.email),
                  const Divider(),
                  _profileRow(
                      Icons.phone, 'Mobile', _volunteer!.mobileNumber),
                  const Divider(),
                  _profileRow(
                      Icons.location_city, 'City', _volunteer!.city),
                  const Divider(),
                  _profileRow(
                      Icons.favorite, 'Interests', _volunteer!.interests),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Events joined
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Events Joined (${_registeredEvents.length})',
              style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B5E20)),
            ),
          ),
          const SizedBox(height: 8),

          if (_registeredEvents.isEmpty)
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: const Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.event_busy, color: Colors.grey),
                    SizedBox(width: 8),
                    Text(
                      'No events joined yet.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            )
          else
            ...(_registeredEvents.map((event) => Card(
                  elevation: 2,
                  margin: const EdgeInsets.only(bottom: 8),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFF2E7D32),
                      child: Icon(Icons.event, color: Colors.white, size: 20),
                    ),
                    title: Text(event.name,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(event.location,
                        style: const TextStyle(fontSize: 12)),
                  ),
                ))),
        ],
      ),
    );
  }

  Widget _profileRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF2E7D32), size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 11,
                        color: Colors.grey,
                        fontWeight: FontWeight.w600)),
                Text(value,
                    style: const TextStyle(fontSize: 15, color: Colors.black87)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConfig.defaultPadding),
      child: Card(
        elevation: 4,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Edit Profile',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1B5E20)),
                ),
                const SizedBox(height: 16),
                _editField(_nameController, 'Full Name', Icons.person,
                    (v) => v!.isEmpty ? 'Required' : null),
                const SizedBox(height: 14),
                _editField(
                  _emailController,
                  'Email',
                  Icons.email,
                  (v) {
                    if (v == null || v.isEmpty) return 'Required';
                    if (!v.contains('@')) return 'Invalid email';
                    return null;
                  },
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 14),
                _editField(
                  _mobileController,
                  'Mobile Number',
                  Icons.phone,
                  (v) {
                    if (v == null || v.isEmpty) return 'Required';
                    if (v.length < 7) return 'Invalid number';
                    return null;
                  },
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 14),
                _editField(_cityController, 'City', Icons.location_city,
                    (v) => v!.isEmpty ? 'Required' : null),
                const SizedBox(height: 14),
                _editField(_interestsController, 'Interests', Icons.favorite,
                    (v) => v!.isEmpty ? 'Required' : null,
                    maxLines: 2),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () =>
                            setState(() => _isEditing = false),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: const BorderSide(color: Color(0xFF2E7D32)),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text('Cancel',
                            style: TextStyle(color: Color(0xFF2E7D32))),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _saveProfile,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2E7D32),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text('Save Changes'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _editField(
    TextEditingController controller,
    String label,
    IconData icon,
    String? Function(String?) validator, {
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFF2E7D32)),
        border:
            OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide:
              const BorderSide(color: Color(0xFF2E7D32), width: 2),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }
}
