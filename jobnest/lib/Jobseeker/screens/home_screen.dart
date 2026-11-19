import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

// Services & Models
import '../../core/auth_manager.dart';
import '../services/auth_service.dart';
import '../services/job_service.dart';
import '../services/saved_service.dart';
import '../services/seeker_profile_service.dart';
import '../models/job_model.dart';
import '../models/category_model.dart';
import '../models/user_model.dart';

// Screens
import 'saved_screen.dart';
import 'search_screen.dart';
import 'profile_screen.dart';
import 'manage_resumes_screen.dart';
import 'category_jobs_screen.dart';
import 'all_jobs_screen.dart';
import 'job_details_screen.dart';
import '../applied_job_list.dart';
import '../widgets/app_bottom_nav_bar.dart';

class HomeScreen extends StatefulWidget {
  final int initialIndex;
  const HomeScreen({super.key, this.initialIndex = 0});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Color primaryPurple = const Color(0xFF674AEF);
  final Color bgColor = const Color(0xFFF8F9FB);

  late int _currentIndex;

  // Data State
  final SeekerProfileService _seekerProfileService = SeekerProfileService();
  final AuthService _authService = AuthService();
  UserModel? _currentUser;
  List<CategoryModel> _categories = [];
  List<JobModel> _featuredJobs = [];
  List<JobModel> _recentJobs = [];
  bool _isLoading = true;

