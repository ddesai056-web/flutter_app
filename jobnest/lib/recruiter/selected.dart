import 'package:flutter/material.dart';
import 'candidate_ui.dart';
import 'candidate_profile.dart';
import 'services/recruiter_service.dart';
import 'models/recruiter_models.dart';
import 'resources/colorsresource.dart';

class Selected extends StatefulWidget {
  const Selected({super.key});

  @override
  State<Selected> createState() => _SelectedState();
}

class _SelectedState extends State<Selected> {
  final RecruiterService _recruiterService = RecruiterService();
  List<RecruiterApplicationModel> _candidates = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchSelected();
  }

  Future<void> _fetchSelected() async {
    setState(() => _isLoading = true);
    try {
      final list = await _recruiterService.getApplications(status: 'selected');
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
      title: 'Selected Candidates',
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetchSelected,
              child: _candidates.isEmpty
                  ? const Center(
                      child: Text(
                        'No selected candidates yet.',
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
                                      "Selected • ${app.appliedAt.isNotEmpty ? app.appliedAt.split('T')[0] : ''}",
                                      style: const TextStyle(color: Colors.green, fontSize: 10, fontWeight: FontWeight.w600),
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
                                  ).then((_) => _fetchSelected());
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: ColorsResource.primary,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                                child: const Text('View', style: TextStyle(fontSize: 12)),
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
