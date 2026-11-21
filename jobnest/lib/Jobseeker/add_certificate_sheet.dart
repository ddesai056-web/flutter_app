import 'package:flutter/material.dart';
import 'services/seeker_profile_service.dart';

class AddCertificateSheet extends StatefulWidget {
  const AddCertificateSheet({super.key});

  @override
  State<AddCertificateSheet> createState() => _AddCertificateSheetState();
}

class _AddCertificateSheetState extends State<AddCertificateSheet> {
  final Color primaryPurple = const Color(0xFF6C4DF6);
  final Color bgColor = const Color(0xFFF8F9FB);
  bool doesNotExpire = true;
  bool isSubmitting = false;

  final TextEditingController certNameController = TextEditingController();
  final TextEditingController orgController = TextEditingController();
  final TextEditingController credentialIdController = TextEditingController();
  final TextEditingController credentialUrlController = TextEditingController();

  DateTime? issueDate;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final SeekerProfileService _profileService = SeekerProfileService();

  @override
  void dispose() {
    certNameController.dispose();
    orgController.dispose();
    credentialIdController.dispose();
    credentialUrlController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1990),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => issueDate = picked);
    }
  }

  Future<void> _saveCertificate() async {
    if (!formKey.currentState!.validate()) return;

    setState(() => isSubmitting = true);

    try {
      final issueStr = issueDate != null
          ? "${issueDate!.year}-${issueDate!.month.toString().padLeft(2, '0')}-${issueDate!.day.toString().padLeft(2, '0')}"
          : "${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}";

      await _profileService.addCertification({
        'certification_name': certNameController.text.trim(),
        'issuing_organization': orgController.text.trim(),
        'issue_date': issueStr,
        if (credentialIdController.text.trim().isNotEmpty) 'credential_id': credentialIdController.text.trim(),
        if (credentialUrlController.text.trim().isNotEmpty) 'credential_url': credentialUrlController.text.trim(),
      });

      if (!mounted) return;
      setState(() => isSubmitting = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Certificate added successfully!')),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))),
      );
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
          "Add Certificate",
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
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLabel("Certificate Name *"),
                    _buildTextField(
                      controller: certNameController,
                      hint: "e.g. AWS Certified Developer",
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "Certificate name is required";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    _buildLabel("Issuing Organization *"),
                    _buildTextField(
                      controller: orgController,
                      hint: "e.g. Amazon Web Services",
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "Issuing organization is required";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    _buildLabel("Issue Date"),
                    OutlinedButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_today_outlined, size: 16),
                      label: Text(
                        issueDate == null
                            ? "Select Date (Defaults to Today)"
                            : "${issueDate!.year}-${issueDate!.month.toString().padLeft(2, '0')}-${issueDate!.day.toString().padLeft(2, '0')}",
                      ),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(height: 16),

                    _buildLabel("Credential ID (Optional)"),
                    _buildTextField(
                      controller: credentialIdController,
                      hint: "e.g. UC-12345678",
                    ),
                    const SizedBox(height: 16),

                    _buildLabel("Credential URL (Optional)"),
                    _buildTextField(
                      controller: credentialUrlController,
                      hint: "e.g. https://udemy.com/certificate/...",
                    ),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(24.0),
              color: Colors.white,
              child: SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  onPressed: isSubmitting ? null : _saveCertificate,
                  icon: isSubmitting
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Icon(Icons.check, color: Colors.white),
                  label: Text(
                    isSubmitting ? "Saving..." : "Save Certificate",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryPurple,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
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

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey[200]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey[200]!),
        ),
      ),
    );
  }
}
