import 'package:flutter/material.dart';
import 'candidate_ui.dart';
import 'candidate_profile.dart';
import 'services/recruiter_service.dart';
import 'models/recruiter_models.dart';
import 'resources/colorsresource.dart';

class Hired extends StatefulWidget {
  const Hired({super.key});

  @override
  State<Hired> createState() => _HiredState();
}

class _HiredState extends State<Hired> {
  final RecruiterService _recruiterService = RecruiterService();
  List<RecruiterApplicationModel> _candidates = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchHired();
  }

  Future<void> _fetchHired() async {
    setState(() => _isLoading = true);
    try {
      final list = await _recruiterService.getApplications(status: 'hired');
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
      title: 'Hired Candidates',
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetchHired,
              child: _candidates.isEmpty
                  ? const Center(
                      child: Text(
                        'No hired candidates yet.',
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
                                backgroundColor: const Color(0xFFE8F5E9),
                                child: Text(
                                  initial,
                                  style: const TextStyle(
                                    color: Color(0xFF2E7D32),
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
                                    const Text(
                                      "HIRED",
                                      style: TextStyle(color: Color(0xFF2E7D32), fontSize: 10, fontWeight: FontWeight.bold),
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
                                  ).then((_) => _fetchHired());
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF2E7D32),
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
