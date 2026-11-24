import 'dart:io';
import '../../core/api_client.dart';
import '../models/recruiter_models.dart';

class RecruiterService {
  final ApiClient _api = ApiClient.instance;

  /// Recruiter dashboard
  Future<RecruiterDashboardModel> getDashboard() async {
    final response = await _api.get('/recruiter/dashboard');
    final data = response['data'] as Map<String, dynamic>;
    return RecruiterDashboardModel.fromJson(data);
  }

  /// Recruiter profile & company
  Future<Map<String, dynamic>> getProfile() async {
    final response = await _api.get('/recruiter/profile');
    return response['data'] as Map<String, dynamic>;
  }

  /// Update recruiter personal profile
  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    final response = await _api.put('/recruiter/profile', body: data);
    return response['data'] as Map<String, dynamic>;
  }

  /// Update company profile
  Future<CompanyModel> updateCompany(Map<String, dynamic> data) async {
    final response = await _api.put('/recruiter/company', body: data);
    return CompanyModel.fromJson(response['data'] as Map<String, dynamic>);
  }

  /// Upload company logo
  Future<String> uploadCompanyLogo(File file) async {
    final response = await _api.multipart('/recruiter/company/logo', files: {
      'company_logo': file,
    });
    final data = response['data'] as Map<String, dynamic>;
    return data['logo_url'] ?? '';
  }

  /// Delete company logo
  Future<void> deleteCompanyLogo() async {
    await _api.delete('/recruiter/company/logo');
  }

  /// List own posted jobs
  Future<List<RecruiterJobModel>> getJobs({String? status, String? search, int page = 1}) async {
    final response = await _api.get('/recruiter/jobs', queryParameters: {
      if (status != null && status.isNotEmpty && status.toLowerCase() != 'all') 'status': status.toLowerCase(),
      if (search != null && search.isNotEmpty) 'search': search,
      'page': page,
      'per_page': 50,
    });

    final rawList = response['data'] as List? ?? [];
    return rawList.map((e) => RecruiterJobModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Get single job details
  Future<RecruiterJobModel> getJobDetails(int jobId) async {
    final response = await _api.get('/recruiter/jobs/$jobId');
    return RecruiterJobModel.fromJson(response['data'] as Map<String, dynamic>);
  }

  /// Create new job
  Future<RecruiterJobModel> createJob(Map<String, dynamic> data) async {
    final response = await _api.post('/recruiter/jobs', body: data);
    return RecruiterJobModel.fromJson(response['data'] as Map<String, dynamic>);
  }

  /// Update job
  Future<RecruiterJobModel> updateJob(int jobId, Map<String, dynamic> data) async {
    final response = await _api.put('/recruiter/jobs/$jobId', body: data);
    return RecruiterJobModel.fromJson(response['data'] as Map<String, dynamic>);
  }

  /// Update job status (active, closed, paused, draft)
  Future<void> updateJobStatus(int jobId, String status) async {
    await _api.patch('/recruiter/jobs/$jobId/status', body: {
      'job_status': status.toLowerCase(),
    });
  }

  /// Delete job
  Future<void> deleteJob(int jobId) async {
    await _api.delete('/recruiter/jobs/$jobId');
  }

  /// List applications for recruiter's jobs
  Future<List<RecruiterApplicationModel>> getApplications({
    String? status,
    int? jobId,
    String? search,
    int page = 1,
  }) async {
    final response = await _api.get('/recruiter/applications', queryParameters: {
      if (status != null && status.isNotEmpty && status.toLowerCase() != 'all') 'status': status.toLowerCase(),
      if (jobId != null && jobId > 0) 'job_id': jobId,
      if (search != null && search.isNotEmpty) 'search': search,
      'page': page,
      'per_page': 50,
    });

    final rawList = response['data'] as List? ?? [];
    return rawList.map((e) => RecruiterApplicationModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// View detailed candidate application
  Future<Map<String, dynamic>> getApplicationDetails(int applicationId) async {
    final response = await _api.get('/recruiter/applications/$applicationId');
    return response['data'] as Map<String, dynamic>;
  }

  /// Shortlist applicant
  Future<void> shortlistApplicant(int applicationId, {String? remarks}) async {
    await _api.post('/recruiter/applications/$applicationId/shortlist', body: {
      if (remarks != null && remarks.isNotEmpty) 'remarks': remarks,
    });
  }

  /// Select applicant
  Future<void> selectApplicant(int applicationId, {String? remarks}) async {
    await _api.post('/recruiter/applications/$applicationId/select', body: {
      if (remarks != null && remarks.isNotEmpty) 'remarks': remarks,
    });
  }

  /// Reject applicant
  Future<void> rejectApplicant(int applicationId, {String? remarks}) async {
    await _api.post('/recruiter/applications/$applicationId/reject', body: {
      if (remarks != null && remarks.isNotEmpty) 'remarks': remarks,
    });
  }

  /// Update applicant status
  Future<void> updateApplicationStatus(int applicationId, String status, {String? remarks}) async {
    await _api.patch('/recruiter/applications/$applicationId/status', body: {
      'application_status': status.toLowerCase(),
      if (remarks != null && remarks.isNotEmpty) 'remarks': remarks,
    });
  }

  /// List scheduled interviews
  Future<List<InterviewModel>> getInterviews({String? status, String? fromDate, String? toDate}) async {
    final response = await _api.get('/recruiter/interviews', queryParameters: {
      if (status != null && status.isNotEmpty) 'status': status,
      if (fromDate != null) 'from_date': fromDate,
      if (toDate != null) 'to_date': toDate,
      'per_page': 50,
    });

    final rawList = response['data'] as List? ?? [];
    return rawList.map((e) => InterviewModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Schedule interview
  Future<InterviewModel> scheduleInterview(int applicationId, Map<String, dynamic> data) async {
    final response = await _api.post('/recruiter/applications/$applicationId/interviews', body: data);
    return InterviewModel.fromJson(response['data'] as Map<String, dynamic>);
  }

  /// Get interview details
  Future<Map<String, dynamic>> getInterviewDetails(int interviewId) async {
    final response = await _api.get('/recruiter/interviews/$interviewId');
    return response['data'] as Map<String, dynamic>;
  }

  /// Update interview
  Future<void> updateInterview(int interviewId, Map<String, dynamic> data) async {
    await _api.put('/recruiter/interviews/$interviewId', body: data);
  }

  /// Mark interview completed
  Future<void> completeInterview(int interviewId, {String? notes}) async {
    await _api.patch('/recruiter/interviews/$interviewId/complete', body: {
      if (notes != null && notes.isNotEmpty) 'interviewer_notes': notes,
    });
  }

  /// Cancel interview
  Future<void> cancelInterview(int interviewId, {String? reason}) async {
    await _api.patch('/recruiter/interviews/$interviewId/cancel', body: {
      if (reason != null && reason.isNotEmpty) 'reason': reason,
    });
  }
}
