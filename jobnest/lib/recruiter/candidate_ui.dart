
import 'package:flutter/material.dart';

import 'resources/colorsresource.dart';
import 'recruiter_bottom_nav.dart';
import 'recruiter_dashboard.dart';
import 'manage_jobs.dart';
import 'applications.dart';
import 'recruiter_profile.dart';

class CandidateShell extends StatelessWidget {
  final String title;
  final Widget body;

  const CandidateShell({
    super.key,
    required this.title,
    required this.body,
  });

  void changePage(BuildContext context, int index) {
    final pages = [
      const RecruiterDashboard(),
      const ManageJobs(),
      const Applications(),
      const RecruiterProfile(),
    ];

    if (index >= 0 && index < pages.length) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => pages[index],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsResource.background,
      appBar: AppBar(
        backgroundColor: ColorsResource.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          title,
          style: const TextStyle(
            color: ColorsResource.textDark,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: ColorsResource.textDark,
          ),
          onPressed: () => Navigator.maybePop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.more_vert,
              color: ColorsResource.textDark,
            ),
            onPressed: () {},
          ),
        ],
      ),
      body: SafeArea(child: body),
      bottomNavigationBar: RecruiterBottomNav(
        currentIndex: 2,
        onItemSelected: (index) => changePage(context, index),
      ),
    );
  }
}

class CandidateHeader extends StatelessWidget {
  final bool centered;

  const CandidateHeader({
    super.key,
    this.centered = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: centered
          ? MainAxisAlignment.center
          : MainAxisAlignment.start,
      children: [
        const CircleAvatar(
          radius: 27,
          backgroundColor: ColorsResource.primaryLight,
          child: Icon(
            Icons.person,
            size: 32,
            color: ColorsResource.primary,
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: centered
              ? CrossAxisAlignment.center
              : CrossAxisAlignment.start,
          children: const [
            Text(
              'Rahul Patel',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: ColorsResource.textDark,
              ),
            ),
            SizedBox(height: 3),
            Text(
              'Flutter Developer',
              style: TextStyle(
                color: ColorsResource.primary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class CandidateContact extends StatelessWidget {
  const CandidateContact({super.key});

  Widget item(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 7),
      child: Row(
        children: [
          Icon(
            icon,
            size: 14,
            color: ColorsResource.primary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 11,
                color: ColorsResource.textGrey,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        item(Icons.email_outlined, 'rahulpatel@gmail.com'),
        item(Icons.phone_outlined, '+91 98765 43210'),
        item(
          Icons.location_on_outlined,
          'Ahmedabad, Gujarat, India',
        ),
      ],
    );
  }
}

class CandidateCard extends StatelessWidget {
  final Widget child;

  const CandidateCard({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ColorsResource.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: ColorsResource.border,
        ),
        boxShadow: [
          BoxShadow(
            color: ColorsResource.shadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

class CandidateSection extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget child;

  const CandidateSection({
    super.key,
    required this.icon,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return CandidateCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: ColorsResource.primary,
                size: 19,
              ),
              const SizedBox(width: 9),
              Text(
                title.toUpperCase(),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: ColorsResource.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class CandidateSkills extends StatelessWidget {
  const CandidateSkills({super.key});

  @override
  Widget build(BuildContext context) {
    const skills = [
      'Flutter',
      'Dart',
      'Firebase',
      'Git',
      'REST API',
    ];

    return Wrap(
      spacing: 7,
      runSpacing: 7,
      children: skills.map((skill) {
        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: ColorsResource.primaryLight,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            skill,
            style: const TextStyle(
              color: ColorsResource.primary,
              fontSize: 10,
            ),
          ),
        );
      }).toList(),
    );
  }
}

class CandidateResume extends StatelessWidget {
  const CandidateResume({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ColorsResource.background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.picture_as_pdf,
            color: ColorsResource.red,
            size: 28,
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Rahul_Patel_Resume.pdf',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: ColorsResource.textDark,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  '1.2 MB',
                  style: TextStyle(
                    fontSize: 10,
                    color: ColorsResource.textGrey,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.download_outlined,
            size: 19,
            color: ColorsResource.textGrey,
          ),
        ],
      ),
    );
  }
}

class CandidatePrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final IconData? icon;

  const CandidatePrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 46,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(
          icon ?? Icons.check_circle_outline,
          size: 17,
        ),
        label: Text(text),
        style: ElevatedButton.styleFrom(
          backgroundColor: ColorsResource.primary,
          foregroundColor: ColorsResource.white,
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(9),
          ),
          textStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class CandidateOutlineButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;

  const CandidateOutlineButton({
    super.key,
    required this.text,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 46,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: ColorsResource.red,
          side: const BorderSide(
            color: ColorsResource.red,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(9),
          ),
          textStyle: const TextStyle(fontSize: 12),
        ),
        child: Text(text),
      ),
    );
  }
}

void openCandidatePage(BuildContext context, Widget page) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => page,
    ),
  );
}
