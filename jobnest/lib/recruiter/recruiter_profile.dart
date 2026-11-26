
import 'package:flutter/material.dart';
import 'resources/textplaceholder.dart';
import 'resources/colorsresource.dart';
import 'resources/imagestrings.dart';
import 'recruiter_bottom_nav.dart';
import 'edit_recruiter_profile.dart';

class RecruiterProfile extends StatelessWidget {
  const RecruiterProfile({super.key});

  Widget detail(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              color: ColorsResource.textGrey,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value.isEmpty ? 'Not provided' : value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: ColorsResource.textDark,
            ),
          ),
          const SizedBox(height: 8),
          Divider(color: ColorsResource.border),
        ],
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: ColorsResource.textDark,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsResource.background,
      appBar: AppBar(
        title: const Text('Recruiter Profile'),
        backgroundColor: ColorsResource.background,
        foregroundColor: ColorsResource.textDark,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Image.asset(
                      ImageStrings.recruiterProfile,
                      height: 100,
                      width: 100,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: 100,
                          width: 100,
                          color: ColorsResource.primaryLight,
                          child: Icon(
                            Icons.person,
                            size: 55,
                            color: ColorsResource.primary,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Recruiter Name',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: ColorsResource.textDark,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'recruiter@example.com',
                    style: TextStyle(
                      fontSize: 14,
                      color: ColorsResource.textGrey,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: ColorsResource.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: ColorsResource.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  sectionTitle('Recruiter Information'),
                  detail('Recruiter Name', 'Recruiter Name'),
                  detail(TextPlaceholder.phoneNumber, '+91 98765 43210'),
                  detail('Email Address', 'recruiter@example.com'),
                  detail('Gender', 'Not provided'),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: ColorsResource.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: ColorsResource.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  sectionTitle('Company Information'),
                  detail(TextPlaceholder.companyName, TextPlaceholder.companyName),
                  detail(TextPlaceholder.industry, 'Information Technology'),
                  detail(TextPlaceholder.website, 'www.example.com'),
                  detail('Company Email', 'company@example.com'),
                  detail('Company Phone', '+91 98765 12345'),
                  detail('Full Address', 'Enter your complete company address'),
                  detail(TextPlaceholder.companyDescription, 'Enter your company description'),
                ],
              ),
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          const EditRecruiterProfile(),
                    ),
                  );
                },
                icon: const Icon(Icons.edit),
                label: const Text('Edit Profile'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorsResource.primary,
                  foregroundColor: ColorsResource.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
      bottomNavigationBar: RecruiterBottomNav(
        currentIndex: 3,
        onItemSelected: (index) {
          // Navigation is handled by RecruiterBottomNav.
        },
      ),
    );
  }
}
