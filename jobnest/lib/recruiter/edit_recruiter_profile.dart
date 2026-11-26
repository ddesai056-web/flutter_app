import 'package:flutter/material.dart';
import 'resources/textplaceholder.dart';
import 'resources/colorsresource.dart';
import 'services/recruiter_service.dart';

class EditRecruiterProfile extends StatefulWidget {
  final Map<String, dynamic>? recruiterData;
  final Map<String, dynamic>? companyData;

  const EditRecruiterProfile({
    super.key,
    this.recruiterData,
    this.companyData,
  });

  @override
  State<EditRecruiterProfile> createState() => _EditRecruiterProfileState();
}

class _EditRecruiterProfileState extends State<EditRecruiterProfile> {
  final RecruiterService _recruiterService = RecruiterService();
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;

  late final TextEditingController recruiterName;
  late final TextEditingController recruiterPhone;
  late final TextEditingController designationController;
  late final TextEditingController departmentController;

  late final TextEditingController companyName;
  late final TextEditingController industry;
  late final TextEditingController website;
  late final TextEditingController companyEmail;
  late final TextEditingController companyPhone;
  late final TextEditingController cityController;
  late final TextEditingController address;
  late final TextEditingController description;

  String? selectedGender;

  static String? _normalizeGender(dynamic val) {
    if (val == null) return null;
    final s = val.toString().trim().toLowerCase();
    if (s == 'male') return 'Male';
    if (s == 'female') return 'Female';
    if (s == 'other') return 'Other';
    return null;
  }

  @override
  void initState() {
    super.initState();
    final r = widget.recruiterData;
    final c = widget.companyData;

    recruiterName = TextEditingController(text: r?['full_name'] ?? '');
    recruiterPhone = TextEditingController(text: r?['phone'] ?? '');
    designationController = TextEditingController(text: r?['designation'] ?? '');
    departmentController = TextEditingController(text: r?['department'] ?? '');
    selectedGender = _normalizeGender(r?['gender']) ?? 'Male';

    companyName = TextEditingController(text: c?['company_name'] ?? '');
    industry = TextEditingController(text: c?['industry'] ?? '');
    website = TextEditingController(text: c?['website'] ?? '');
    companyEmail = TextEditingController(text: c?['company_email'] ?? '');
    companyPhone = TextEditingController(text: c?['company_phone'] ?? '');
    cityController = TextEditingController(text: c?['city'] ?? '');
    address = TextEditingController(text: c?['full_address'] ?? '');
    description = TextEditingController(text: c?['description'] ?? '');
  }

  @override
  void dispose() {
    recruiterName.dispose();
    recruiterPhone.dispose();
    designationController.dispose();
    departmentController.dispose();
    companyName.dispose();
    industry.dispose();
    website.dispose();
    companyEmail.dispose();
    companyPhone.dispose();
    cityController.dispose();
    address.dispose();
    description.dispose();
    super.dispose();
  }

  Future<void> _saveAll() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final nameParts = recruiterName.text.trim().split(RegExp(r'\s+'));
      final firstName = nameParts.isNotEmpty ? nameParts.first : '';
      final lastName = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : firstName;

      // 1. Update Recruiter Personal Profile
      await _recruiterService.updateProfile({
        'first_name': firstName,
        'last_name': lastName,
        'full_name': recruiterName.text.trim(),
        'phone': recruiterPhone.text.trim(),
        'designation': designationController.text.trim(),
        'department': departmentController.text.trim(),
        if (selectedGender != null) 'gender': selectedGender!.toLowerCase(),
      });

      // 2. Update Company Details
      await _recruiterService.updateCompany({
        'company_name': companyName.text.trim(),
        if (industry.text.trim().isNotEmpty) 'industry': industry.text.trim(),
        if (website.text.trim().isNotEmpty) 'website': website.text.trim(),
        if (companyEmail.text.trim().isNotEmpty) 'company_email': companyEmail.text.trim(),
        if (companyPhone.text.trim().isNotEmpty) 'company_phone': companyPhone.text.trim(),
        if (cityController.text.trim().isNotEmpty) 'city': cityController.text.trim(),
        if (address.text.trim().isNotEmpty) 'full_address': address.text.trim(),
        if (description.text.trim().isNotEmpty) 'description': description.text.trim(),
      });

      if (!mounted) return;
      setState(() => _isSaving = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile and company updated successfully!')),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))),
      );
    }
  }

  Widget field(
    String label,
    TextEditingController controller, {
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: ColorsResource.textDark,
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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Edit Recruiter Profile',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              sectionTitle('Recruiter Information'),
              field(
                'Full Name',
                recruiterName,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Name is required' : null,
              ),
              field('Phone', recruiterPhone, keyboardType: TextInputType.phone),
              field('Designation / Job Title', designationController),
              field('Department', departmentController),

              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: DropdownButtonFormField<String>(
                  value: ['Male', 'Female', 'Other'].contains(selectedGender)
                      ? selectedGender
                      : 'Male',
                  decoration: InputDecoration(
                    labelText: 'Gender',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'Male', child: Text('Male')),
                    DropdownMenuItem(value: 'Female', child: Text('Female')),
                    DropdownMenuItem(value: 'Other', child: Text('Other')),
                  ],
                  onChanged: (val) {
                    if (val != null) setState(() => selectedGender = val);
                  },
                ),
              ),

              const SizedBox(height: 16),

              sectionTitle('Company Information'),
              field(
                TextPlaceholder.companyName,
                companyName,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Company name is required' : null,
              ),
              field(TextPlaceholder.industry, industry),
              field(TextPlaceholder.website, website, keyboardType: TextInputType.url),
              field('Company Email', companyEmail, keyboardType: TextInputType.emailAddress),
              field('Company Phone', companyPhone, keyboardType: TextInputType.phone),
              field(TextPlaceholder.city, cityController),
              field('Full Address', address, maxLines: 2),
              field(TextPlaceholder.companyDescription, description, maxLines: 3),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveAll,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorsResource.primary,
                    foregroundColor: ColorsResource.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: _isSaving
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
