
import 'package:flutter/material.dart';

import 'resources/colorsresource.dart';
import 'resources/textplaceholder.dart';
import 'models/recruiter_models.dart';
import 'services/recruiter_service.dart';

class AddJob extends StatefulWidget {
  const AddJob({super.key});

  @override
  State<AddJob> createState() => _AddJobState();
}

class _AddJobState extends State<AddJob> {
  final _formKey = GlobalKey<FormState>();
  final RecruiterService _recruiterService = RecruiterService();

  final _titleController = TextEditingController();
  final _salaryMinController = TextEditingController();
  final _salaryMaxController = TextEditingController();
  final _locationController = TextEditingController();
  final _vacanciesController = TextEditingController(text: '1');
  final _skillsController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _selectedJobType = 'full_time';
  String _selectedExperience = '1-3 years';

  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _salaryMinController.dispose();
    _salaryMaxController.dispose();
    _locationController.dispose();
    _vacanciesController.dispose();
    _skillsController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submitJob() async {
    if (_isLoading) return;

    // Validate form
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final String description =
        _descriptionController.text.trim();

    if (description.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter job description'),
        ),
      );
      return;
    }

    final skillsList = _skillsController.text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    // Validate salary values
    final salaryMinText = _salaryMinController.text.trim();
    final salaryMaxText = _salaryMaxController.text.trim();

    final salaryMin = salaryMinText.isEmpty
        ? null
        : int.tryParse(salaryMinText);

    final salaryMax = salaryMaxText.isEmpty
        ? null
        : int.tryParse(salaryMaxText);

    if (salaryMinText.isNotEmpty && salaryMin == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a valid minimum salary'),
        ),
      );
      return;
    }

    if (salaryMaxText.isNotEmpty && salaryMax == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a valid maximum salary'),
        ),
      );
      return;
    }

    if (salaryMin != null &&
        salaryMax != null &&
        salaryMax < salaryMin) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Maximum salary must be greater than minimum salary',
          ),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final jobData = <String, dynamic>{
        'job_title': _titleController.text.trim(),

        // IMPORTANT:
        // Laravel expects "description", not "job_description".
        'description': description,

        'location': _locationController.text.trim().isNotEmpty
            ? _locationController.text.trim()
            : 'Remote',

        'salary_min': salaryMin,
        'salary_max': salaryMax,
        'salary_currency': 'INR',
        'salary_period': 'yearly',
        'job_type': _selectedJobType,
        'experience_required': _selectedExperience,
        'vacancies':
            int.tryParse(_vacanciesController.text.trim()) ?? 1,
        'category_id': 1,
        'skills': skillsList,
        'job_status': 'active',
      };

      debugPrint('Job Data: $jobData');
      debugPrint('Description Sent: $description');

      await _recruiterService.createJob(jobData);

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Job posted successfully!'),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceAll('Exception: ', ''),
          ),
        ),
      );
    }
  }

  Widget field({
    required String label,
    required String hint,
    required TextEditingController controller,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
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
        title: const Text(TextPlaceholder.addNewJob),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),

        child: Form(
          key: _formKey,

          child: Column(
            children: [
              // Job Title
              field(
                label: TextPlaceholder.jobTitle,
                hint: 'e.g. Flutter Developer',
                controller: _titleController,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Job title is required';
                  }
                  return null;
                },
              ),

              // Job Type
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: DropdownButtonFormField<String>(
                  value: _selectedJobType,
                  decoration: InputDecoration(
                    labelText: TextPlaceholder.jobType,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'full_time',
                      child: Text('Full Time'),
                    ),
                    DropdownMenuItem(
                      value: 'part_time',
                      child: Text('Part Time'),
                    ),
                    DropdownMenuItem(
                      value: 'contract',
                      child: Text('Contract'),
                    ),
                    DropdownMenuItem(
                      value: 'remote',
                      child: Text('Remote'),
                    ),
                    DropdownMenuItem(
                      value: 'internship',
                      child: Text('Internship'),
                    ),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        _selectedJobType = val;
                      });
                    }
                  },
                ),
              ),

              // Experience
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: DropdownButtonFormField<String>(
                  value: _selectedExperience,
                  decoration: InputDecoration(
                    labelText: TextPlaceholder.experience,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'fresher',
                      child: Text('Fresher'),
                    ),
                    DropdownMenuItem(
                      value: '1-3 years',
                      child: Text('1-3 Years'),
                    ),
                    DropdownMenuItem(
                      value: '3-5 years',
                      child: Text('3-5 Years'),
                    ),
                    DropdownMenuItem(
                      value: '5+ years',
                      child: Text('5+ Years'),
                    ),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        _selectedExperience = val;
                      });
                    }
                  },
                ),
              ),

              // Salary
              Row(
                children: [
                  Expanded(
                    child: field(
                      label: 'Min Salary (₹)',
                      hint: '300000',
                      controller: _salaryMinController,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: field(
                      label: 'Max Salary (₹)',
                      hint: '600000',
                      controller: _salaryMaxController,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),

              // Location
              field(
                label: TextPlaceholder.location,
                hint: 'e.g. Ahmedabad / Remote',
                controller: _locationController,
              ),

              // Vacancies
              field(
                label: TextPlaceholder.vacancies,
                hint: '1',
                controller: _vacanciesController,
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null ||
                      v.trim().isEmpty ||
                      int.tryParse(v.trim()) == null ||
                      int.parse(v.trim()) < 1) {
                    return 'Enter valid vacancies';
                  }
                  return null;
                },
              ),

              // Skills
              field(
                label: TextPlaceholder.skills,
                hint: 'Flutter, Dart, REST API (comma-separated)',
                controller: _skillsController,
              ),

              // Job Description
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextFormField(
                  controller: _descriptionController,
                  keyboardType: TextInputType.multiline,
                  minLines: 4,
                  maxLines: 6,
                  textCapitalization: TextCapitalization.sentences,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Description is required';
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                    labelText: TextPlaceholder.jobDescription,
                    hintText:
                        'Write job requirements and description here...',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Post Job Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitJob,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorsResource.primary,
                    foregroundColor: ColorsResource.white,
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          TextPlaceholder.postJob,
                        ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
