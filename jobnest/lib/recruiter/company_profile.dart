import 'package:flutter/material.dart';
import 'resources/textplaceholder.dart';
import 'resources/colorsresource.dart';
import 'resources/imagestrings.dart';
import 'recruiter_bottom_nav.dart';
import 'recruiter_dashboard.dart';
import 'manage_jobs.dart';
import 'applications.dart';
import 'edit_recruiter_profile.dart';
import 'change_password.dart';
import 'services/recruiter_service.dart';
import '../Jobseeker/services/auth_service.dart';
import '../Jobseeker/routes.dart';

class RecruiterProfile extends StatefulWidget {
  const RecruiterProfile({super.key});

  @override
  State<RecruiterProfile> createState() => _RecruiterProfileState();
}

class _RecruiterProfileState extends State<RecruiterProfile> {
  final RecruiterService _recruiterService = RecruiterService();
  Map<String, dynamic>? _profileData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() => _isLoading = true);
    try {
      final data = await _recruiterService.getProfile();
      if (mounted) {
        setState(() {
          _profileData = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to log out of your recruiter account?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await AuthService().logout();
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (route) => false);
    }
  }

  Widget detail(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              color: ColorsResource.textGrey,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value.isEmpty ? 'Not provided' : value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: ColorsResource.textDark,
            ),
          ),
          const SizedBox(height: 8),
          const Divider(color: ColorsResource.border),
        ],
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: ColorsResource.textDark,
        ),
      ),
    );
  }

  void changePage(BuildContext context, int index) {
    if (index == 0) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const RecruiterDashboard(),
        ),
      );
    } else if (index == 1) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const ManageJobs(),
        ),
      );
    } else if (index == 2) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const Applications(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final recruiter = _profileData?['recruiter'] as Map<String, dynamic>?;
    final company = _profileData?['company'] as Map<String, dynamic>?;

    final name = recruiter?['full_name'] ?? 'Recruiter Name';
    final email = recruiter?['email'] ?? '';
    final phone = recruiter?['phone'] ?? '';
    final designation = recruiter?['designation'] ?? '';
    final department = recruiter?['department'] ?? '';
    final gender = recruiter?['gender'] ?? '';

    final companyName = company?['company_name'] ?? 'Company Name';
    final industry = company?['industry'] ?? '';
    final website = company?['website'] ?? '';
    final companyEmail = company?['company_email'] ?? '';
    final companyPhone = company?['company_phone'] ?? '';
    final city = company?['city'] ?? '';
    final address = company?['full_address'] ?? '';
    final description = company?['description'] ?? '';

    final initial = name.isNotEmpty ? name[0] : 'R';

    return Scaffold(
      backgroundColor: ColorsResource.background,
      appBar: AppBar(
        title: const Text('Recruiter Profile'),
        backgroundColor: ColorsResource.background,
        foregroundColor: ColorsResource.textDark,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: _loadProfile,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: ColorsResource.primaryLight,
                      child: Text(
                        initial,
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: ColorsResource.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: ColorsResource.textDark,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      email,
                      style: const TextStyle(
                        fontSize: 14,
                        color: ColorsResource.textGrey,
                      ),
                    ),
                    if (designation.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        "$designation • $companyName",
                        style: const TextStyle(
                          fontSize: 13,
                          color: ColorsResource.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Recruiter Information
              sectionTitle('Recruiter Information'),
              detail('Full Name', name),
              detail('Email', email),
              detail('Phone', phone),
              detail('Designation', designation),
              detail('Department', department),
              detail('Gender', gender),

              const SizedBox(height: 20),

              // Company Information
              sectionTitle('Company Information'),
              detail(TextPlaceholder.companyName, companyName),
              detail(TextPlaceholder.industry, industry),
              detail(TextPlaceholder.website, website),
              detail(TextPlaceholder.companyDescription, description),
              detail('Company Email', companyEmail),
              detail('Company Phone', companyPhone),
              detail(TextPlaceholder.city, city),
              detail('Full Address', address),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    final updated = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EditRecruiterProfile(
                          recruiterData: recruiter,
                          companyData: company,
                        ),
                      ),
                    );
                    if (updated == true) {
                      _loadProfile();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorsResource.primary,
                    foregroundColor: ColorsResource.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Edit Profile'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ChangePassword(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.lock_outline, size: 18),
                  label: const Text('Change Password'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: ColorsResource.primary,
                    side: const BorderSide(color: ColorsResource.primary),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _confirmLogout,
                  icon: const Icon(Icons.logout, size: 18, color: Colors.red),
                  label: const Text('Logout', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
      bottomNavigationBar: RecruiterBottomNav(
        currentIndex: 3,
        onItemSelected: (index) => changePage(context, index),
      ),
    );
  }
}
