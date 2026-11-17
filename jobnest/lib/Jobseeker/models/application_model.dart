import 'job_model.dart';

class ApplicationModel {
  final int applicationId;
  final String applicationStatus;
  final String appliedAt;
  final JobModel? job;
  final String? coverLetter;
  final String? recruiterNotes;
  final Map<String, dynamic>? resume;
  final Map<String, dynamic>? latestInterview;

  ApplicationModel({
    required this.applicationId,
    required this.applicationStatus,
    required this.appliedAt,
    this.job,
    this.coverLetter,
    this.recruiterNotes,
    this.resume,
    this.latestInterview,
  });

  factory ApplicationModel.fromJson(Map<String, dynamic> json) {
    JobModel? parsedJob;
    if (json['job'] is Map<String, dynamic>) {
      parsedJob = JobModel.fromJson(json['job']);
    }

    return ApplicationModel(
      applicationId: json['application_id'] ?? 0,
      applicationStatus: json['application_status'] ?? 'new',
      appliedAt: json['applied_at'] ?? '',
      job: parsedJob,
      coverLetter: json['cover_letter'],
      recruiterNotes: json['recruiter_notes'],
      resume: json['resume'] is Map<String, dynamic> ? json['resume'] : null,
      latestInterview: json['latest_interview'] is Map<String, dynamic> ? json['latest_interview'] : null,
    );
  }
}
