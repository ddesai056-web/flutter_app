import 'package:flutter/material.dart';
import 'resources/textplaceholder.dart';
import 'resources/colorsresource.dart';

class RecruiterBottomNav extends StatelessWidget {

  final int currentIndex;
  final Function(int) onItemSelected;

  const RecruiterBottomNav({
    super.key,
    required this.currentIndex,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onItemSelected,
      type: BottomNavigationBarType.fixed,

      selectedItemColor: ColorsResource.primary,
      unselectedItemColor: ColorsResource.textLight,

      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.dashboard_outlined),
          label: TextPlaceholder.dashboard,
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.business_center_outlined),
          label: TextPlaceholder.jobs,
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.people_outline),
          label: TextPlaceholder.applications,
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          label: TextPlaceholder.profile,
        ),
      ],
    );
  }
}