import 'package:flutter/material.dart';

// ✅ Import from your screens folder
import 'screens/splash_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/login_screen.dart';
import 'screens/role_selection_screen.dart';
import 'screens/registration_screen.dart';
import 'screens/home_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/edit_profile_screen.dart';
import 'screens/saved_screen.dart';
import 'screens/certificates_screen.dart';
import 'screens/projects_screen.dart';
import 'screens/forgot_password_screen.dart'; // Added import
import 'screens/change_password_screen.dart'; // Added import

class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String forgotPassword = '/forgot_password';
  static const String changePassword = '/change_password';
  static const String roleSelection = '/role_selection';
  static const String registration = '/registration';
  static const String home = '/home';
  static const String profile = '/profile';
  static const String editProfile = '/edit_profile';
  static const String manageResumes = '/manage_resumes';
  static const String workExperience = '/work_experience';
  static const String certificates = '/certificates';
  static const String projects = '/projects';
  static const String saved = '/saved';

  // Note: jobDetails and applicationForm are removed from here
  // because they require a dynamic `jobId` to be passed.
  // You must use Navigator.push(MaterialPageRoute(...)) for them.

  static Map<String, WidgetBuilder> routes = {
    splash: (_) => const JobSeekerSplashScreen(),
    onboarding: (_) => const OnboardingScreen(),
    login: (_) => const LoginScreen(),
    forgotPassword: (_) => const ForgotPasswordScreen(),
    changePassword: (_) => const ChangePasswordScreen(),
    roleSelection: (_) => const RoleSelectionScreen(),
    registration: (_) => const RegistrationScreen(),
    home: (_) => const HomeScreen(),
    profile: (_) => const ProfileScreen(),
    editProfile: (_) => const EditProfileScreen(),
    saved: (_) => const SavedScreen(),
    certificates: (_) => const CertificatesScreen(),
    projects: (_) => const ProjectsScreen(),

    // ❌ DO NOT ADD THESE HERE:
    // jobDetails: (_) => const JobDetailsScreen(),
    // applicationForm: (_) => const ApplicationFormScreen(),
  };
}
