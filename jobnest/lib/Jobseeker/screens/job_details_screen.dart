import 'package:flutter/material.dart';
import '../models/job_model.dart';
import '../services/job_service.dart';
import '../services/saved_service.dart';
import 'application_form_screen.dart';

import '../resource/colorsresource.dart';

class JobDetailsScreen extends StatefulWidget {
  final int jobId;

  const JobDetailsScreen({super.key, required this.jobId});

  @override
  State<JobDetailsScreen> createState() => _JobDetailsScreenState();
}

class _JobDetailsScreenState extends State<JobDetailsScreen> {
  final Color primaryPurple = ColorsResource.primaryPurple;
  final Color bgColor = ColorsResource.backgroundLight;
  final JobService _jobService = JobService();
  final SavedService _savedService = SavedService();

  JobModel? _job;
  bool _isLoading = true;
  bool _isSaving = false;
  bool _isSaved = false;

  @override
  void initState() {
    super.initState();
    _fetchJobDetails();
  }

  Future<void> _fetchJobDetails() async {
    try {
      final job = await _jobService.fetchJobDetails(widget.jobId);
      if (!mounted) return;
      setState(() {
        _job = job;
        _isSaved = job.isSaved;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load job details: $e')),
      );
    }
  }

  Future<void> _toggleSave() async {
    if (_job == null || _isSaving) return;
    setState(() => _isSaving = true);
    try {
      if (_isSaved) {
        await _savedService.removeSavedJob(widget.jobId);
        if (mounted) {
          setState(() {
            _isSaved = false;
            _isSaving = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Removed from saved jobs')),
          );
        }
      } else {
        await _savedService.saveJob(widget.jobId);
        if (mounted) {
          setState(() {
            _isSaved = true;
            _isSaving = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Job saved!')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceAll("Exception: ", ""))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(backgroundColor: Colors.white, elevation: 0),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_job == null) {
      return Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(backgroundColor: Colors.white, elevation: 0),
        body: const Center(child: Text("Job not found or no longer available.")),
      );
    }

    final job = _job!;
    final companyInitial = job.companyName != null && job.companyName!.isNotEmpty 
        ? job.companyName![0] 
        : 'C';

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
          "Job Details",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              _isSaved ? Icons.bookmark : Icons.bookmark_border,
              color: _isSaved ? primaryPurple : Colors.black,
            ),
            onPressed: _toggleSave,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Header Card ---
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: primaryPurple.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(
                            companyInitial,
                            style: TextStyle(color: primaryPurple, fontWeight: FontWeight.bold, fontSize: 24),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              job.jobTitle,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              job.companyName ?? 'Company',
                              style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      _buildTag(job.jobType ?? 'Full Time'),
                      const SizedBox(width: 8),
                      if (job.industry != null) _buildTag(job.industry!),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // --- Job Info Row ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildInfoItem(Icons.location_on_outlined, "Location", job.location ?? 'Remote'),
                _buildInfoItem(Icons.attach_money, "Salary", job.salaryRange),
                _buildInfoItem(Icons.access_time, "Posted", "Recently"), // Replace with formatted date if needed
              ],
            ),
            const SizedBox(height: 24),

            // --- Job Description ---
            _buildSectionTitle("Job Description"),
            const SizedBox(height: 12),
            Text(
              job.jobDescription ?? "No description provided.",
              style: TextStyle(fontSize: 13, color: Colors.grey[700], height: 1.6),
            ),
            const SizedBox(height: 32),

            // ============================================
            // APPLY NOW BUTTON
            // ============================================
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: job.hasApplied
                    ? null
                    : () async {
                        final applied = await Navigator.push<bool>(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ApplicationFormScreen(jobId: job.jobId),
                          ),
                        );
                        if (applied == true) {
                          _fetchJobDetails();
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: job.hasApplied ? Colors.grey : primaryPurple,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: Text(
                  job.hasApplied ? "Applied" : "Apply Now",
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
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
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
    );
  }

  Widget _buildTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: primaryPurple.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(color: primaryPurple, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: primaryPurple, size: 24),
        const SizedBox(height: 8),
        Text(label, style: TextStyle(fontSize: 11, color: Colors.grey[500])),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
      ],
    );
  }
}