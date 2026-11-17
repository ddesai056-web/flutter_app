import '../../core/api_client.dart';
import '../models/job_model.dart';

class SavedService {
  final ApiClient _api = ApiClient.instance;

  /// Fetch saved jobs
  Future<List<JobModel>> fetchSavedJobs({int page = 1}) async {
    final response = await _api.get('/saved-jobs', queryParameters: {
      'page': page,
      'per_page': 50,
    });

    final rawList = response['data'] as List? ?? [];
    return rawList.map((e) => JobModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Save / Bookmark a job
  Future<bool> saveJob(int jobId) async {
    final response = await _api.post('/jobs/$jobId/save');
    return response['success'] == true;
  }

  /// Remove a saved job (Unbookmark)
  Future<bool> removeSavedJob(int jobId) async {
    final response = await _api.delete('/jobs/$jobId/save');
    return response['success'] == true;
  }
}
