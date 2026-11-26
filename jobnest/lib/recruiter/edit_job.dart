import 'package:flutter/material.dart';
import 'resources/colorsresource.dart';
import 'resources/textplaceholder.dart';
import 'models/recruiter_models.dart';
import 'services/recruiter_service.dart';

class EditJob extends StatefulWidget {
  final RecruiterJobModel? job;
  const EditJob({super.key, this.job});

  @override
  State<EditJob> createState() => _EditJobState();
}

class _EditJobState extends State<EditJob> {
  final _formKey = GlobalKey<FormState>();
  final RecruiterService _recruiterService = RecruiterService();

  late final TextEditingController _titleController;
  late final TextEditingController _salaryMinController;
  late final TextEditingController _salaryMaxController;
  late final TextEditingController _locationController;
  late final TextEditingController _vacanciesController;
  late final TextEditingController _skillsController;
  late final TextEditingController _descriptionController;

  String _selectedJobType = 'full_time';
  String _selectedExperience = '1-3 years';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final j = widget.job;
    _titleController = TextEditingController(text: j?.jobTitle ?? '');
    _salaryMinController = TextEditingController(text: j?.salaryMin != null ? j!.salaryMin.toString() : '');
    _salaryMaxController = TextEditingController(text: j?.salaryMax != null ? j!.salaryMax.toString() : '');
    _locationController = TextEditingController(text: j?.location ?? '');
    _vacanciesController = TextEditingController(text: j?.vacancies != null ? j!.vacancies.toString() : '1');
    _skillsController = TextEditingController(text: j?.skills.join(', ') ?? '');
    _descriptionController = TextEditingController(text: j?.description ?? '');

    if (j?.jobType != null && j!.jobType!.isNotEmpty) {
      _selectedJobType = j.jobType!;
    }
    if (j?.experienceRequired != null && j!.experienceRequired!.isNotEmpty) {
      _selectedExperience = j.experienceRequired!;
    }
  }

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

  Future<void> _updateJob() async {
    if (widget.job == null) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final skillsList = _skillsController.text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    try {
      await _recruiterService.updateJob(widget.job!.jobId, {
        'job_title': _titleController.text.trim(),
        'description': _descriptionController.text.trim(),
        'location': _locationController.text.trim().isNotEmpty ? _locationController.text.trim() : 'Remote',
        'salary_min': int.tryParse(_salaryMinController.text.trim()),
        'salary_max': int.tryParse(_salaryMaxController.text.trim()),
        'salary_currency': 'INR',
        'salary_period': 'yearly',
        'job_type': _selectedJobType,
        'experience_required': _selectedExperience,
        'vacancies': int.tryParse(_vacanciesController.text.trim()) ?? 1,
        'skills': skillsList,
      });

      if (!mounted) return;
      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Job updated successfully!')),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))),
      );
    }
  }

  Widget field({
    required String label,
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
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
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
        title: const Text(TextPlaceholder.editJob),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              field(
                label: TextPlaceholder.jobTitle,
                controller: _titleController,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Job title is required' : null,
              ),

              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: DropdownButtonFormField<String>(
                  value: _selectedJobType,
                  decoration: InputDecoration(
                    labelText: TextPlaceholder.jobType,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'full_time', child: Text('Full Time')),
                    DropdownMenuItem(value: 'part_time', child: Text('Part Time')),
                    DropdownMenuItem(value: 'contract', child: Text('Contract')),
                    DropdownMenuItem(value: 'remote', child: Text('Remote')),
                    DropdownMenuItem(value: 'internship', child: Text('Internship')),
                  ],
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedJobType = val);
                  },
                ),
              ),

              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: DropdownButtonFormField<String>(
                  value: _selectedExperience,
                  decoration: InputDecoration(
                    labelText: TextPlaceholder.experience,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'fresher', child: Text('Fresher')),
                    DropdownMenuItem(value: '1-3 years', child: Text('1-3 Years')),
                    DropdownMenuItem(value: '3-5 years', child: Text('3-5 Years')),
                    DropdownMenuItem(value: '5+ years', child: Text('5+ Years')),
                  ],
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedExperience = val);
                  },
                ),
              ),

              Row(
                children: [
                  Expanded(
                    child: field(
                      label: 'Min Salary (₹)',
                      controller: _salaryMinController,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: field(
                      label: 'Max Salary (₹)',
                      controller: _salaryMaxController,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),

              field(
                label: TextPlaceholder.location,
                controller: _locationController,
              ),

              field(
                label: TextPlaceholder.vacancies,
                controller: _vacanciesController,
                keyboardType: TextInputType.number,
              ),

              field(
                label: TextPlaceholder.skills,
                controller: _skillsController,
              ),

              field(
                label: TextPlaceholder.jobDescription,
                controller: _descriptionController,
                maxLines: 4,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Description is required' : null,
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _updateJob,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorsResource.primary,
                    foregroundColor: ColorsResource.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Text('Save Changes'),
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
