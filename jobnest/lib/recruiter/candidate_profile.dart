import 'package:flutter/material.dart';
import 'resources/textplaceholder.dart';
import 'candidate_ui.dart';
import 'schedule_interview.dart';
import 'services/recruiter_service.dart';
import 'models/recruiter_models.dart';
import 'resources/colorsresource.dart';

class CandidateProfile extends StatefulWidget {
  final int? applicationId;
  const CandidateProfile({super.key, this.applicationId});

  @override
  State<CandidateProfile> createState() => _CandidateProfileState();
}

class _CandidateProfileState extends State<CandidateProfile> {
  final RecruiterService _recruiterService = RecruiterService();
  Map<String, dynamic>? _applicationDetails;
  bool _isLoading = true;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _loadApplicationDetails();
  }

  Future<void> _loadApplicationDetails() async {
    if (widget.applicationId == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      final data = await _recruiterService.getApplicationDetails(widget.applicationId!);
      if (mounted) {
        setState(() {
          _applicationDetails = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _shortlist() async {
    if (widget.applicationId == null) return;
    setState(() => _isProcessing = true);
    try {
      await _recruiterService.shortlistApplicant(widget.applicationId!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Candidate shortlisted successfully!')),
        );
        _loadApplicationDetails();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _selectCandidate() async {
    if (widget.applicationId == null) return;
    setState(() => _isProcessing = true);
    try {
      await _recruiterService.selectApplicant(widget.applicationId!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Candidate selected successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        _loadApplicationDetails();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _reject() async {
    if (widget.applicationId == null) return;
    setState(() => _isProcessing = true);
    try {
      await _recruiterService.rejectApplicant(widget.applicationId!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Candidate rejected.')),
        );
        _loadApplicationDetails();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final candidate = _applicationDetails?['candidate'] as Map<String, dynamic>?;
    final job = _applicationDetails?['job'] as Map<String, dynamic>?;
    final resume = _applicationDetails?['resume'] as Map<String, dynamic>?;
    final experiences = _applicationDetails?['work_experiences'] as List? ?? [];
    final educations = _applicationDetails?['educations'] as List? ?? [];
    final skills = _applicationDetails?['skills'] as List? ?? [];
    final currentStatus = (_applicationDetails?['application_status'] ?? 'new').toString();
    final statusHistory = _applicationDetails?['status_history'] as List? ?? [];
    final interviews = _applicationDetails?['interviews'] as List? ?? [];

    final name = candidate?['full_name'] ?? 'Candidate Name';
    final initial = name.isNotEmpty ? name[0] : 'C';
    final role = candidate?['headline'] ?? job?['job_title'] ?? 'Applicant';
    final email = candidate?['email'] ?? 'Not provided';
    final phone = candidate?['phone'] ?? 'Not provided';

    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context, true);
        return false;
      },
      child: CandidateShell(
        title: TextPlaceholder.candidateProfile,
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: ColorsResource.primary.withOpacity(0.1),
                    child: Text(
                      initial,
                      style: const TextStyle(fontSize: 22, color: ColorsResource.primary, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        Text(role, style: TextStyle(fontSize: 13, color: Colors.grey[600])),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: ColorsResource.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            currentStatus.toUpperCase(),
                            style: const TextStyle(color: ColorsResource.primary, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(Icons.email_outlined, size: 16, color: Colors.grey),
                  const SizedBox(width: 8),
                  Text(email, style: const TextStyle(fontSize: 12)),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.phone_outlined, size: 16, color: Colors.grey),
                  const SizedBox(width: 8),
                  Text(phone, style: const TextStyle(fontSize: 12)),
                ],
              ),
              const SizedBox(height: 18),
              const Divider(),
              const SizedBox(height: 12),

              // Education
              CandidateSection(
                icon: Icons.school_outlined,
                title: TextPlaceholder.education,
                child: educations.isEmpty
                    ? const Text('No education listed', style: TextStyle(fontSize: 11, color: Colors.grey))
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: educations.map((edu) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 6.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${edu['degree_name'] ?? edu['degree_major'] ?? ''} in ${edu['field_of_study'] ?? ''}',
                                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                                ),
                                Text('${edu['institution_name'] ?? edu['school_university'] ?? ''} • ${edu['end_year'] ?? ''}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
              ),
              const SizedBox(height: 12),

              // Experience
              CandidateSection(
                icon: Icons.work_outline,
                title: TextPlaceholder.experience,
                child: experiences.isEmpty
                    ? const Text('No experience listed', style: TextStyle(fontSize: 11, color: Colors.grey))
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: experiences.map((exp) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 6.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${exp['job_title'] ?? ''} at ${exp['company_name'] ?? ''}',
                                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                                ),
                                Text('${exp['start_date'] ?? ''} - ${exp['is_current'] == 1 || exp['currently_working'] == true ? 'Present' : exp['end_date'] ?? ''}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
              ),
              const SizedBox(height: 12),

              // Skills
              CandidateSection(
                icon: Icons.psychology_outlined,
                title: TextPlaceholder.skills,
                child: skills.isEmpty
                    ? const Text('No skills listed', style: TextStyle(fontSize: 11, color: Colors.grey))
                    : Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: skills.map((s) {
                          final skillName = s is Map ? (s['skill_name'] ?? '') : s.toString();
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: ColorsResource.primaryLight.withOpacity(0.5),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(skillName, style: const TextStyle(fontSize: 11, color: ColorsResource.primary)),
                          );
                        }).toList(),
                      ),
              ),
              const SizedBox(height: 18),

              const Text(
                TextPlaceholder.resume,
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.picture_as_pdf, color: Colors.red),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        resume?['file_name'] ?? 'Resume.pdf',
                        style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Dynamic Recruiter Actions
              if (currentStatus == 'rejected') ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: const Center(
                    child: Text(
                      'Candidate Rejected',
                      style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ] else if (currentStatus == 'selected' || currentStatus == 'hired') ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: const Center(
                    child: Text(
                      'Candidate Selected & Hired',
                      style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ] else ...[
                Row(
                  children: [
                    if (currentStatus == 'interview') ...[
                      Expanded(
                        child: CandidatePrimaryButton(
                          text: 'Select Candidate',
                          icon: Icons.check_circle_outline,
                          onPressed: () {
                            if (!_isProcessing) _selectCandidate();
                          },
                        ),
                      ),
                    ] else ...[
                      Expanded(
                        child: CandidatePrimaryButton(
                          text: currentStatus == 'shortlisted' ? 'Schedule Interview' : TextPlaceholder.shortlist,
                          icon: currentStatus == 'shortlisted' ? Icons.calendar_month_outlined : Icons.check,
                          onPressed: () async {
                            if (_isProcessing) return;
                            if (currentStatus == 'shortlisted') {
                              final scheduled = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ScheduleInterview(applicationId: widget.applicationId),
                                ),
                              );
                              if (scheduled == true) {
                                _loadApplicationDetails();
                              }
                            } else {
                              _shortlist();
                            }
                          },
                        ),
                      ),
                    ],
                    const SizedBox(width: 12),
                    Expanded(
                      child: CandidateOutlineButton(
                        text: TextPlaceholder.reject,
                        onPressed: () {
                          if (!_isProcessing) _reject();
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
