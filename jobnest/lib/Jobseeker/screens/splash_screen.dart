import 'package:flutter/material.dart';
import 'dart:async';
import '../../core/auth_manager.dart';
import '../data/onboarding_data.dart';
import '../models/onboarding_model.dart';
import '../services/auth_service.dart';
import '../services/onboarding_service.dart';
import 'home_screen.dart';
import 'onboarding_screen.dart';
import '../../recruiter/recruiter_dashboard.dart';

class JobSeekerSplashScreen extends StatefulWidget {
  const JobSeekerSplashScreen({super.key});

  @override
  State<JobSeekerSplashScreen> createState() => _JobSeekerSplashScreenState();
}

class _JobSeekerSplashScreenState extends State<JobSeekerSplashScreen> {
  final Color primaryPurple = OnboardingData.primaryPurple;
  final OnboardingService _service = OnboardingService();

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final results = await Future.wait([
      _service.fetchOnboarding(),
      Future.delayed(const Duration(seconds: OnboardingData.splashDelaySeconds)),
    ]);
    final pages = results[0] as List<OnboardingModel>;

    if (!mounted) return;

    if (AuthManager.instance.isLoggedIn) {
      try {
        final user = await AuthService().getMe();
        if (!mounted) return;
        if (user.role == 'recruiter') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const RecruiterDashboard()),
          );
          return;
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const HomeScreen()),
          );
          return;
        }
      } catch (_) {
        await AuthManager.instance.clearSession();
      }
    }

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => OnboardingScreen(pages: pages)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primaryPurple,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Spacer(flex: 3),
            Center(
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Center(
                  child: Icon(
                    OnboardingData.splashIcon,
                    size: 50,
                    color: primaryPurple,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              OnboardingData.splashTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              OnboardingData.splashTagline,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 16,
                fontWeight: FontWeight.w400,
              ),
            ),
            const Spacer(flex: 2),
            const Center(
              child: CircularProgressIndicator(
                color: Colors.white,
                backgroundColor: Colors.white24,
                strokeWidth: 3,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              OnboardingData.splashVersion,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
            const Spacer(flex: 1),
          ],
        ),
      ),
    );
  }
}
