import 'package:flutter/material.dart';
import '../models/onboarding_model.dart';
import '../services/onboarding_service.dart';
import '../widgets/onboarding_page.dart';
import '../widgets/dot_indicator.dart';
import '../data/onboarding_data.dart';
import '../routes.dart';

class OnboardingScreen extends StatefulWidget {
  final List<OnboardingModel>? pages; // ✅ Optional now

  const OnboardingScreen({super.key, this.pages});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  final OnboardingService _service = OnboardingService();

  List<OnboardingModel> _pages = [];
  bool _isLoading = true;
  int _currentIndex = 0;

  final Color primaryPurple = OnboardingData.primaryPurple;

  bool get _isLastPage =>
      _pages.isNotEmpty && _currentIndex == _pages.length - 1;

  @override
  void initState() {
    super.initState();
    if (widget.pages != null && widget.pages!.isNotEmpty) {
      _pages = widget.pages!;
      _isLoading = false;
    } else {
      _loadData();
    }
  }

  Future<void> _loadData() async {
    final pages = await _service.fetchOnboarding();
    if (!mounted) return;
    setState(() {
      _pages = pages;
      _isLoading = false;
    });
  }

  void _next() {
    if (_isLastPage) {
      Navigator.pushReplacementNamed(context, AppRoutes.login);
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
  }

  void _skip() => Navigator.pushReplacementNamed(context, AppRoutes.login);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: CircularProgressIndicator(color: primaryPurple)),
      );
    }

    if (_pages.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => Navigator.pushReplacementNamed(context, AppRoutes.login),
      );
      return const Scaffold(body: SizedBox.shrink());
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // ---- Top: Skip ----
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _skip,
                    child: Text(
                      'Skip',
                      style: TextStyle(color: Colors.grey[600], fontSize: 15),
                    ),
                  ),
                ],
              ),
            ),

            // ---- Middle: PageView ----
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _currentIndex = i),
                itemBuilder: (_, i) => OnboardingPage(data: _pages[i]),
              ),
            ),

            // ---- Bottom: Dots + Button ----
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  DotIndicator(
                    count: _pages.length,
                    currentIndex: _currentIndex,
                    activeColor: primaryPurple,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: _next,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryPurple,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        _isLastPage ? 'Get Started' : 'Next',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
