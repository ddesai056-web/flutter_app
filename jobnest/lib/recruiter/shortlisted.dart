import 'package:flutter/material.dart';
import 'candidate_ui.dart';
import 'candidate_profile.dart';
import 'services/recruiter_service.dart';
import 'models/recruiter_models.dart';
import 'resources/colorsresource.dart';

class Shortlisted extends StatefulWidget {
  const Shortlisted({super.key});

  @override
  State<Shortlisted> createState() => _ShortlistedState();
}

class _ShortlistedState extends State<Shortlisted> {
  final RecruiterService _recruiterService = RecruiterService();
  List<RecruiterApplicationModel> _candidates = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchShortlisted();
  }

  Future<void> _fetchShortlisted() async {
    setState(() => _isLoading = true);
    try {
      final list = await _recruiterService.getApplications(status: 'shortlisted');
      if (mounted) {
        setState(() {
          _candidates = list;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CandidateShell(
      title: 'Shortlisted Candidates',
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetchShortlisted,
              child: _candidates.isEmpty
                  ? const Center(
                      child: Text(
                        'No shortlisted candidates yet.',
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _candidates.length,
                      itemBuilder: (context, index) {
                        final app = _candidates[index];
                        final initial = app.candidateName.isNotEmpty ? app.candidateName[0] : 'C';

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFF0F0F5)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.03),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 22,
                                backgroundColor: ColorsResource.primaryLight,
                                child: Text(
                                  initial,
                                  style: const TextStyle(
                                    color: ColorsResource.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      app.candidateName,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      app.jobTitle,
                                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      app.highestEducation ?? 'Education not provided',
                                      style: const TextStyle(color: Colors.blueGrey, fontSize: 10),
                                    ),
                                  ],
                                ),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => CandidateProfile(applicationId: app.applicationId),
                                    ),
                                  ).then((_) => _fetchShortlisted());
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: ColorsResource.primary,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                                child: const Text('Review', style: TextStyle(fontSize: 12)),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}
