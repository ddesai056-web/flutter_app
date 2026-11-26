import 'dart:io';
import 'package:flutter/material.dart';
import 'resources/textplaceholder.dart';
import 'package:jobnest/recruiter/recruiter_dashboard.dart';
import 'resources/colorsresource.dart';
import '../Jobseeker/services/auth_service.dart';

class RegisterCompany extends StatefulWidget {
  const RegisterCompany({super.key});

  @override
  State<RegisterCompany> createState() => _RegisterCompanyState();
}

class _RegisterCompanyState extends State<RegisterCompany> {
  final _formKey = GlobalKey<FormState>();
  final AuthService _authService = AuthService();

  final _recruiterNameController = TextEditingController();
  final _recruiterPhoneController = TextEditingController();
  final _recruiterEmailController = TextEditingController();
  String? selectedGender;

  final _companyNameController = TextEditingController();
  final _industryController = TextEditingController();
  final _websiteController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _companyEmailController = TextEditingController();
  final _companyPhoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _cityController = TextEditingController();
  final _fullAddressController = TextEditingController();

  File? _logoFile;
  bool _isLoading = false;

  @override
  void dispose() {
    _recruiterNameController.dispose();
    _recruiterPhoneController.dispose();
    _recruiterEmailController.dispose();
    _companyNameController.dispose();
    _industryController.dispose();
    _websiteController.dispose();
    _descriptionController.dispose();
    _companyEmailController.dispose();
    _companyPhoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _cityController.dispose();
    _fullAddressController.dispose();
    super.dispose();
  }

  Future<void> _pickLogo() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Logo upload: Select logo from file manager.')),
    );
  }

  Future<void> _registerCompany() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Passwords do not match')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _authService.registerRecruiter(
        recruiterName: _recruiterNameController.text.trim(),
        recruiterEmail: _recruiterEmailController.text.trim(),
        recruiterPhone: _recruiterPhoneController.text.trim(),
        gender: selectedGender,
        password: _passwordController.text,
        passwordConfirmation: _confirmPasswordController.text,
        termsAccepted: true,
        companyName: _companyNameController.text.trim(),
        industry: _industryController.text.trim().isNotEmpty ? _industryController.text.trim() : null,
        website: _websiteController.text.trim().isNotEmpty ? _websiteController.text.trim() : null,
        companyDescription: _descriptionController.text.trim().isNotEmpty ? _descriptionController.text.trim() : null,
        companyEmail: _companyEmailController.text.trim().isNotEmpty ? _companyEmailController.text.trim() : null,
        companyPhone: _companyPhoneController.text.trim().isNotEmpty ? _companyPhoneController.text.trim() : null,
        city: _cityController.text.trim().isNotEmpty ? _cityController.text.trim() : null,
        fullAddress: _fullAddressController.text.trim().isNotEmpty ? _fullAddressController.text.trim() : null,
        companyLogo: _logoFile,
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Company and Recruiter registered successfully!')),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const RecruiterDashboard()),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))),
      );
    }
  }

  Widget field(
    String label, {
    required TextEditingController controller,
    TextInputType? keyboardType,
    int maxLines = 1,
    bool obscureText = false,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        obscureText: obscureText,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: ColorsResource.textDark,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsResource.background,
      appBar: AppBar(
        title: const Text(TextPlaceholder.createCompanyAccount),
        backgroundColor: ColorsResource.white,
        foregroundColor: ColorsResource.textDark,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Upload Logo
              InkWell(
                onTap: _pickLogo,
                child: Container(
                  height: 100,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: ColorsResource.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: ColorsResource.border,
                    ),
                  ),
                  child: Center(
                    child: _logoFile != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(_logoFile!, height: 90, fit: BoxFit.contain),
                          )
                        : const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.upload_outlined, size: 28),
                              SizedBox(height: 5),
                              Text('Upload Logo'),
                            ],
                          ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Recruiter Information
              sectionTitle('Recruiter Information'),
              const SizedBox(height: 8),

              field(
                'Recruiter Name',
                controller: _recruiterNameController,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Recruiter name is required' : null,
              ),

              field(
                'Recruiter Phone Number',
                controller: _recruiterPhoneController,
                keyboardType: TextInputType.phone,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Phone number is required' : null,
              ),

              field(
                'Recruiter Email',
                controller: _recruiterEmailController,
                keyboardType: TextInputType.emailAddress,
                validator: (v) => (v == null || !v.contains('@')) ? 'Valid email is required' : null,
              ),

              // Gender Dropdown
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: DropdownButtonFormField<String>(
                  initialValue: selectedGender,
                  decoration: InputDecoration(
                    labelText: 'Gender',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'Male', child: Text('Male')),
                    DropdownMenuItem(value: 'Female', child: Text('Female')),
                    DropdownMenuItem(value: 'Other', child: Text('Other')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      selectedGender = value;
                    });
                  },
                ),
              ),

              const SizedBox(height: 15),

              // Company Information
              sectionTitle('Company Information'),
              const SizedBox(height: 8),

              field(
                TextPlaceholder.companyName,
                controller: _companyNameController,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Company name is required' : null,
              ),

              field(
                TextPlaceholder.industry,
                controller: _industryController,
              ),

              field(
                TextPlaceholder.website,
                controller: _websiteController,
                keyboardType: TextInputType.url,
              ),

              field(
                TextPlaceholder.companyDescription,
                controller: _descriptionController,
                maxLines: 3,
              ),

              const SizedBox(height: 15),

              // Contact Information
              sectionTitle(TextPlaceholder.contactInformation),
              const SizedBox(height: 8),

              field(
                TextPlaceholder.email,
                controller: _companyEmailController,
                keyboardType: TextInputType.emailAddress,
              ),

              field(
                TextPlaceholder.phoneNumber,
                controller: _companyPhoneController,
                keyboardType: TextInputType.phone,
              ),

              field(
                TextPlaceholder.password,
                controller: _passwordController,
                obscureText: true,
                validator: (v) => (v == null || v.length < 8) ? 'Password must be at least 8 characters' : null,
              ),

              field(
                TextPlaceholder.confirmPassword,
                controller: _confirmPasswordController,
                obscureText: true,
                validator: (v) => (v != _passwordController.text) ? 'Passwords do not match' : null,
              ),

              field(
                TextPlaceholder.city,
                controller: _cityController,
              ),

              field(
                'Full Address',
                controller: _fullAddressController,
                maxLines: 2,
              ),

              const SizedBox(height: 20),

              // Register Company Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _registerCompany,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorsResource.primary,
                    foregroundColor: ColorsResource.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Text('Register Company'),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
