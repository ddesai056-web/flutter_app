import 'package:flutter/material.dart';
import 'resources/textplaceholder.dart';
import 'resources/colorsresource.dart';
import 'recruiter_bottom_nav.dart';
import 'recruiter_dashboard.dart';
import 'applications.dart';
import 'company_profile.dart';
import 'add_job.dart';
import 'edit_job.dart';
import 'models/recruiter_models.dart';
import 'services/recruiter_service.dart';

class ManageJobs extends StatefulWidget {
  const ManageJobs({super.key});

  @override
  State<ManageJobs> createState() => _ManageJobsState();
}

class _ManageJobsState extends State<ManageJobs> {
  int currentIndex = 1;
  String selectedFilter = 'All';

  final RecruiterService _recruiterService = RecruiterService();
  List<RecruiterJobModel> _jobs = [];
  bool _isLoading = true;

  static const Color purple = ColorsResource.primary;

  @override
  void initState() {
    super.initState();
    _fetchJobs();
  }

  Future<void> _fetchJobs() async {
    setState(() => _isLoading = true);
    try {
      final status = selectedFilter == 'All' ? null : selectedFilter.toLowerCase();
      final list = await _recruiterService.getJobs(status: status);
      if (mounted) {
        setState(() {
          _jobs = list;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _toggleJobStatus(RecruiterJobModel job) async {
    final nextStatus = job.isActive ? 'closed' : 'active';
    try {
      await _recruiterService.updateJobStatus(job.jobId, nextStatus);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Job status updated to ${nextStatus.toUpperCase()}')),
        );
        _fetchJobs();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))),
        );
      }
    }
  }

  Future<void> _deleteJob(int jobId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Job?'),
        content: const Text('Are you sure you want to delete this job posting?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _recruiterService.deleteJob(jobId);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Job deleted successfully')),
          );
          _fetchJobs();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))),
          );
        }
      }
    }
  }

  void changePage(int index) {
    if (index == 0) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const RecruiterDashboard()),
      );
    } else if (index == 2) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const Applications()),
      );
    } else if (index == 3) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const RecruiterProfile()),
      );
    }
  }

  Widget statBox(String number, String title) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 5),
        padding: const EdgeInsets.symmetric(vertical: 17),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F6FF),
          border: Border.all(color: const Color(0xFFE0E5FF)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              number,
              style: const TextStyle(
                color: purple,
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              title,
              style: const TextStyle(color: purple, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  Widget filterButton(String title) {
    bool selected = selectedFilter == title;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedFilter = title;
          });
          _fetchJobs();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? purple : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? ColorsResource.white : Colors.blueGrey,
              fontSize: 13,
              fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Widget jobCard(RecruiterJobModel job) {
    bool active = job.isActive;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: ColorsResource.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEEEEF3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  job.jobTitle,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF202638),
                  ),
                ),
              ),
              InkWell(
                onTap: () => _toggleJobStatus(job),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: active ? const Color(0xFFE9F9EF) : const Color(0xFFFFEEEE),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(
                    job.jobStatus.toUpperCase(),
                    style: TextStyle(
                      color: active ? const Color(0xFF16A34A) : Colors.red,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              const Icon(Icons.location_on_outlined, size: 14, color: Colors.blueGrey),
              const SizedBox(width: 5),
              Text(
                job.location ?? 'Remote',
                style: const TextStyle(fontSize: 12, color: Colors.blueGrey),
              ),
            ],
          ),

          const SizedBox(height: 5),

          Row(
            children: [
              const Icon(Icons.work_outline, size: 14, color: Colors.blueGrey),
              const SizedBox(width: 5),
              Text(
                job.salaryRange,
                style: const TextStyle(fontSize: 12, color: Colors.blueGrey),
              ),
            ],
          ),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: Color(0xFFF0F0F4)),
          ),

          Row(
            children: [
              const Icon(Icons.people_outline, size: 16, color: Color(0xFF475569)),
              const SizedBox(width: 6),

              Expanded(
                child: Text(
                  '${job.applicationCount} Applications',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF475569),
                  ),
                ),
              ),

              IconButton(
                icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red),
                onPressed: () => _deleteJob(job.jobId),
              ),

              OutlinedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EditJob(job: job),
                    ),
                  ).then((_) => _fetchJobs());
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: ColorsResource.primary,
                  side: const BorderSide(color: ColorsResource.primary),
                  minimumSize: const Size(52, 32),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text('Edit', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeCount = _jobs.where((j) => j.isActive).length;
    final closedCount = _jobs.where((j) => !j.isActive).length;

    return Scaffold(
      backgroundColor: ColorsResource.white,
      appBar: AppBar(
        backgroundColor: ColorsResource.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: Color(0xFF475569)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          TextPlaceholder.manageJobs,
          style: TextStyle(
            color: Color(0xFF202638),
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          const SizedBox(height: 12),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                statBox('${_jobs.length}', TextPlaceholder.totalJobs),
                statBox('$activeCount', 'ACTIVE'),
                statBox('$closedCount', 'CLOSED'),
              ],
            ),
          ),

          const SizedBox(height: 18),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 11),
            child: Row(
              children: [
                filterButton('All'),
                filterButton('Active'),
                filterButton('Closed'),
              ],
            ),
          ),

          const SizedBox(height: 20),

          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _jobs.isEmpty
                    ? const Center(
                        child: Text('No jobs posted yet. Click + to post a new job.', style: TextStyle(color: Colors.grey)),
                      )
                    : RefreshIndicator(
                        onRefresh: _fetchJobs,
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(11, 0, 11, 12),
                          children: _jobs.map(jobCard).toList(),
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final created = await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (_) => const AddJob()),
          );
          if (created == true) {
            _fetchJobs();
          }
        },
        backgroundColor: purple,
        foregroundColor: ColorsResource.white,
        elevation: 3,
        icon: const Icon(Icons.add),
        label: const Text('Post New Job', style: TextStyle(fontWeight: FontWeight.w600)),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: RecruiterBottomNav(
        currentIndex: currentIndex,
        onItemSelected: changePage,
      ),
    );
  }
}
