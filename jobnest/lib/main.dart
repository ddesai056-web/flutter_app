import 'package:flutter/material.dart';
import 'Jobseeker/routes.dart';
import 'core/auth_manager.dart';

void main() async {
  
  WidgetsFlutterBinding.ensureInitialized();
  await AuthManager.instance.init();
  runApp(const JobNestApp());
}

class JobNestApp extends StatelessWidget {
  const JobNestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JobNest',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF674AEF),
        scaffoldBackgroundColor: const Color(0xFFF9FAFB),
      ),
      initialRoute: AppRoutes.splash,
      routes: AppRoutes.routes,
    );
  }
}
