import 'dart:io';
import '../../core/api_client.dart';
import '../../core/auth_manager.dart';
import '../models/user_model.dart';

class AuthService {
  final ApiClient _api = ApiClient.instance;

  /// Login with email and password
  Future<UserModel> login(String email, String password) async {
    final response = await _api.post('/auth/login', body: {
      'email': email.trim(),
      'password': password,
      'device_name': 'Flutter Mobile',
    });

    final data = response['data'] as Map<String, dynamic>;
    final token = data['token'] as String;
    final userMap = data['user'] as Map<String, dynamic>;

    await AuthManager.instance.saveSession(token, userMap);

    return UserModel.fromJson(userMap);
  }

  /// Register Job Seeker
  Future<UserModel> registerJobSeeker({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
    required bool termsAccepted,
  }) async {
    final response = await _api.post('/auth/register/job-seeker', body: {
      'first_name': firstName.trim(),
      'last_name': lastName.trim(),
      'email': email.trim(),
      'phone': phone.trim(),
      'password': password,
      'password_confirmation': passwordConfirmation,
      'terms_accepted': termsAccepted,
    });

    final data = response['data'] as Map<String, dynamic>;
    final token = data['token'] as String;
    final userMap = data['user'] as Map<String, dynamic>;

    await AuthManager.instance.saveSession(token, userMap);

    return UserModel.fromJson(userMap);
  }

  /// Register Recruiter & Company
  Future<UserModel> registerRecruiter({
    required String recruiterName,
    required String recruiterEmail,
    required String recruiterPhone,
    String? gender,
    required String password,
    required String passwordConfirmation,
    required bool termsAccepted,
    required String companyName,
    String? industry,
    String? website,
    String? companyDescription,
    String? companyEmail,
    String? companyPhone,
    String? city,
    String? fullAddress,
    File? companyLogo,
  }) async {
    final fields = <String, String>{
      'recruiter_name': recruiterName.trim(),
      'recruiter_email': recruiterEmail.trim(),
      'recruiter_phone': recruiterPhone.trim(),
      if (gender != null) 'gender': gender,
      'password': password,
      'password_confirmation': passwordConfirmation,
      'terms_accepted': termsAccepted ? '1' : '0',
      'company_name': companyName.trim(),
      if (industry != null) 'industry': industry.trim(),
      if (website != null) 'website': website.trim(),
      if (companyDescription != null) 'company_description': companyDescription.trim(),
      if (companyEmail != null) 'company_email': companyEmail.trim(),
      if (companyPhone != null) 'company_phone': companyPhone.trim(),
      if (city != null) 'city': city.trim(),
      if (fullAddress != null) 'full_address': fullAddress.trim(),
    };

    final files = <String, File>{};
    if (companyLogo != null) {
      files['company_logo'] = companyLogo;
    }

    final response = await _api.multipart(
      '/auth/register/recruiter',
      fields: fields,
      files: files,
    );

    final data = response['data'] as Map<String, dynamic>;
    final token = data['token'] as String;
    final userMap = data['user'] as Map<String, dynamic>;
    if (data['company'] is Map) {
      userMap['company'] = data['company'];
    }

    await AuthManager.instance.saveSession(token, userMap);

    return UserModel.fromJson(userMap);
  }

  /// Logout current session
  Future<void> logout() async {
    try {
      await _api.post('/auth/logout');
    } catch (_) {}
    await AuthManager.instance.clearSession();
  }

  /// Logout all devices
  Future<void> logoutAll() async {
    try {
      await _api.post('/auth/logout-all');
    } catch (_) {}
    await AuthManager.instance.clearSession();
  }

  /// Send password-reset OTP
  Future<Map<String, dynamic>> sendOtp(String email) async {
    final response = await _api.post('/auth/forgot-password/send-otp', body: {
      'email': email.trim(),
    });
    return response['data'] as Map<String, dynamic>;
  }

  /// Verify password-reset OTP
  Future<String> verifyOtp(String email, String otp) async {
    final response = await _api.post('/auth/forgot-password/verify-otp', body: {
      'email': email.trim(),
      'otp': otp.trim(),
    });
    final data = response['data'] as Map<String, dynamic>;
    return data['reset_token'] as String;
  }

  /// Reset password with token
  Future<void> resetPassword({
    required String email,
    required String resetToken,
    required String password,
    required String passwordConfirmation,
  }) async {
    await _api.post('/auth/forgot-password/reset', body: {
      'email': email.trim(),
      'reset_token': resetToken,
      'password': password,
      'password_confirmation': passwordConfirmation,
    });
  }

  /// Get current user summary
  Future<UserModel> getMe() async {
    final response = await _api.get('/me');
    final userMap = response['data'] as Map<String, dynamic>;
    await AuthManager.instance.updateUser(userMap);
    return UserModel.fromJson(userMap);
  }

  /// Update basic account info
  Future<UserModel> updateMe(Map<String, dynamic> data) async {
    final response = await _api.put('/me', body: data);
    final userMap = response['data'] as Map<String, dynamic>;
    await AuthManager.instance.updateUser(userMap);
    return UserModel.fromJson(userMap);
  }

  /// Upload profile photo
  Future<String> uploadProfilePhoto(File file) async {
    final response = await _api.multipart('/me/profile-photo', files: {
      'profile_photo': file,
    });
    final data = response['data'] as Map<String, dynamic>;
    final photoUrl = data['profile_photo_url'] ?? '';
    await AuthManager.instance.updateUser({'profile_photo_url': photoUrl});
    return photoUrl;
  }

  /// Upload profile photo from bytes (cross-platform / Web / Mobile)
  Future<String> uploadProfilePhotoBytes(List<int> bytes, String filename) async {
    final response = await _api.multipartBytes(
      '/me/profile-photo',
      fileField: 'profile_photo',
      bytes: bytes,
      filename: filename,
    );
    final data = response['data'] as Map<String, dynamic>;
    final photoUrl = data['profile_photo_url'] ?? '';
    await AuthManager.instance.updateUser({'profile_photo_url': photoUrl});
    return photoUrl;
  }

  /// Change password for authenticated user
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final response = await _api.put('/me/change-password', body: {
      'current_password': currentPassword,
      'new_password': newPassword,
      'confirm_password': confirmPassword,
    });
    return response['success'] == true;
  }

  /// Delete profile photo
  Future<void> deleteProfilePhoto() async {
    await _api.delete('/me/profile-photo');
    await AuthManager.instance.updateUser({'profile_photo_url': null});
  }
}
