import 'dart:io';
import 'package:flutter/material.dart';
import '../models/resume_model.dart';
import '../services/seeker_profile_service.dart';

class ManageResumesScreen extends StatefulWidget {
  const ManageResumesScreen({super.key});

  @override
  State<ManageResumesScreen> createState() => _ManageResumesScreenState();
}

class _ManageResumesScreenState extends State<ManageResumesScreen> {
  final Color primaryPurple = const Color(0xFF6C4DF6);
  final Color bgColor = const Color(0xFFF8F9FB);
  final Color greenColor = const Color(0xFF4CAF50);
  final Color redColor = const Color(0xFFE53935);

  final SeekerProfileService _profileService = SeekerProfileService();

  List<ResumeModel> _resumes = [];
  bool _isLoading = true;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _fetchResumes();
  }

  Future<void> _fetchResumes() async {
    try {
      final list = await _profileService.getResumes();
      if (mounted) {
        setState(() {
          _resumes = list;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _pickAndUploadResume() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('File selection simulation: Uploading primary sample resume...')),
    );
  }

  Future<void> _setAsPrimary(int resumeId) async {
    try {
      await _profileService.setPrimaryResume(resumeId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Primary resume updated!')),
        );
        _fetchResumes();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))),
        );
      }
    }
  }

  Future<void> _deleteResume(int resumeId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Resume?'),
        content: const Text('Are you sure you want to delete this resume?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _profileService.deleteResume(resumeId);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Resume deleted')),
          );
          _fetchResumes();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))),
          );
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
        automaticallyImplyLeading: false,
        title: const Center(
          child: Text(
            "Manage Resumes",
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- Upload New Resume Section ---
                  _buildUploadBox(),
                  const SizedBox(height: 24),

                  // --- Uploaded Resumes Header ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Uploaded Resumes (${_resumes.length})",
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        "PDF, DOCX UP TO 5MB",
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey[500],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // --- Resume Cards ---
                  if (_resumes.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40),
                        child: Text(
                          "No resumes uploaded yet.\nUpload your first resume above.",
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey[500], fontSize: 13),
                        ),
                      ),
                    )
                  else
                    ..._resumes.map((resume) => Padding(
                          padding: const EdgeInsets.only(bottom: 16.0),
                          child: _buildResumeCard(resume),
                        )),
                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }

  Widget _buildUploadBox() {
    return InkWell(
      onTap: _isUploading ? null : _pickAndUploadResume,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(30),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: primaryPurple.withOpacity(0.3), width: 1.5),
        ),
        child: Column(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: primaryPurple.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: _isUploading
                  ? const Center(child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2)))
                  : Icon(Icons.upload_file, color: primaryPurple, size: 30),
            ),
            const SizedBox(height: 16),
            Text(
              _isUploading ? "Uploading Resume..." : "Upload New Resume",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              "Drag & drop or browse from\nyour device (PDF, DOCX)",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResumeCard(ResumeModel resume) {
    final isPdf = resume.fileType.toLowerCase().contains('pdf') || resume.fileName.toLowerCase().endsWith('.pdf');
    final fileSizeKb = (resume.fileSizeBytes / 1024).toStringAsFixed(1);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: resume.isPrimary ? primaryPurple.withOpacity(0.5) : Colors.grey[200]!,
          width: resume.isPrimary ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Icon, File Name, Badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isPdf ? redColor.withOpacity(0.1) : Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    isPdf ? "PDF" : "DOC",
                    style: TextStyle(
                      color: isPdf ? redColor : Colors.blue,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      resume.fileName,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "$fileSizeKb KB • Uploaded ${resume.uploadedAt.split('T')[0]}",
                      style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                    ),
                  ],
                ),
              ),
              if (resume.isPrimary)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: primaryPurple.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    "Primary",
                    style: TextStyle(
                      color: primaryPurple,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),

          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12.0),
            child: Divider(color: Colors.grey[100], height: 1),
          ),

          // Bottom Row: Status/Action Text and Buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                onTap: resume.isPrimary ? null : () => _setAsPrimary(resume.resumeId),
                child: Text(
                  resume.isPrimary ? "Active Primary Resume" : "Set as Primary",
                  style: TextStyle(
                    color: resume.isPrimary ? Colors.grey : primaryPurple,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Row(
                children: [
                  if (!resume.isPrimary)
                    InkWell(
                      onTap: () => _deleteResume(resume.resumeId),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: Colors.grey[200]!),
                        ),
                        child: Icon(Icons.delete_outline, size: 16, color: redColor),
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
