import 'package:flutter/material.dart';
import 'resources/textplaceholder.dart';
import 'resources/colorsresource.dart';
import 'resources/imagestrings.dart';
import 'recruiter_bottom_nav.dart';
import 'recruiter_dashboard.dart';
import 'manage_jobs.dart';
import 'applications.dart';
import 'company_profile.dart';

class EditRecruiterProfile extends StatefulWidget {
  const EditRecruiterProfile({super.key});

  @override
  State<EditRecruiterProfile> createState() =>
      _EditRecruiterProfileState();
}

class _EditRecruiterProfileState
    extends State<EditRecruiterProfile> {
  String? selectedGender = 'Male';

  final TextEditingController recruiterName =
      TextEditingController(text: 'Rahul Patel');

  final TextEditingController recruiterEmail =
      TextEditingController(text: 'hr@nextinn.com');

  final TextEditingController recruiterPhone =
      TextEditingController(text: '+91 98765 43210');

  final TextEditingController companyName =
      TextEditingController(text: 'NextInn');

  final TextEditingController industry =
      TextEditingController(text: 'IT Services & Consulting');

  final TextEditingController website =
      TextEditingController(text: 'https://www.google.com');

  final TextEditingController companyEmail =
      TextEditingController(text: 'hr@nextinn.com');

  final TextEditingController companyPhone =
      TextEditingController(text: '+91 98765 43210');

  final TextEditingController address =
      TextEditingController(
    text: '1600 Amphitheatre Parkway, Mountain View, CA 94043, USA',
  );

  final TextEditingController description =
      TextEditingController(
    text: 'Google is a global technology company that focuses on '
        'search, cloud computing, software, and AI.',
  );

  Widget field(
    String label,
    TextEditingController controller, {
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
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
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.bold,
          color: ColorsResource.textDark,
        ),
      ),
    );
  }

  @override
  void dispose() {
    recruiterName.dispose();
    recruiterEmail.dispose();
    recruiterPhone.dispose();
    companyName.dispose();
    industry.dispose();
    website.dispose();
    companyEmail.dispose();
    companyPhone.dispose();
    address.dispose();
    description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsResource.background,

      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  Container(
                    height: 85,
                    width: 85,
                    decoration: BoxDecoration(
                      color: ColorsResource.primaryLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Image.asset(
                      ImageStrings.recruiterProfile,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.person,
                          size: 42,
                          color: ColorsResource.primary,
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 8),

                  TextButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Profile image upload can be added here.',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.camera_alt_outlined),
                    label: const Text('Change Profile Photo'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            sectionTitle('Recruiter Information'),

            const SizedBox(height: 12),

            field('Recruiter Name', recruiterName),

            field(
              'Recruiter Phone Number',
              recruiterPhone,
              keyboardType: TextInputType.phone,
            ),

            field(
              'Recruiter Email',
              recruiterEmail,
              keyboardType: TextInputType.emailAddress,
            ),

            DropdownButtonFormField<String>(
              value: selectedGender,
              decoration: InputDecoration(
                labelText: 'Gender',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'Male',
                  child: Text('Male'),
                ),
                DropdownMenuItem(
                  value: 'Female',
                  child: Text('Female'),
                ),
                DropdownMenuItem(
                  value: 'Other',
                  child: Text('Other'),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  selectedGender = value;
                });
              },
            ),

            const SizedBox(height: 25),

            sectionTitle('Company Information'),

            const SizedBox(height: 12),

            field(TextPlaceholder.companyName, companyName),

            field(TextPlaceholder.industry, industry),

            field(
              TextPlaceholder.website,
              website,
              keyboardType: TextInputType.url,
            ),

            field(
              'Company Email',
              companyEmail,
              keyboardType: TextInputType.emailAddress,
            ),

            field(
              'Company Phone Number',
              companyPhone,
              keyboardType: TextInputType.phone,
            ),

            field(
              'Full Address',
              address,
              maxLines: 3,
            ),

            field(
              TextPlaceholder.companyDescription,
              description,
              maxLines: 4,
            ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Profile changes are ready to save.',
                      ),
                    ),
                  );
                },
                child: const Text(TextPlaceholder.saveChanges),
              ),
            ),

            const SizedBox(height: 10),
          ],
        ),
      ),

      // Bottom Navigation Bar
      bottomNavigationBar: RecruiterBottomNav(
        currentIndex: 3,
        onItemSelected: (index) {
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
          } else if (index == 2) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const Applications(),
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
        },
      ),
    );
  }
}