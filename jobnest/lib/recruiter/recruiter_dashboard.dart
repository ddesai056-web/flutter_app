import 'package:flutter/material.dart';
import 'resources/textplaceholder.dart';
import 'recruiter_bottom_nav.dart';
import 'manage_jobs.dart';
import 'applications.dart';
import 'company_profile.dart';
import 'candidate_profile.dart';
import 'models/recruiter_models.dart';
import 'services/recruiter_service.dart';
import 'package:jobnest/recruiter/resources/colorsresource.dart';

class RecruiterDashboard extends StatefulWidget {
  const RecruiterDashboard({super.key});

  @override
  State<RecruiterDashboard> createState() => _RecruiterDashboardState();
}

class _RecruiterDashboardState extends State<RecruiterDashboard> {
  int currentIndex = 0;
  final RecruiterService _recruiterService = RecruiterService();

  RecruiterDashboardModel? _dashboard;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchDashboard();
  }

  Future<void> _fetchDashboard() async {
    try {
      final data = await _recruiterService.getDashboard();
      if (mounted) {
        setState(() {
          _dashboard = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void changePage(int index) {
    setState(() {
      currentIndex = index;
    });

    if (index == 1) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const ManageJobs()),
      );
    } else if (index == 2) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const Applications()),
      );
    } else if (index == 3) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const RecruiterProfile()),
      );
    }
  }

  Widget statBox(String number, String title) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(5),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: ColorsResource.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: ColorsResource.border,
          ),
        ),
        child: Column(
          children: [
            Text(
              number,
              style: const TextStyle(
                color: ColorsResource.primary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: ColorsResource.textGrey,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget candidate(RecruiterApplicationModel app) {
    final initial = app.candidateName.isNotEmpty ? app.candidateName[0] : 'C';

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 3),
      leading: CircleAvatar(
        backgroundColor: ColorsResource.primary.withOpacity(0.1),
        child: Text(
          initial,
          style: const TextStyle(color: ColorsResource.primary, fontWeight: FontWeight.bold),
        ),
      ),
      title: Text(
        app.candidateName,
        style: const TextStyle(fontWeight: FontWeight.w600, color: ColorsResource.textDark),
      ),
      subtitle: Text(
        '${app.jobTitle} • ${app.applicationStatus.toUpperCase()}',
        style: const TextStyle(color: ColorsResource.textGrey, fontSize: 12),
      ),
      trailing: OutlinedButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CandidateProfile(applicationId: app.applicationId),
            ),
          );
        },
        style: OutlinedButton.styleFrom(
          foregroundColor: ColorsResource.primary,
          side: const BorderSide(color: ColorsResource.primary),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: const Text(
          TextPlaceholder.view,
          style: TextStyle(color: ColorsResource.primary, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsResource.background,
      appBar: AppBar(
        backgroundColor: ColorsResource.white,
        elevation: 0,
        title: const Text(
          TextPlaceholder.dashboard,
          style: TextStyle(
            color: ColorsResource.textDark,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetchDashboard,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: ColorsResource.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hello, Recruiter 👋',
                            style: TextStyle(
                              color: ColorsResource.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            'Manage your hiring efficiently',
                            style: TextStyle(
                              color: ColorsResource.white,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 15),

                    Row(
                      children: [
                        statBox('${_dashboard?.totalJobs ?? 0}', TextPlaceholder.totalJobs),
                        statBox('${_dashboard?.activeJobs ?? 0}', TextPlaceholder.activeJobs),
                        statBox('${_dashboard?.closedJobs ?? 0}', TextPlaceholder.closedJobs),
                      ],
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'Recent Applications',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: ColorsResource.textDark,
                      ),
                    ),

                    const SizedBox(height: 8),

                    if (_dashboard == null || _dashboard!.recentApplications.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24.0),
                        child: Center(
                          child: Text(
                            'No recent applications found.',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      )
                    else
                      ..._dashboard!.recentApplications.map((app) => candidate(app)),
                  ],
                ),
              ),
            ),
      bottomNavigationBar: RecruiterBottomNav(
        currentIndex: currentIndex,
        onItemSelected: changePage,
      ),
    );
  }
}
