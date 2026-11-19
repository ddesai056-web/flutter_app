import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../routes.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final Color primaryPurple = const Color(0xFF674AEF);
  final AuthService _authService = AuthService();

  int currentStep = 1;
  bool isLoading = false;

  final TextEditingController emailController = TextEditingController();
  final TextEditingController newPassController = TextEditingController();
  final TextEditingController confirmPassController = TextEditingController();
  final List<TextEditingController> otpControllers = List.generate(
    6,
    (_) => TextEditingController(),
  );

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  String? _resetToken;

  @override
  void dispose() {
    emailController.dispose();
    newPassController.dispose();
    confirmPassController.dispose();
    for (var controller in otpControllers) controller.dispose();
    super.dispose();
  }

  Future<void> _handleStep1() async {
    if (formKey.currentState!.validate()) {
      setState(() => isLoading = true);
      try {
        await _authService.sendOtp(emailController.text.trim());
        if (mounted) {
          setState(() {
            currentStep = 2;
            isLoading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("OTP has been sent to your email")),
          );
        }
      } catch (e) {
        if (mounted) {
          setState(() => isLoading = false);
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(e.toString().replaceAll("Exception: ", ""))));
        }
      }
    }
  }

  Future<void> _handleStep2() async {
    bool allFilled = otpControllers.every((c) => c.text.isNotEmpty);
    if (!allFilled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter all 6 digits")),
      );
      return;
    }

    setState(() => isLoading = true);
    final otp = otpControllers.map((c) => c.text).join();
    try {
      final token = await _authService.verifyOtp(
        emailController.text.trim(),
        otp,
      );

      if (mounted) {
        setState(() {
          _resetToken = token;
          currentStep = 3;
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => isLoading = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString().replaceAll("Exception: ", ""))));
      }
    }
  }

  Future<void> _handleStep3() async {
    if (formKey.currentState!.validate()) {
      if (_resetToken == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Session expired. Please restart the OTP process.")),
        );
        setState(() => currentStep = 1);
        return;
      }
      setState(() => isLoading = true);
      try {
        await _authService.resetPassword(
          email: emailController.text.trim(),
          resetToken: _resetToken!,
          password: newPassController.text,
          passwordConfirmation: confirmPassController.text,
        );
        if (mounted) {
          setState(() => isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Password reset successfully! Please login.")),
          );
          Navigator.pushNamedAndRemoveUntil(
            context,
            AppRoutes.login,
            (route) => false,
          );
        }
      } catch (e) {
        if (mounted) {
          setState(() => isLoading = false);
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(e.toString().replaceAll("Exception: ", ""))));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            if (currentStep > 1)
              setState(() => currentStep = 1);
            else
              Navigator.pop(context);
          },
        ),
        title: const Text(
          "Forgot Password",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: Form(
        key: formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildProgressIndicator(),
              const SizedBox(height: 32),
              if (currentStep == 1) _buildStep1Email(),
              if (currentStep == 2) _buildStep2Otp(),
              if (currentStep == 3) _buildStep3Reset(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Row(
      children: [
        _buildProgressDot(1, "Email"),
        _buildProgressLine(1),
        _buildProgressDot(2, "OTP"),
        _buildProgressLine(2),
        _buildProgressDot(3, "Reset"),
      ],
    );
  }

  Widget _buildProgressDot(int step, String label) {
    final bool isActive = currentStep >= step;
    return Column(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: isActive ? primaryPurple : Colors.grey[300],
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              "$step",
              style: TextStyle(
                color: isActive ? Colors.white : Colors.grey[600],
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: isActive ? primaryPurple : Colors.grey[500],
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildProgressLine(int afterStep) {
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(bottom: 20),
        color: currentStep > afterStep ? primaryPurple : Colors.grey[300],
      ),
    );
  }

  Widget _buildStep1Email() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Enter your email",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          "We'll send a 6-digit code to reset your password.",
          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
        ),
        const SizedBox(height: 24),
        _buildLabel("Email Address"),
        _buildTextField(
          controller: emailController,
          hint: "you@example.com",
          icon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
          validator: (v) =>
              (v == null || !v.contains('@')) ? "Enter a valid email" : null,
        ),
        const SizedBox(height: 24),
        _buildPrimaryButton(
          text: "Send OTP",
          onPressed: isLoading ? null : _handleStep1,
        ),
      ],
    );
  }

  Widget _buildStep2Otp() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Enter the code",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          "We sent a 6-digit code to your email.",
          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(6, (index) {
            return SizedBox(
              width: 45,
              height: 55,
              child: TextFormField(
                controller: otpControllers[index],
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                maxLength: 1,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
                decoration: InputDecoration(
                  counterText: "",
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: primaryPurple, width: 2),
                  ),
                ),
                onChanged: (value) {
                  if (value.isNotEmpty && index < 5)
                    FocusScope.of(context).nextFocus();
                },
              ),
            );
          }),
        ),
        const SizedBox(height: 24),
        _buildPrimaryButton(
          text: "Verify OTP",
          onPressed: isLoading ? null : _handleStep2,
        ),
      ],
    );
  }

  Widget _buildStep3Reset() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Set a new password",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          "Create a new password for your account.",
          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
        ),
        const SizedBox(height: 24),
        _buildLabel("New Password"),
        _buildTextField(
          controller: newPassController,
          hint: "Enter new password",
          icon: Icons.lock_outline,
          isPassword: true,
          validator: (v) =>
              (v == null || v.length < 6) ? "Min 6 characters" : null,
        ),
        const SizedBox(height: 16),
        _buildLabel("Confirm Password"),
        _buildTextField(
          controller: confirmPassController,
          hint: "Re-enter new password",
          icon: Icons.lock_outline,
          isPassword: true,
          validator: (v) =>
              (v != newPassController.text) ? "Passwords do not match" : null,
        ),
        const SizedBox(height: 24),
        _buildPrimaryButton(text: "Reset Password", onPressed: _handleStep3),
      ],
    );
  }

  Widget _buildLabel(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8.0),
    child: Text(
      text,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
    ),
  );

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: Colors.grey[500], size: 20),
        filled: true,
        fillColor: Colors.grey[100],
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildPrimaryButton({required String text, VoidCallback? onPressed}) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryPurple,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: isLoading
            ? const CircularProgressIndicator(color: Colors.white)
            : Text(
                text,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
      ),
    );
  }
}
