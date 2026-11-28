import 'package:flutter/material.dart';
import 'resources/textplaceholder.dart';
import 'candidate_ui.dart';
import 'services/recruiter_service.dart';
import 'resources/colorsresource.dart';

class ScheduleInterview extends StatefulWidget {
  final int? applicationId;
  const ScheduleInterview({super.key, this.applicationId});

  @override
  State<ScheduleInterview> createState() => _ScheduleInterviewState();
}

class _ScheduleInterviewState extends State<ScheduleInterview> {
  final RecruiterService _recruiterService = RecruiterService();

  DateTime? interviewDate;
  TimeOfDay? interviewTime;
  String platform = 'online';
  final meetingController = TextEditingController();

  Map<String, dynamic>? _applicationDetails;
  bool _isLoading = true;
  bool _isSubmitting = false;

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

  Future<void> chooseDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (date != null) {
      setState(() => interviewDate = date);
    }
  }

  Future<void> chooseTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 10, minute: 0),
    );

    if (time != null) {
      setState(() => interviewTime = time);
    }
  }

  Future<void> _scheduleInterview() async {
    if (widget.applicationId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error: No application ID provided.')),
      );
      return;
    }

    if (interviewDate == null || interviewTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select interview date and time.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final dateStr =
          "${interviewDate!.year}-${interviewDate!.month.toString().padLeft(2, '0')}-${interviewDate!.day.toString().padLeft(2, '0')}";
      final timeStr =
          "${interviewTime!.hour.toString().padLeft(2, '0')}:${interviewTime!.minute.toString().padLeft(2, '0')}:00";

      await _recruiterService.scheduleInterview(widget.applicationId!, {
        'interview_date': dateStr,
        'interview_time': timeStr,
        'interview_platform': platform,
        if (meetingController.text.trim().isNotEmpty)
          'meeting_link_or_location': meetingController.text.trim(),
      });

      if (!mounted) return;
      setState(() => _isSubmitting = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Interview scheduled successfully!')),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))),
      );
    }
  }

  @override
  void dispose() {
    meetingController.dispose();
    super.dispose();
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

    final name = candidate?['full_name'] ?? 'Candidate Name';
    final initial = name.isNotEmpty ? name[0] : 'C';
    final role = candidate?['headline'] ?? job?['job_title'] ?? 'Applicant';
    final email = candidate?['email'] ?? 'Not provided';
    final phone = candidate?['phone'] ?? 'Not provided';

    return CandidateShell(
      title: TextPlaceholder.scheduleInterview,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: ColorsResource.primary.withOpacity(0.1),
                  child: Text(
                    initial,
                    style: const TextStyle(fontSize: 20, color: ColorsResource.primary, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      Text(role, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                      const SizedBox(height: 2),
                      Text("$email • $phone", style: TextStyle(fontSize: 11, color: Colors.grey[500])),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            if (educations.isNotEmpty) ...[
              CandidateSection(
                icon: Icons.school_outlined,
                title: TextPlaceholder.education,
                child: Text(
                  "${educations.first['degree_name'] ?? ''} in ${educations.first['field_of_study'] ?? ''}\n${educations.first['institution_name'] ?? ''}",
                ),
              ),
              const SizedBox(height: 12),
            ],

            if (experiences.isNotEmpty) ...[
              CandidateSection(
                icon: Icons.work_outline,
                title: TextPlaceholder.experience,
                child: Text(
                  "${experiences.first['job_title'] ?? ''} at ${experiences.first['company_name'] ?? ''}\n${experiences.first['start_date'] ?? ''} - ${experiences.first['currently_working'] == 1 ? 'Present' : experiences.first['end_date'] ?? ''}",
                ),
              ),
              const SizedBox(height: 12),
            ],

            if (skills.isNotEmpty) ...[
              CandidateSection(
                icon: Icons.psychology_outlined,
                title: TextPlaceholder.skills,
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: skills.map((s) {
                    final skillName = s is Map ? s['skill_name'] : s.toString();
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: ColorsResource.primaryLight.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(skillName, style: const TextStyle(fontSize: 11, color: ColorsResource.primary)),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
            ],

            if (resume != null) ...[
              const Text(
                TextPlaceholder.resume,
                style: TextStyle(fontWeight: FontWeight.w600),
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
                        resume['file_name'] ?? 'Resume.pdf',
                        style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            CandidateSection(
              icon: Icons.calendar_month_outlined,
              title: TextPlaceholder.interviewDetails,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  OutlinedButton.icon(
                    onPressed: chooseDate,
                    icon: const Icon(Icons.calendar_today_outlined),
                    label: Text(
                      interviewDate == null
                          ? 'Select Interview Date *'
                          : '${interviewDate!.day}/${interviewDate!.month}/${interviewDate!.year}',
                    ),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: chooseTime,
                    icon: const Icon(Icons.access_time),
                    label: Text(
                      interviewTime == null
                          ? 'Select Interview Time *'
                          : interviewTime!.format(context),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: platform,
                    decoration: const InputDecoration(
                      labelText: 'Interview Platform',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'online',
                        child: Text('Online (Google Meet / Zoom)'),
                      ),
                      DropdownMenuItem(
                        value: 'in_person',
                        child: Text('In-Person (Office)'),
                      ),
                      DropdownMenuItem(
                        value: 'phone',
                        child: Text('Phone Screening'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => platform = value);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: meetingController,
                    decoration: const InputDecoration(
                      labelText: 'Meeting Link or Location',
                      hintText: 'e.g. https://meet.google.com/abc-xyz or Office Address',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            Row(
              children: [
                Expanded(
                  child: CandidatePrimaryButton(
                    text: _isSubmitting ? 'Scheduling...' : 'Schedule Interview',
                    onPressed: () {
                      if (!_isSubmitting) _scheduleInterview();
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: CandidateOutlineButton(
                    text: 'Cancel',
                    onPressed: () => Navigator.maybePop(context),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
