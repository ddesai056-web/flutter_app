import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/onboarding_model.dart';
import '../data/onboarding_data.dart';

class OnboardingService {
  /// Change this to your API base. Leave empty to use local defaults only.
  static const String baseUrl = 'http://10.0.2.2:8000/api';

  Future<List<OnboardingModel>> fetchOnboarding() async {
    try {
      final res = await http
          .get(Uri.parse('$baseUrl/onboarding'))
          .timeout(const Duration(seconds: 5));

      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        final List data = decoded['data'] ?? [];
        if (data.isNotEmpty) {
          return data
              .map((e) => OnboardingModel.fromJson(e))
              .toList();
        }
      }
    } catch (_) {
      // silently fall back to defaults
    }
    return OnboardingData.defaults;
  }
}