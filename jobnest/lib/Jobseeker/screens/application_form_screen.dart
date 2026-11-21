import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

import '../models/user_model.dart';
import '../models/resume_model.dart';
import '../../core/auth_manager.dart';
import '../services/job_service.dart';
import '../services/seeker_profile_service.dart';
import '../resource/colorsresource.dart';

class ApplicationFormScreen extends StatefulWidget {
  final int jobId;
  const ApplicationFormScreen({super.key, required this.jobId});

  @override
  State<ApplicationFormScreen> createState() => _ApplicationFormScreenState();
}

class _ApplicationFormScreenState extends State<ApplicationFormScreen> {
  final Color primaryPurple = ColorsResource.primaryPurple;
  final Color bgColor = ColorsResource.backgroundLight;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _coverLetterController = TextEditingController();

  final JobService _jobService = JobService();
  final SeekerProfileService _profileService = SeekerProfileService();

  UserModel? _currentUser;
  List<ResumeModel> _resumes = [];
  int? _selectedResumeId;
  bool _isLoadingResumes = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    UserModel? user = AuthManager.instance.userModel;
    if (user == null) {
      final prefs = await SharedPreferences.getInstance();
      final userStr = prefs.getString('auth_user') ?? prefs.getString('user');
      if (userStr != null) {
        try {
          user = UserModel.fromJson(jsonDecode(userStr));
        } catch (_) {}
      }
    }

    if (user != null) {
      setState(() {
        _currentUser = user;
        _nameController.text = user!.fullName;
        _emailController.text = user.email;
        _phoneController.text = user.phone ?? '';
      });
    }

    try {
      final resumes = await _profileService.getResumes();
      if (mounted) {
        setState(() {
          _resumes = resumes;
          _isLoadingResumes = false;
          if (_resumes.isNotEmpty) {
            final primary = _resumes.firstWhere(
              (r) => r.isPrimary,
              orElse: () => _resumes.first,
            );
            _selectedResumeId = primary.resumeId;
          }
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingResumes = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _coverLetterController.dispose();
    super.dispose();
  }

  Future<void> _submitApplication() async {
    setState(() => _isSubmitting = true);

    try {
      await _jobService.applyToJob(
        widget.jobId,
        resumeId: _selectedResumeId,
        coverLetter: _coverLetterController.text.trim().isNotEmpty
            ? _coverLetterController.text.trim()
            : null,
      );

      if (!mounted) return;
      setState(() => _isSubmitting = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Application Submitted Successfully!")),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString().replaceAll("Exception: ", ""))));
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
          "Apply for Job",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Personal Information Section ---
            _buildSectionTitle("Personal Information"),
            const SizedBox(height: 16),
            _buildTextField(
              label: "Full Name",
              hint: "John Doe",
              controller: _nameController,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              label: "Email Address",
              hint: "john@example.com",
              controller: _emailController,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              label: "Phone Number",
              hint: "+91 9876543210",
              controller: _phoneController,
            ),
            const SizedBox(height: 24),

            // --- Resume Selection Section ---
            _buildSectionTitle("Select Resume"),
            const SizedBox(height: 12),
            _isLoadingResumes
                ? const Center(child: Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator()))
                : _resumes.isEmpty
                    ? Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey[200]!),
                        ),
                        child: const Text(
                          "No resumes uploaded yet. Upload a resume in Profile > Manage Resumes or apply without attaching one.",
                          style: TextStyle(color: Colors.grey, fontSize: 13),
                        ),
                      )
                    : Column(
                        children: _resumes.map((resume) {
                          final isSelected = _selectedResumeId == resume.resumeId;
                          return InkWell(
                            onTap: () {
                              setState(() {
                                _selectedResumeId = resume.resumeId;
                              });
                            },
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isSelected ? primaryPurple : Colors.grey[300]!,
                                  width: isSelected ? 2 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.description_outlined,
                                    color: isSelected ? primaryPurple : Colors.grey,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          resume.fileName,
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(
                                          "${(resume.fileSizeBytes / 1024).toStringAsFixed(1)} KB ${resume.isPrimary ? '• Primary' : ''}",
                                          style: TextStyle(color: Colors.grey[600], fontSize: 11),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Radio<int>(
                                    value: resume.resumeId,
                                    groupValue: _selectedResumeId,
                                    activeColor: primaryPurple,
                                    onChanged: (val) {
                                      setState(() {
                                        _selectedResumeId = val;
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
            const SizedBox(height: 24),

            // --- Cover Letter Section ---
            _buildSectionTitle("Cover Letter (Optional)"),
            const SizedBox(height: 12),
            _buildTextField(
              hint: "Tell us why you're a great fit for this role...",
              maxLines: 6,
              controller: _coverLetterController,
            ),
            const SizedBox(height: 32),

            // --- Submit Button ---
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitApplication,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryPurple,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : const Text(
                        "Submit Application",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
    );
  }

  Widget _buildTextField({
    required String hint,
    required TextEditingController controller,
    String? label,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
        ],
        TextFormField(
          controller: controller,
          maxLines: maxLines,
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
