import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

import '../../core/auth_manager.dart';
import '../models/user_model.dart';
import '../services/seeker_profile_service.dart';
import '../services/auth_service.dart';
import '../routes.dart';
import '../resource/colorsresource.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final Color primaryPurple = ColorsResource.primaryPurple;
  final Color bgColor = ColorsResource.backgroundLight;
  final SeekerProfileService _profileService = SeekerProfileService();
  final AuthService _authService = AuthService();

  UserModel? _user;
  Map<String, dynamic>? _profileDetails;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    setState(() => _isLoading = true);

    // 1. Initialise user from AuthManager memory or cached SharedPreferences
    if (AuthManager.instance.userModel != null) {
      _user = AuthManager.instance.userModel;
    } else {
      final prefs = await SharedPreferences.getInstance();
      final userStr = prefs.getString('auth_user') ?? prefs.getString('user');
      if (userStr != null) {
        try {
          _user = UserModel.fromJson(jsonDecode(userStr));
        } catch (_) {}
      }
    }

    // 2. Fetch live profile details from database via API
    try {
      final details = await _profileService.getProfile();
      if (mounted) {
        setState(() {
          _profileDetails = details;
          if (details['user'] != null && details['user'] is Map) {
            final userMap = Map<String, dynamic>.from(details['user'] as Map);
            if (details['seeker'] != null && details['seeker'] is Map) {
              userMap['profile'] = details['seeker'];
            }
            _user = UserModel.fromJson(userMap);
            AuthManager.instance.updateUser(userMap);
          }
          _isLoading = false;
        });
      }
    } catch (_) {
      // 3. Fallback to /api/v1/me if getProfile encountered any issue
      if (_user == null) {
        try {
          final me = await _authService.getMe();
          if (mounted) {
            setState(() {
              _user = me;
              _isLoading = false;
            });
          }
        } catch (_) {
          if (mounted) setState(() => _isLoading = false);
        }
      } else {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _confirmLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Logout"),
        content: const Text("Are you sure you want to logout from JobNest?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("Logout"),
          ),
        ],
      ),
    );

    if (shouldLogout == true && mounted) {
      await _authService.logout();
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (r) => false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: bgColor,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_user == null) {
      return Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: const Text(
            "Profile",
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
          ),
          centerTitle: true,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.person_off_outlined, size: 52, color: Colors.grey),
                const SizedBox(height: 14),
                const Text(
                  "Could not load profile details.",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
                ),
                const SizedBox(height: 8),
                Text(
                  "Please check your connection or login again.",
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: _loadProfileData,
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text("Retry"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryPurple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () async {
                    await _authService.logout();
                    if (context.mounted) {
                      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (r) => false);
                    }
                  },
                  child: const Text("Go to Login", style: TextStyle(color: Colors.red)),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final initial = _user!.fullName.isNotEmpty
        ? _user!.fullName[0].toUpperCase()
        : 'U';

    final seeker = _profileDetails?['seeker'] as Map<String, dynamic>?;
    final headline = seeker?['headline'] ?? _user!.headline ?? _user!.currentRole ?? '';
    final bio = seeker?['bio'] ?? _user!.aboutMe ?? '';
    final primaryResume = _profileDetails?['primary_resume'] as Map<String, dynamic>?;

    final rawSkills = _profileDetails?['skills'] as List? ?? [];
    final List<String> skillsList = rawSkills.map((s) {
      if (s is Map && s['skill_name'] != null) return s['skill_name'].toString();
      return s.toString();
    }).toList();

    final educations = _profileDetails?['educations'] as List? ?? [];
    final experiences = _profileDetails?['work_experiences'] as List? ?? [];

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          "Profile",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: _loadProfileData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- Profile Header ---
              _buildProfileHeader(initial, headline),
              const SizedBox(height: 24),

              // --- Resume ---
              GestureDetector(
                onTap: () => Navigator.pushNamed(context, AppRoutes.manageResumes).then((_) => _loadProfileData()),
                child: _buildSectionHeader(title: "Resume", icon: Icons.arrow_forward_ios),
              ),
              const SizedBox(height: 12),
              _buildResumeCard(primaryResume),
              const SizedBox(height: 24),

              // --- About Me / Current Role ---
              if (bio.isNotEmpty || headline.isNotEmpty) ...[
                _buildSectionHeader(title: "About Me"),
                const SizedBox(height: 8),
                Text(
                  bio.isNotEmpty ? bio : headline,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[700],
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // --- Skills ---
              _buildSectionHeader(title: "Skills"),
              const SizedBox(height: 12),
              skillsList.isEmpty
                  ? Text(
                      "No skills added yet.",
                      style: TextStyle(color: Colors.grey[600]),
                    )
                  : _buildSkillsList(skillsList),
              const SizedBox(height: 24),

              // --- Experience ---
              GestureDetector(
                onTap: () => Navigator.pushNamed(context, AppRoutes.workExperience).then((_) => _loadProfileData()),
                child: _buildSectionHeader(
                  title: "Experience (${experiences.length})",
                  icon: Icons.arrow_forward_ios,
                ),
              ),
              const SizedBox(height: 12),
              if (experiences.isEmpty)
                Text(
                  "No work experience added. Tap to add your experience.",
                  style: TextStyle(color: Colors.grey[600], fontSize: 13),
                )
              else
                ...experiences.take(2).map((exp) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: primaryPurple.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(Icons.work_outline, color: primaryPurple, size: 18),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                exp['job_title'] ?? '',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                              Text(
                                "${exp['company_name'] ?? ''} • ${exp['currently_working'] == true ? 'Present' : exp['end_date'] ?? ''}",
                                style: TextStyle(color: Colors.grey[600], fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              const SizedBox(height: 24),

              // --- Education ---
              _buildSectionHeader(title: "Education (${educations.length})"),
              const SizedBox(height: 16),
              if (educations.isEmpty)
                Text(
                  "No education records added yet.",
                  style: TextStyle(color: Colors.grey[600], fontSize: 13),
                )
              else
                ...educations.map((edu) => _buildEducationCard(edu)),
              const SizedBox(height: 24),

              // --- Projects & Certificates Buttons ---
              Row(
                children: [
                  Expanded(
                    child: _buildOutlineButton(
                      text: "Projects",
                      icon: Icons.folder_outlined,
                      onTap: () => Navigator.pushNamed(context, AppRoutes.projects).then((_) => _loadProfileData()),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildOutlineButton(
                      text: "Certificates",
                      icon: Icons.card_membership_outlined,
                      isOrange: true,
                      onTap: () => Navigator.pushNamed(context, AppRoutes.certificates).then((_) => _loadProfileData()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),

              // --- Account Settings (Change Password & Logout) ---
              _buildSectionHeader(title: "Account Settings"),
              const SizedBox(height: 12),

              // Change Password Card
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: primaryPurple.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.lock_outline, color: primaryPurple, size: 20),
                  ),
                  title: const Text(
                    "Change Password",
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  subtitle: Text(
                    "Update your account password",
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                  onTap: () => Navigator.pushNamed(context, AppRoutes.changePassword),
                ),
              ),
              const SizedBox(height: 12),

              // Logout Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: _confirmLogout,
                  icon: const Icon(Icons.logout, size: 18, color: Colors.red),
                  label: const Text(
                    "Logout",
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.red, width: 1.2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader(String initial, String headline) {
    return Column(
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: primaryPurple.withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(color: primaryPurple.withOpacity(0.3), width: 3),
          ),
          child: Center(
            child: Text(
              initial,
              style: TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: primaryPurple,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          _user!.fullName,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          headline.isNotEmpty ? headline : "Job Seeker",
          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
        ),
        const SizedBox(height: 4),
        Text(
          _user!.email,
          style: TextStyle(fontSize: 12, color: Colors.grey[500]),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: 140,
          height: 36,
          child: OutlinedButton.icon(
            onPressed: () async {
              final updated = await Navigator.pushNamed(context, AppRoutes.editProfile);
              if (updated == true) {
                _loadProfileData();
              }
            },
            icon: const Icon(Icons.edit_outlined, size: 16),
            label: const Text("Edit Profile", style: TextStyle(fontSize: 12)),
            style: OutlinedButton.styleFrom(
              foregroundColor: primaryPurple,
              side: BorderSide(color: primaryPurple),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader({required String title, IconData? icon}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        if (icon != null) Icon(icon, size: 16, color: Colors.grey[400]),
      ],
    );
  }

  Widget _buildResumeCard(Map<String, dynamic>? primaryResume) {
    final fileName = primaryResume?['file_name'];

    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, AppRoutes.manageResumes).then((_) => _loadProfileData()),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.picture_as_pdf,
                color: Colors.red,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fileName != null ? fileName.toString() : "No Primary Resume",
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    fileName != null ? "Active primary resume" : "Tap to upload or manage resumes",
                    style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: Colors.grey[400], size: 14),
          ],
        ),
      ),
    );
  }

  Widget _buildSkillsList(List<String> skills) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: skills.map((skill) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: Text(
            skill,
            style: TextStyle(fontSize: 12, color: Colors.grey[700]),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildEducationCard(Map<String, dynamic> edu) {
    final institution = edu['institution_name'] ?? 'University';
    final degree = edu['degree_name'] ?? edu['degree'] ?? 'Degree';
    final field = edu['field_of_study'];
    final year = edu['end_year'] ?? edu['start_year'] ?? '';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.amber.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Center(
              child: Text(
                "U",
                style: TextStyle(
                  color: Colors.amber,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  institution,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  field != null ? "$degree in $field" : degree,
                  style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                ),
                if (year.toString().isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    "Graduated: $year",
                    style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOutlineButton({
    required String text,
    required IconData icon,
    bool isOrange = false,
    required VoidCallback onTap,
  }) {
    Color color = isOrange ? Colors.orange : primaryPurple;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 45,
        decoration: BoxDecoration(
          color: color.withOpacity(0.05),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 8),
            Text(
              text,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
