
import 'package:flutter/material.dart';

import 'resources/textplaceholder.dart';
import 'resources/colorsresource.dart';

import 'candidate_profile.dart';
import 'recruiter_bottom_nav.dart';
import 'manage_jobs.dart';
import 'company_profile.dart';
import 'recruiter_dashboard.dart';

import 'models/recruiter_models.dart';
import 'services/recruiter_service.dart';

class Applications extends StatefulWidget {
  const Applications({super.key});

  @override
  State<Applications> createState() => _ApplicationsState();
}

class _ApplicationsState extends State<Applications>
    with SingleTickerProviderStateMixin {

  late TabController tabController;

  final RecruiterService _recruiterService = RecruiterService();

  final List<String> tabNames = [
    'All',
    'New',
    'Shortlisted',
    'Interview',
    'Selected',
    'Rejected',
  ];

  List<RecruiterApplicationModel> _allApplications = [];

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();

    tabController = TabController(
      length: tabNames.length,
      vsync: this,
    );

    _fetchApplications();
  }

  // Fetch Applications
  Future<void> _fetchApplications() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final list = await _recruiterService.getApplications();

      if (!mounted) return;

      setState(() {
        _allApplications = list;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      debugPrint('Applications Error: $e');
    }
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  // Get Candidates According To Tab
  List<RecruiterApplicationModel> getCandidates(String tab) {
    if (tab == 'All') {
      return _allApplications;
    }

    return _allApplications.where((a) {
      return a.applicationStatus.toLowerCase() ==
          tab.toLowerCase();
    }).toList();
  }

  // Get Tab Count
  int getCount(String tab) {
    if (tab == 'All') {
      return _allApplications.length;
    }

    return _allApplications.where((a) {
      return a.applicationStatus.toLowerCase() ==
          tab.toLowerCase();
    }).length;
  }

  // Status Colors
  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'new':
        return const Color(0xFF2563EB);

      case 'shortlisted':
        return const Color(0xFFF59E0B);

      case 'interview':
        return const Color(0xFF7C3AED);

      case 'selected':
      case 'hired':
        return const Color(0xFF10B981);

      case 'rejected':
        return const Color(0xFFEF4444);

      default:
        return ColorsResource.primary;
    }
  }

  // Candidate Card
  Widget candidateCard(RecruiterApplicationModel app) {
    final initial = app.candidateName.isNotEmpty
        ? app.candidateName[0].toUpperCase()
        : 'C';

    final statusColor = _getStatusColor(
      app.applicationStatus,
    );

    final interview = app.latestInterview;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: ColorsResource.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE5E7EB),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // Header Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              CircleAvatar(
                radius: 22,
                backgroundColor:
                    ColorsResource.primaryLight.withOpacity(0.7),

                backgroundImage:
                    (app.candidatePhotoUrl != null &&
                            app.candidatePhotoUrl!.isNotEmpty)
                        ? NetworkImage(app.candidatePhotoUrl!)
                        : null,

                child:
                    (app.candidatePhotoUrl == null ||
                            app.candidatePhotoUrl!.isEmpty)
                        ? Text(
                            initial,
                            style: const TextStyle(
                              color: ColorsResource.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          )
                        : null,
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Text(
                      app.candidateName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: ColorsResource.textDark,
                      ),
                    ),

                    const SizedBox(height: 2),

                    Row(
                      children: [

                        Flexible(
                          child: Text(
                            app.jobTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF4B5563),
                            ),
                          ),
                        ),

                        if (app.jobType != null &&
                            app.jobType!.isNotEmpty) ...[

                          const SizedBox(width: 6),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              app.jobType!,
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // Status Badge
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    app.applicationStatus.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          const Divider(
            height: 1,
            color: Color(0xFFF3F4F6),
          ),

          const SizedBox(height: 10),

          // Contact Details
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [

              if (app.candidateEmail != null &&
                  app.candidateEmail!.isNotEmpty)

                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.email_outlined,
                      size: 13,
                      color: Color(0xFF6B7280),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      app.candidateEmail!,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF4B5563),
                      ),
                    ),
                  ],
                ),

              if (app.candidatePhone != null &&
                  app.candidatePhone!.isNotEmpty)

                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.phone_outlined,
                      size: 13,
                      color: Color(0xFF6B7280),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      app.candidatePhone!,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF4B5563),
                      ),
                    ),
                  ],
                ),

              if (app.candidateLocation != null &&
                  app.candidateLocation!.isNotEmpty)

                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 13,
                      color: Color(0xFF6B7280),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      app.candidateLocation!,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF4B5563),
                      ),
                    ),
                  ],
                ),
            ],
          ),

          const SizedBox(height: 8),

          // Education & Experience
          Row(
            children: [

              const Icon(
                Icons.school_outlined,
                size: 13,
                color: Color(0xFF6B7280),
              ),

              const SizedBox(width: 5),

              Expanded(
                child: Text(
                  app.highestEducation ??
                      'Education not specified',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF4B5563),
                  ),
                ),
              ),

              const SizedBox(width: 10),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 7,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    const Icon(
                      Icons.work_history_outlined,
                      size: 11,
                      color: Color(0xFF2563EB),
                    ),

                    const SizedBox(width: 4),

                    Text(
                      app.experienceSummary ?? 'Fresher',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2563EB),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Skills Chips
          if (app.skills.isNotEmpty) ...[

            const SizedBox(height: 10),

            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: app.skills.map((skill) {

                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: ColorsResource.primaryLight
                        .withOpacity(0.4),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    skill,
                    style: const TextStyle(
                      fontSize: 10,
                      color: ColorsResource.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );

              }).toList(),
            ),
          ],

          // Interview Banner
          if (interview != null) ...[

            const SizedBox(height: 10),

            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF7C3AED)
                    .withOpacity(0.08),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: const Color(0xFF7C3AED)
                      .withOpacity(0.2),
                ),
              ),
              child: Row(
                children: [

                  const Icon(
                    Icons.videocam_outlined,
                    size: 14,
                    color: Color(0xFF7C3AED),
                  ),

                  const SizedBox(width: 6),

                  Expanded(
                    child: Text(
                      'Interview: ${interview['interview_date'] ?? ''} at ${interview['interview_time'] ?? ''} (${interview['interview_platform'] ?? 'Video'})',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF7C3AED),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 12),

          const Divider(
            height: 1,
            color: Color(0xFFF3F4F6),
          ),

          const SizedBox(height: 10),

          // Footer Row - Responsive (Overflow Fixed)
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 10,
            children: [

              // Applied Date
              Text(
                'Applied: ${app.appliedAt.isNotEmpty ? app.appliedAt.split('T')[0] : 'Recently'}',
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF9CA3AF),
                ),
              ),

              // Resume File Name
              if (app.resumeFileName != null &&
                  app.resumeFileName!.isNotEmpty)

                SizedBox(
                  width: 170,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [

                      const Icon(
                        Icons.picture_as_pdf,
                        size: 13,
                        color: Colors.red,
                      ),

                      const SizedBox(width: 4),

                      Expanded(
                        child: Text(
                          app.resumeFileName!,
                          style: const TextStyle(
                            fontSize: 10,
                            color: Color(0xFF6B7280),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),

              // View Profile Button
              ElevatedButton.icon(
                onPressed: () {

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CandidateProfile(
                        applicationId: app.applicationId,
                      ),
                    ),
                  ).then((_) => _fetchApplications());

                },

                icon: const Icon(
                  Icons.visibility_outlined,
                  size: 13,
                ),

                label: const Text(
                  'View Profile',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorsResource.primary,
                  foregroundColor: ColorsResource.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  minimumSize: const Size(80, 30),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Bottom Navigation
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

    } else if (index == 3) {

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const RecruiterProfile(),
        ),
      );
    }
  }

  // Main Build
  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: ColorsResource.white,

      // App Bar
      appBar: AppBar(
        backgroundColor: ColorsResource.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,

        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            size: 21,
            color: ColorsResource.textDark,
          ),
          onPressed: () => Navigator.pop(context),
        ),

        title: const Text(
          TextPlaceholder.applications,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: ColorsResource.textDark,
          ),
        ),
      ),

      // Body
      body: _isLoading

          ? const Center(
              child: CircularProgressIndicator(),
            )

          : Column(
              children: [

                // Application Tabs
                Padding(
                  padding: const EdgeInsets.only(
                    top: 13,
                    bottom: 5,
                  ),
                  child: TabBar(
                    controller: tabController,
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,

                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                    ),

                    indicator: BoxDecoration(
                      color: ColorsResource.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),

                    indicatorSize: TabBarIndicatorSize.tab,
                    dividerColor: Colors.transparent,

                    labelColor: ColorsResource.white,
                    unselectedLabelColor:
                        const Color(0xFF737C90),

                    labelStyle: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),

                    unselectedLabelStyle: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w400,
                    ),

                    tabs: List.generate(
                      tabNames.length,
                      (index) {

                        return Tab(
                          height: 32,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                            ),
                            child: Text(
                              '${tabNames[index]} (${getCount(tabNames[index])})',
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 7),

                // Tab Content
                Expanded(
                  child: TabBarView(
                    controller: tabController,

                    children: tabNames.map((tab) {

                      final filtered = getCandidates(tab);

                      if (filtered.isEmpty) {

                        return Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [

                              const Icon(
                                Icons.people_outline,
                                size: 42,
                                color: Colors.grey,
                              ),

                              const SizedBox(height: 10),

                              Text(
                                'No $tab candidates yet',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      return RefreshIndicator(
                        onRefresh: _fetchApplications,

                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(
                            20,
                            0,
                            20,
                            18,
                          ),

                          children: filtered
                              .map(candidateCard)
                              .toList(),
                        ),
                      );

                    }).toList(),
                  ),
                ),
              ],
            ),

      // Bottom Navigation
      bottomNavigationBar: RecruiterBottomNav(
        currentIndex: 2,
        onItemSelected: (index) {
          changePage(context, index);
        },
      ),
    );
  }
}