  // Dynamic Stats State
  int _applicationCount = 0;
  int _interviewCount = 0;
  int _savedCount = 0;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _loadData();
  }

  // ============================================================
  // FETCH DYNAMIC DATA FROM SQL DATABASE (VIA API)
  // ============================================================
  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    try {
      // 1. Resolve user from AuthManager or SharedPreferences
      if (AuthManager.instance.userModel != null) {
        _currentUser = AuthManager.instance.userModel;
      } else {
        final prefs = await SharedPreferences.getInstance();
        final userStr = prefs.getString('auth_user') ?? prefs.getString('user');
        if (userStr != null) {
          _currentUser = UserModel.fromJson(jsonDecode(userStr));
        }
      }

      // 2. Fetch live user details from backend if not already loaded
      if (_currentUser == null) {
        try {
          _currentUser = await _authService.getMe();
        } catch (_) {}
      }

      final dashboard = await _seekerProfileService.getSeekerDashboard();

      if (!mounted) return;

      setState(() {
        _categories = dashboard.categories;
        _featuredJobs = dashboard.featuredJobs;
        _recentJobs = dashboard.recentJobs;
        _applicationCount = dashboard.applicationCount;
        _interviewCount = dashboard.upcomingInterviewCount;
        _savedCount = dashboard.savedJobCount;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error loading data: $e')));
    }
  }

  // 🚨 FIX: Changed from `late final List<Widget>` to a dynamic Method
  List<Widget> _getPages() {
    return [
      _buildHomeBody(),
      const SavedScreen(),
      const ManageResumesScreen(),
      const AppliedJobsScreen(),
      const ProfileScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final pages = _getPages(); // Builds fresh pages with updated data

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: _isLoading && _currentIndex == 0
            ? const Center(child: CircularProgressIndicator())
            : pages[_currentIndex],
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }

  // ============================================================
  // NAVIGATION HELPERS
  // ============================================================
  void _openSearch() => Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => const SearchScreen()),
  );
  void _openAllJobs() => Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => const AllJobsScreen()),
  );

  void _openJobDetails(int jobId) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => JobDetailsScreen(jobId: jobId)),
    );
  }

  void _openCategoryJobs(int categoryId, String categoryName) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CategoryJobsScreen(
          categoryId: categoryId,
          categoryName: categoryName,
        ),
      ),
    );
  }

  // ============================================================
  // HOME BODY
  // ============================================================
  Widget _buildHomeBody() {
    return RefreshIndicator(
      onRefresh: _loadData,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 20),
            _buildSearchBar(),
            const SizedBox(height: 20),
            _buildStatsCard(),
            const SizedBox(height: 24),

            _buildSectionHeader(
              title: "Browse Categories",
              onTap: _openAllJobs,
            ),
            const SizedBox(height: 12),
            _buildCategoriesList(),
            const SizedBox(height: 24),

            _buildSectionHeader(title: "Featured Jobs", onTap: _openSearch),
            const SizedBox(height: 12),
            _buildFeaturedJobsList(),
            const SizedBox(height: 24),

            _buildSectionHeader(title: "Recent Jobs", onTap: _openSearch),
            const SizedBox(height: 12),
            _buildRecentJobsList(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // HEADER
  // ============================================================
  Widget _buildHeader() {
    final name = (_currentUser?.fullName != null && _currentUser!.fullName.isNotEmpty && _currentUser!.fullName != 'User')
        ? _currentUser!.fullName
        : (AuthManager.instance.fullName.isNotEmpty ? AuthManager.instance.fullName : "Job Seeker");
    final initial = name.isNotEmpty ? name[0].toUpperCase() : "J";

    return GestureDetector(
      onTap: () => setState(() => _currentIndex = 4),
      child: Row(
        children: [
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: primaryPurple,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                initial,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Welcome back 👋",
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
              Text(
                name,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Spacer(),
          Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey[400]),
        ],
      ),
    );
  }

  // ============================================================
  // SEARCH BAR
  // ============================================================
  Widget _buildSearchBar() {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: _openSearch,
            child: Container(
              height: 50,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.search, color: Colors.grey[400]),
                  const SizedBox(width: 10),
                  Text(
                    "Search job, company...",
                    style: TextStyle(color: Colors.grey[400], fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        GestureDetector(
          onTap: _openSearch,
          child: Container(
            height: 50,
            width: 50,
            decoration: BoxDecoration(
              color: primaryPurple,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.tune, color: Colors.white),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // STATS CARD (Dynamic Counts)
  // ============================================================
  Widget _buildStatsCard() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: primaryPurple,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          GestureDetector(
            onTap: () => setState(() => _currentIndex = 3),
            child: _buildStatItem(
              icon: Icons.description_outlined,
              value: "$_applicationCount",
              label: "Applications",
            ),
          ),
          GestureDetector(
            onTap: () => setState(() => _currentIndex = 3),
            child: _buildStatItem(
              icon: Icons.work_outline,
              value: "$_interviewCount",
              label: "Interview",
            ),
          ),
          GestureDetector(
            onTap: () => setState(() => _currentIndex = 1),
            child: _buildStatItem(
              icon: Icons.bookmark_border,
              value: "$_savedCount",
              label: "Saved Jobs",
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 10),
        ),
      ],
    );
  }

  // ============================================================
  // SECTION HEADER
  // ============================================================
  Widget _buildSectionHeader({
    required String title,
    required VoidCallback onTap,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        GestureDetector(
          onTap: onTap,
          child: Text(
            "See All",
            style: TextStyle(
              fontSize: 12,
              color: primaryPurple,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // CATEGORIES
  // ============================================================
  Widget _buildCategoriesList() {
    if (_categories.isEmpty) return const Text("No categories available");

    return SizedBox(
      height: 85,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final cat = _categories[index];
          final isSelected = index == 0;

          return GestureDetector(
            onTap: () => _openCategoryJobs(cat.id, cat.job),
            child: Container(
              width: 75,
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: isSelected ? primaryPurple : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: isSelected
                    ? null
                    : Border.all(color: Colors.grey[200]!),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.work_outline,
                    color: isSelected ? Colors.white : primaryPurple,
                    size: 24,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    cat.job,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Colors.white : Colors.black87,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ============================================================
  // FEATURED JOBS
  // ============================================================
  Widget _buildFeaturedJobsList() {
    if (_featuredJobs.isEmpty) return const Text("No featured jobs available");

    return SizedBox(
      height: 180,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _featuredJobs.length,
        separatorBuilder: (_, __) => const SizedBox(width: 16),
        itemBuilder: (context, index) {
          final job = _featuredJobs[index];
          final companyInitial =
              job.companyName != null && job.companyName!.isNotEmpty
              ? job.companyName![0]
              : 'C';

          return GestureDetector(
            onTap: () => _openJobDetails(job.jobId),
            child: Container(
              width: 260,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: primaryPurple,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: Text(
                            companyInitial,
                            style: TextStyle(
                              color: primaryPurple,
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => setState(() => _currentIndex = 1),
                        child: const Icon(
                          Icons.bookmark_border,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    job.jobTitle,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    job.companyName ?? 'Company Name',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            color: Colors.white70,
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            job.location ?? 'Remote',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        job.salaryRange,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ============================================================
  // RECENT JOBS
  // ============================================================
  Widget _buildRecentJobsList() {
    if (_recentJobs.isEmpty) return const Text("No recent jobs available");

    return Column(
      children: _recentJobs.take(5).map((job) {
        return GestureDetector(
          onTap: () => _openJobDetails(job.jobId),
          child: _buildRecentJobCard(job),
        );
      }).toList(),
    );
  }

  Widget _buildRecentJobCard(JobModel job) {
    final companyInitial =
        job.companyName != null && job.companyName!.isNotEmpty
        ? job.companyName![0]
        : 'C';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: primaryPurple.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                companyInitial,
                style: TextStyle(
                  color: primaryPurple,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  job.jobTitle,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  job.companyName ?? 'Company Name',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 12,
                      color: Colors.grey[500],
                    ),
                    const SizedBox(width: 4),
                    Text(
                      job.location ?? 'Remote',
                      style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => setState(() => _currentIndex = 1),
            child: Icon(Icons.bookmark_border, color: Colors.grey[400]),
          ),
        ],
      ),
    );
  }
}
