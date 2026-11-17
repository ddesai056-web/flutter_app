import '../../core/api_client.dart';
import '../models/category_model.dart';
import '../models/job_model.dart';
import '../models/application_model.dart';

class JobService {
  final ApiClient _api = ApiClient.instance;

  /// Fetch job categories
  Future<List<CategoryModel>> fetchCategories() async {
    final response = await _api.get('/job-categories');
    final rawList = response['data'] as List? ?? [];
    return rawList.map((e) => CategoryModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Fetch jobs with search, category, location, and other filters
  Future<List<JobModel>> fetchJobs({
    String? search,
    int? categoryId,
    String? location,
    String? jobType,
    String? experienceRequired,
    num? salaryMin,
    num? salaryMax,
    bool? featured,
    String? sort,
    int page = 1,
    int perPage = 20,
  }) async {
    final response = await _api.get('/jobs', queryParameters: {
      if (search != null && search.isNotEmpty) 'search': search,
      if (categoryId != null && categoryId > 0) 'category_id': categoryId,
      if (location != null && location.isNotEmpty) 'location': location,
      if (jobType != null && jobType.isNotEmpty) 'job_type': jobType,
      if (experienceRequired != null) 'experience_required': experienceRequired,
      if (salaryMin != null) 'salary_min': salaryMin,
      if (salaryMax != null) 'salary_max': salaryMax,
      if (featured != null) 'featured': featured ? '1' : '0',
      if (sort != null) 'sort': sort,
      'page': page,
      'per_page': perPage,
    });

    final rawList = response['data'] as List? ?? [];
    return rawList.map((e) => JobModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Fetch featured jobs
  Future<List<JobModel>> fetchFeaturedJobs({int limit = 10}) async {
    final response = await _api.get('/jobs/featured', queryParameters: {'limit': limit});
    final rawList = response['data'] as List? ?? [];
    return rawList.map((e) => JobModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Fetch recent jobs
  Future<List<JobModel>> fetchRecentJobs({int limit = 10}) async {
    final response = await _api.get('/jobs/recent', queryParameters: {'limit': limit});
    final rawList = response['data'] as List? ?? [];
    return rawList.map((e) => JobModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Fetch single job details
  Future<JobModel> fetchJobDetails(int jobId) async {
    final response = await _api.get('/jobs/$jobId');
    final data = response['data'] as Map<String, dynamic>;
    return JobModel.fromJson(data);
  }

  /// Apply to a job with selected resume and optional cover letter
  Future<Map<String, dynamic>> applyToJob(
    int jobId, {
    int? resumeId,
    String? coverLetter,
  }) async {
    final response = await _api.post('/jobs/$jobId/apply', body: {
      if (resumeId != null && resumeId > 0) 'resume_id': resumeId,
      if (coverLetter != null && coverLetter.isNotEmpty) 'cover_letter': coverLetter,
    });

    return response['data'] as Map<String, dynamic>;
  }

  /// Fetch candidate's submitted applications
  Future<List<ApplicationModel>> fetchMyApplications({String? status, int page = 1}) async {
    final response = await _api.get('/my-applications', queryParameters: {
      if (status != null && status.isNotEmpty && status.toLowerCase() != 'all') 'status': status.toLowerCase(),
      'page': page,
      'per_page': 50,
    });

    final rawList = response['data'] as List? ?? [];
    return rawList.map((e) => ApplicationModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Fetch application details
  Future<Map<String, dynamic>> fetchMyApplicationDetails(int applicationId) async {
    final response = await _api.get('/my-applications/$applicationId');
    return response['data'] as Map<String, dynamic>;
  }

  /// Withdraw application
  Future<void> withdrawApplication(int applicationId, {String? reason}) async {
    await _api.post('/my-applications/$applicationId/withdraw', body: {
      if (reason != null && reason.isNotEmpty) 'reason': reason,
    });
  }

  /// Fetch seeker's interviews
  Future<List<Map<String, dynamic>>> fetchMyInterviews({bool upcoming = true}) async {
    final response = await _api.get('/my-interviews', queryParameters: {
      'upcoming': upcoming ? 'true' : 'false',
    });

    final rawList = response['data'] as List? ?? [];
    return rawList.map((e) => e as Map<String, dynamic>).toList();
  }
}
