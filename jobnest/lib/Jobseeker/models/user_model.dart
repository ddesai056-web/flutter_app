class UserModel {
  final int userId;
  final String role;
  final String firstName;
  final String lastName;
  final String fullName;
  final String email;
  final String? phone;
  final String? gender;
  final String? profileImageUrl;
  final String? location;
  final String? accountStatus;

  // Seeker Specific Profile Details
  final String? headline;
  final String? aboutMe;
  final String? currentJobTitle;
  final String? desiredJobTitle;
  final String? experienceLevel;
  final double? totalExperienceYears;
  final String? preferredLocation;

  // Recruiter Specific Company Details
  final String? companyName;
  final String? designation;
  final String? department;

  UserModel({
    required this.userId,
    required this.role,
    this.firstName = '',
    this.lastName = '',
    required this.fullName,
    required this.email,
    this.phone,
    this.gender,
    this.profileImageUrl,
    this.location,
    this.accountStatus = 'active',
    this.headline,
    this.aboutMe,
    this.currentJobTitle,
    this.desiredJobTitle,
    this.experienceLevel,
    this.totalExperienceYears,
    this.preferredLocation,
    this.companyName,
    this.designation,
    this.department,
  });

  // Backward compatibility getters
  bool get isActive => accountStatus == 'active';
  String? get currentRole => currentJobTitle ?? headline;
  int? get experienceYears => totalExperienceYears?.toInt();
  String? get skills => null;
  int? get expectedSalary => null;
  String? get resumeFileName => null;
  String? get resumeFilePath => null;
  String? get university => null;
  String? get highestDegree => null;
  int? get passingYear => null;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    // Check nested profile if available
    final profile = json['profile'] is Map ? json['profile'] as Map<String, dynamic> : null;
    final recruiter = json['recruiter'] is Map ? json['recruiter'] as Map<String, dynamic> : null;
    final company = json['company'] is Map ? json['company'] as Map<String, dynamic> : null;

    final first = json['first_name'] ?? recruiter?['first_name'] ?? '';
    final last = json['last_name'] ?? recruiter?['last_name'] ?? '';
    final full = json['full_name'] ?? recruiter?['full_name'] ?? json['FullName'] ?? '$first $last'.trim();

    return UserModel(
      userId: json['user_id'] ?? recruiter?['user_id'] ?? json['UserId'] ?? 0,
      role: (json['role'] ?? recruiter?['role'] ?? json['Role'] ?? 'job_seeker').toString().toLowerCase(),
      firstName: first,
      lastName: last,
      fullName: full.isEmpty ? 'User' : full,
      email: json['email'] ?? recruiter?['email'] ?? json['Email'] ?? '',
      phone: json['phone'] ?? recruiter?['phone'] ?? json['Phone'],
      gender: json['gender'] ?? recruiter?['gender'] ?? json['Gender'],
      profileImageUrl: json['profile_photo_url'] ?? recruiter?['profile_photo_url'] ?? json['ProfileImageUrl'],
      location: json['location'] ?? json['Location'],
      accountStatus: json['account_status'] ?? 'active',
      headline: profile?['headline'] ?? json['headline'],
      aboutMe: profile?['about_me'] ?? json['about_me'],
      currentJobTitle: profile?['current_job_title'] ?? json['current_job_title'],
      desiredJobTitle: profile?['desired_job_title'] ?? json['desired_job_title'],
      experienceLevel: profile?['experience_level'] ?? json['experience_level'],
      totalExperienceYears: (profile?['total_experience_years'] ?? json['total_experience_years']) is num
          ? (profile?['total_experience_years'] ?? json['total_experience_years']).toDouble()
          : null,
      preferredLocation: profile?['preferred_location'] ?? json['preferred_location'],
      companyName: company?['company_name'] ?? json['company_name'],
      designation: recruiter?['designation'] ?? json['designation'],
      department: recruiter?['department'] ?? json['department'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'role': role,
      'first_name': firstName,
      'last_name': lastName,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'gender': gender,
      'profile_photo_url': profileImageUrl,
      'location': location,
      'account_status': accountStatus,
    };
  }
}
