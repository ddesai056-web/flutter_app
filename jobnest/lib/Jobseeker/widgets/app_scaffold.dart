import 'package:flutter/material.dart';
import 'app_bottom_nav_bar.dart';

class AppScaffold extends StatelessWidget {
  final Widget child;
  final int currentTab;

  const AppScaffold({super.key, required this.child, this.currentTab = 0});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      body: child,
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: currentTab,
        onTap: (index) {
          Navigator.popUntil(context, (route) => route.isFirst);
        },
      ),
    );
  }
}
