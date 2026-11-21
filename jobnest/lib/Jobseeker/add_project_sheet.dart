import 'package:flutter/material.dart';
import 'services/seeker_profile_service.dart';

class AddProjectSheet extends StatefulWidget {
  const AddProjectSheet({super.key});

  @override
  State<AddProjectSheet> createState() => _AddProjectSheetState();
}

class _AddProjectSheetState extends State<AddProjectSheet> {
  final Color primaryPurple = const Color(0xFF6C4DF6);
  final Color bgColor = const Color(0xFFF8F9FB);
  bool isOngoing = false;
  bool isSubmitting = false;

  final TextEditingController projectTitleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController technologyController = TextEditingController();
  final TextEditingController roleController = TextEditingController();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final SeekerProfileService _profileService = SeekerProfileService();

  @override
  void dispose() {
    projectTitleController.dispose();
    descriptionController.dispose();
    technologyController.dispose();
    roleController.dispose();
    super.dispose();
  }

  Future<void> _saveProject() async {
    if (!formKey.currentState!.validate()) return;

    setState(() => isSubmitting = true);

    final techList = technologyController.text
        .split(',')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();

    try {
      await _profileService.addProject({
        'project_title': projectTitleController.text.trim(),
        'user_role': roleController.text.trim().isNotEmpty ? roleController.text.trim() : 'Developer',
        'description': descriptionController.text.trim(),
        'is_ongoing': isOngoing,
        'start_year': DateTime.now().year - 1,
        'start_month': 1,
        if (techList.isNotEmpty) 'technologies': techList,
      });

      if (!mounted) return;
      setState(() => isSubmitting = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Project added successfully!')),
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
          "Add Project",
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
                    _buildLabel("Project Title *"),
                    _buildTextField(
                      controller: projectTitleController,
                      hint: "e.g. E-Commerce App",
                      validator: (value) =>
                          (value == null || value.trim().isEmpty)
                          ? "Project title is required"
                          : null,
                    ),
                    const SizedBox(height: 16),

                    _buildLabel("Your Role *"),
                    _buildTextField(
                      controller: roleController,
                      hint: "e.g. Lead Developer",
                      validator: (value) =>
                          (value == null || value.trim().isEmpty)
                          ? "Role is required"
                          : null,
                    ),
                    const SizedBox(height: 16),

                    _buildLabel("Technologies (Comma-separated)"),
                    _buildTextField(
                      controller: technologyController,
                      hint: "e.g. Flutter, Laravel, MySQL",
                    ),
                    const SizedBox(height: 16),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "This project is ongoing",
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                        Switch(
                          value: isOngoing,
                          onChanged: (val) => setState(() => isOngoing = val),
                          activeColor: primaryPurple,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    _buildLabel("Description *"),
                    TextFormField(
                      controller: descriptionController,
                      maxLines: 5,
                      validator: (value) =>
                          (value == null || value.trim().isEmpty)
                          ? "Description is required"
                          : null,
                      decoration: InputDecoration(
                        hintText: "Briefly explain the project...",
                        hintStyle: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 13,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.all(16),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: Colors.grey[200]!),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: Colors.grey[200]!),
                        ),
                      ),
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
                  onPressed: isSubmitting ? null : _saveProject,
                  icon: isSubmitting
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Icon(Icons.check, color: Colors.white),
                  label: Text(
                    isSubmitting ? "Saving..." : "Save Project",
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
