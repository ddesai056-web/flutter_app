import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
// Services & Models
import '../../core/auth_manager.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/seeker_profile_service.dart';
import '../resource/colorsresource.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final Color primaryPurple = ColorsResource.primaryPurple;
  final Color bgColor = ColorsResource.backgroundLight;
  final AuthService _authService = AuthService();
  final SeekerProfileService _seekerProfileService = SeekerProfileService();

  int _selectedTab = 0;
  bool _isLoading = false;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  final TextEditingController roleController = TextEditingController();
  final TextEditingController skillsController = TextEditingController();

  UserModel? _user;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    // 1. Resolve cached user
    if (AuthManager.instance.userModel != null) {
      _user = AuthManager.instance.userModel;
    } else {
      final prefs = await SharedPreferences.getInstance();
      final userStr = prefs.getString('auth_user') ?? prefs.getString('user');
      if (userStr != null) {
        try {
          _user = UserModel.fromJson(jsonDecode(userStr));
        } catch (_) {}
      }
    }

    // 2. Fetch live profile details if needed
    if (_user == null) {
      try {
        _user = await _authService.getMe();
      } catch (_) {}
    }

    if (_user != null && mounted) {
      setState(() {
        firstNameController.text = _user!.firstName.isNotEmpty ? _user!.firstName : _user!.fullName.split(' ').first;
        final nameParts = _user!.fullName.split(' ');
        lastNameController.text = _user!.lastName.isNotEmpty
            ? _user!.lastName
            : (nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '');
        emailController.text = _user!.email;
        phoneController.text = _user!.phone ?? '';
        locationController.text = _user!.location ?? '';
        roleController.text = _user!.headline ?? _user!.currentRole ?? '';
      });
    }

    // 3. Populate headline from live seeker profile
    try {
      final profile = await _seekerProfileService.getProfile();
      final seeker = profile['seeker'] as Map<String, dynamic>?;
      if (seeker != null && mounted) {
        setState(() {
          if (seeker['headline'] != null && seeker['headline'].toString().isNotEmpty) {
            roleController.text = seeker['headline'];
          }
        });
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    locationController.dispose();
    roleController.dispose();
    skillsController.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    if (formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        // Update user basic info
        final updatedUser = await _authService.updateMe({
          'first_name': firstNameController.text.trim(),
          'last_name': lastNameController.text.trim(),
          'phone': phoneController.text.trim(),
          'location': locationController.text.trim(),
        });

        // Update seeker profile info
        await _seekerProfileService.updateProfile({
          'headline': roleController.text.trim(),
          'bio': roleController.text.trim(),
        });

        _user = updatedUser;

        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Profile updated successfully!")),
          );
          Navigator.pop(context, true);
        }
      } catch (e) {
        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(e.toString().replaceAll("Exception: ", ""))));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Edit Profile",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: Form(
        key: formKey,
        child: Column(
          children: [
            Container(
              color: Colors.white,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildTabItem("Personal", 0),
                  _buildTabItem("Professional", 1),
                  _buildTabItem("Education", 2),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20.0),
                child: _selectedTab == 0
                    ? _buildPersonalTab()
                    : _selectedTab == 1
                    ? _buildProfessionalTab()
                    : _buildEducationTab(),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(20.0),
              color: Colors.white,
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveChanges,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryPurple,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          "Save Changes",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabItem(String title, int index) {
    bool isSelected = _selectedTab == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedTab = index),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? primaryPurple : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? primaryPurple : Colors.grey[500],
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildPersonalTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("Basic Information"),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildTextField(
                controller: firstNameController,
                label: "First Name",
                hint: "Dipali",
                validator: (v) => v!.isEmpty ? "Required" : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildTextField(
                controller: lastNameController,
                label: "Last Name",
                hint: "Parabiya",
                validator: (v) => v!.isEmpty ? "Required" : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildTextField(
          controller: emailController,
          label: "Email",
          hint: "email@example.com",
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          controller: phoneController,
          label: "Phone",
          hint: "9876543210",
          keyboardType: TextInputType.phone,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          controller: locationController,
          label: "Location",
          hint: "Ahmedabad, Gujarat",
        ),
      ],
    );
  }

  Widget _buildProfessionalTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("Job Preferences"),
        const SizedBox(height: 16),
        _buildTextField(
          controller: roleController,
          label: "Current Role",
          hint: "Flutter Developer",
        ),
        const SizedBox(height: 16),
        _buildTextField(
          controller: skillsController,
          label: "Skills (comma separated)",
          hint: "Flutter, Dart, Firebase",
          maxLines: 3,
        ),
      ],
    );
  }

  Widget _buildEducationTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("Education"),
        const SizedBox(height: 16),
        Text(
          "Education details are managed in your resume and are not editable here.",
          style: TextStyle(color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) => Text(
    title,
    style: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.bold,
      color: Colors.black87,
    ),
  );

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    String? label,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
        ],
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[200]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[200]!),
            ),
          ),
        ),
      ],
    );
  }
}
