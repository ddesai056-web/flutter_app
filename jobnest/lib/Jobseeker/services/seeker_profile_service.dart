import 'dart:io';
import '../../core/api_client.dart';
import '../models/job_model.dart';
import '../models/category_model.dart';
import '../models/resume_model.dart';

class SeekerDashboardData {
  final int applicationCount;
  final int upcomingInterviewCount;
  final int savedJobCount;
  final List<CategoryModel> categories;
  final List<JobModel> featuredJobs;
  final List<JobModel> recentJobs;

  SeekerDashboardData({
    required this.applicationCount,
    required this.upcomingInterviewCount,
    required this.savedJobCount,
    required this.categories,
    required this.featuredJobs,
    required this.recentJobs,
  });

  factory SeekerDashboardData.fromJson(Map<String, dynamic> json) {
    final rawCats = json['categories'] as List? ?? [];
    final rawFeatured = json['featured_jobs'] as List? ?? [];
    final rawRecent = json['recent_jobs'] as List? ?? [];

    return SeekerDashboardData(
      applicationCount: json['application_count'] ?? 0,
      upcomingInterviewCount: json['upcoming_interview_count'] ?? 0,
      savedJobCount: json['saved_job_count'] ?? 0,
      categories: rawCats.map((e) => CategoryModel.fromJson(e as Map<String, dynamic>)).toList(),
      featuredJobs: rawFeatured.map((e) => JobModel.fromJson(e as Map<String, dynamic>)).toList(),
      recentJobs: rawRecent.map((e) => JobModel.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }
}

class SeekerProfileService {
  final ApiClient _api = ApiClient.instance;

  /// Get seeker home dashboard data
  Future<SeekerDashboardData> getSeekerDashboard() async {
    final response = await _api.get('/seeker/dashboard');
    final data = response['data'] as Map<String, dynamic>;
    return SeekerDashboardData.fromJson(data);
  }

  /// Get complete seeker profile
  Future<Map<String, dynamic>> getProfile() async {
    final response = await _api.get('/seeker/profile');
    return response['data'] as Map<String, dynamic>;
  }

  /// Update professional profile (headline, bio, etc.)
  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    final response = await _api.put('/seeker/profile', body: data);
    return response['data'] as Map<String, dynamic>;
  }

  /// Update employment preferences
  Future<void> updatePreferences(List<String> types) async {
    await _api.put('/seeker/employment-preferences', body: {
      'employment_types': types,
    });
  }

  /// Update seeker skills
  Future<void> updateSkills(List<Map<String, dynamic>> skills) async {
    await _api.put('/seeker/skills', body: {
      'skills': skills,
    });
  }

  /// Get shared skill catalogue
  Future<List<Map<String, dynamic>>> getSkillsCatalogue({String? search}) async {
    final response = await _api.get('/skills', queryParameters: {
      if (search != null && search.isNotEmpty) 'search': search,
    });
    final rawList = response['data'] as List? ?? [];
    return rawList.map((e) => e as Map<String, dynamic>).toList();
  }

  // --- Education CRUD ---
  Future<List<Map<String, dynamic>>> getEducations() async {
    final response = await _api.get('/seeker/educations');
    final rawList = response['data'] as List? ?? [];
    return rawList.map((e) => e as Map<String, dynamic>).toList();
  }

  Future<Map<String, dynamic>> addEducation(Map<String, dynamic> data) async {
    final response = await _api.post('/seeker/educations', body: data);
    return response['data'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> updateEducation(int id, Map<String, dynamic> data) async {
    final response = await _api.put('/seeker/educations/$id', body: data);
    return response['data'] as Map<String, dynamic>;
  }

  Future<void> deleteEducation(int id) async {
    await _api.delete('/seeker/educations/$id');
  }

  // --- Work Experience CRUD ---
  Future<List<Map<String, dynamic>>> getExperiences() async {
    final response = await _api.get('/seeker/experiences');
    final rawList = response['data'] as List? ?? [];
    return rawList.map((e) => e as Map<String, dynamic>).toList();
  }

  Future<Map<String, dynamic>> addExperience(Map<String, dynamic> data) async {
    final response = await _api.post('/seeker/experiences', body: data);
    return response['data'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> updateExperience(int id, Map<String, dynamic> data) async {
    final response = await _api.put('/seeker/experiences/$id', body: data);
    return response['data'] as Map<String, dynamic>;
  }

  Future<void> deleteExperience(int id) async {
    await _api.delete('/seeker/experiences/$id');
  }

  // --- Projects CRUD ---
  Future<List<Map<String, dynamic>>> getProjects() async {
    final response = await _api.get('/seeker/projects');
    final rawList = response['data'] as List? ?? [];
    return rawList.map((e) => e as Map<String, dynamic>).toList();
  }

  Future<Map<String, dynamic>> addProject(Map<String, dynamic> data) async {
    final response = await _api.post('/seeker/projects', body: data);
    return response['data'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> updateProject(int id, Map<String, dynamic> data) async {
    final response = await _api.put('/seeker/projects/$id', body: data);
    return response['data'] as Map<String, dynamic>;
  }

  Future<void> deleteProject(int id) async {
    await _api.delete('/seeker/projects/$id');
  }

  // --- Certifications CRUD ---
  Future<List<Map<String, dynamic>>> getCertifications() async {
    final response = await _api.get('/seeker/certifications');
    final rawList = response['data'] as List? ?? [];
    return rawList.map((e) => e as Map<String, dynamic>).toList();
  }

  Future<Map<String, dynamic>> addCertification(Map<String, dynamic> data) async {
    final response = await _api.post('/seeker/certifications', body: data);
    return response['data'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> updateCertification(int id, Map<String, dynamic> data) async {
    final response = await _api.put('/seeker/certifications/$id', body: data);
    return response['data'] as Map<String, dynamic>;
  }

  Future<void> deleteCertification(int id) async {
    await _api.delete('/seeker/certifications/$id');
  }

  // --- Resumes Management ---
  Future<List<ResumeModel>> getResumes() async {
    final response = await _api.get('/seeker/resumes');
    final rawList = response['data'] as List? ?? [];
    return rawList.map((e) => ResumeModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<ResumeModel> uploadResume(File file, {bool isPrimary = false}) async {
    final response = await _api.multipart(
      '/seeker/resumes',
      fields: {'is_primary': isPrimary ? '1' : '0'},
      files: {'resume': file},
    );
    final data = response['data'] as Map<String, dynamic>;
    return ResumeModel.fromJson(data);
  }

  Future<ResumeModel> uploadResumeBytes(List<int> bytes, String filename, {bool isPrimary = false}) async {
    final response = await _api.multipartBytes(
      '/seeker/resumes',
      fields: {'is_primary': isPrimary ? '1' : '0'},
      fileField: 'resume',
      bytes: bytes,
      filename: filename,
    );
    final data = response['data'] as Map<String, dynamic>;
    return ResumeModel.fromJson(data);
  }

  Future<void> setPrimaryResume(int resumeId) async {
    await _api.patch('/seeker/resumes/$resumeId/primary');
  }

  Future<void> deleteResume(int resumeId) async {
    await _api.delete('/seeker/resumes/$resumeId');
  }
}
