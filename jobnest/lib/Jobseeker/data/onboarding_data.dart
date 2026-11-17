import 'package:flutter/material.dart';
import '../models/onboarding_model.dart';

class OnboardingData {
  static const Color primaryPurple = Color(0xFF674AEF);

  /// Default onboarding pages (used offline or before API loads)
  static List<OnboardingModel> get defaults => const [
        OnboardingModel(
          title: 'Find Your Dream Job',
          description:
              'Browse thousands of job listings from top companies and find the perfect role that matches your skills.',
          icon: Icons.search,
        ),
        OnboardingModel(
          title: 'Build Your Profile',
          description:
              'Create a professional profile, upload your resume, and let recruiters find you easily.',
          icon: Icons.person,
        ),
        OnboardingModel(
          title: 'Get Hired Faster',
          description:
              'Apply to jobs with one click and track all your applications in one place.',
          icon: Icons.rocket_launch,
        ),
      ];

  /// Splash config (dynamic)
  static const String splashTitle = 'JobNest';
  static const String splashTagline = 'Find Your Dream Job';
  static const String splashVersion = 'Version 1.0.0';
  static const IconData splashIcon = Icons.work_outline_rounded;
  static const int splashDelaySeconds = 3;
}