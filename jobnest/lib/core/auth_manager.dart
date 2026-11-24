import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../Jobseeker/models/user_model.dart';

class AuthManager {
  static final AuthManager instance = AuthManager._internal();
  AuthManager._internal();

  static const String _keyToken = 'auth_token';
  static const String _keyUser = 'auth_user';
  static const String _legacyKeyUser = 'user';

  String? _token;
  Map<String, dynamic>? _user;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(_keyToken);
    final userJson = prefs.getString(_keyUser) ?? prefs.getString(_legacyKeyUser);
    if (userJson != null) {
      try {
        _user = jsonDecode(userJson);
      } catch (_) {
        _user = null;
      }
    }
  }

  bool get isLoggedIn => _token != null && _token!.isNotEmpty;

  String? get token => _token;

  Map<String, dynamic>? get user => _user;

  UserModel? get userModel => _user != null ? UserModel.fromJson(_user!) : null;

  String get role => (_user?['role'] ?? _user?['Role'] ?? 'job_seeker').toString().toLowerCase();

  bool get isJobSeeker => role == 'job_seeker';
  bool get isRecruiter => role == 'recruiter';
  bool get isAdmin => role == 'admin';

  int get userId => _user?['user_id'] ?? _user?['UserId'] ?? 0;
  String get fullName => _user?['full_name'] ?? _user?['FullName'] ?? '';
  String get email => _user?['email'] ?? _user?['Email'] ?? '';

  Future<void> saveSession(String token, Map<String, dynamic> user) async {
    _token = token;
    _user = user;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyToken, token);
    final userJson = jsonEncode(user);
    await prefs.setString(_keyUser, userJson);
    await prefs.setString(_legacyKeyUser, userJson);
  }

  Future<void> updateUser(Map<String, dynamic> user) async {
    _user = {...?_user, ...user};
    final prefs = await SharedPreferences.getInstance();
    final userJson = jsonEncode(_user);
    await prefs.setString(_keyUser, userJson);
    await prefs.setString(_legacyKeyUser, userJson);
  }

  Future<void> clearSession() async {
    _token = null;
    _user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyToken);
    await prefs.remove(_keyUser);
    await prefs.remove(_legacyKeyUser);
  }
}
