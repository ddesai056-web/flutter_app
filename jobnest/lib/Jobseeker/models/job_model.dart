class JobModel {
  final int jobId;
  final int categoryId;
  final int companyId;
  final int? postedByUserId;
  final String jobTitle;
  final String? jobDescription;
  final String? descriptionExcerpt;
  final String? location;
  final int? salaryMin;
  final int? salaryMax;
  final String? salaryCurrency;
  final String? salaryPeriod;
  final String? jobType;
  final String? experienceRequired;
  final int vacancies;
  final bool isFeatured;
  final String jobStatus;
  final String? postedDate;
  final String? expiryDate;

  // Joined fields
  final String? companyName;
  final String? companyLogo;
  final String? categoryName;
  final String? industry;
  final List<String> skills;
  final bool isSaved;
  final bool hasApplied;

  JobModel({
    required this.jobId,
    this.categoryId = 0,
    this.companyId = 0,
    this.postedByUserId,
    required this.jobTitle,
    this.jobDescription,
    this.descriptionExcerpt,
    this.location,
    this.salaryMin,
    this.salaryMax,
    this.salaryCurrency,
    this.salaryPeriod,
    this.jobType,
    this.experienceRequired,
    this.vacancies = 1,
    required this.isFeatured,
    this.jobStatus = 'active',
    this.postedDate,
    this.expiryDate,
    this.companyName,
    this.companyLogo,
    this.categoryName,
    this.industry,
    this.skills = const [],
    this.isSaved = false,
    this.hasApplied = false,
  });

  bool get isActive => jobStatus == 'active';
  bool get isApproved => true;
  String? get updatedDate => null;

  String get salaryRange {
    if (salaryMin == null && salaryMax == null) return '₹ Not Disclosed';
    final cur = salaryCurrency ?? '₹';
    if (salaryMin != null && salaryMax != null) {
      return '$cur ${salaryMin! ~/ 1000}k - ${salaryMax! ~/ 1000}k / $salaryPeriod';
    }
    return '$cur ${(salaryMin ?? salaryMax)! ~/ 1000}k';
  }

  factory JobModel.fromJson(Map<String, dynamic> json) {
    // Nested company object
    final companyObj = json['company'] is Map ? json['company'] as Map<String, dynamic> : null;
    final categoryObj = json['category'] is Map ? json['category'] as Map<String, dynamic> : null;

    final rawSkills = json['skills'];
    List<String> parsedSkills = [];
    if (rawSkills is List) {
      parsedSkills = rawSkills.map((e) => e.toString()).toList();
    }

    return JobModel(
      jobId: json['job_id'] ?? json['JobId'] ?? 0,
      categoryId: json['category_id'] ?? categoryObj?['category_id'] ?? json['CategoryId'] ?? 0,
      companyId: json['company_id'] ?? companyObj?['company_id'] ?? json['CompanyId'] ?? 0,
      postedByUserId: json['posted_by_user_id'] ?? json['PostedByUserId'],
      jobTitle: json['job_title'] ?? json['JobTitle'] ?? '',
      jobDescription: json['description'] ?? json['job_description'] ?? json['JobDescription'],
      descriptionExcerpt: json['description_excerpt'],
      location: json['location'] ?? json['Location'],
      salaryMin: (json['salary_min'] ?? json['SalaryMin']) is num ? (json['salary_min'] ?? json['SalaryMin']).toInt() : null,
      salaryMax: (json['salary_max'] ?? json['SalaryMax']) is num ? (json['salary_max'] ?? json['SalaryMax']).toInt() : null,
      salaryCurrency: json['salary_currency'] ?? json['SalaryCurrency'] ?? 'INR',
      salaryPeriod: json['salary_period'] ?? json['SalaryPeriod'] ?? 'yearly',
      jobType: json['job_type'] ?? json['JobType'],
      experienceRequired: json['experience_required'] ?? json['ExperienceRequired'],
      vacancies: json['vacancies'] ?? json['Vacancies'] ?? 1,
      isFeatured: json['is_featured'] ?? json['IsFeatured'] ?? false,
      jobStatus: json['job_status'] ?? (json['IsActive'] == true ? 'active' : 'active'),
      postedDate: json['posted_at'] ?? json['PostedDate'],
      expiryDate: json['expires_at'] ?? json['ExpiryDate'],
      companyName: companyObj?['company_name'] ?? json['company_name'] ?? json['CompanyName'],
      companyLogo: companyObj?['logo_url'] ?? json['company_logo'] ?? json['CompanyLogo'],
      categoryName: categoryObj?['category_name'] ?? json['category_name'] ?? json['CategoryName'],
      industry: companyObj?['industry'] ?? json['industry'] ?? json['Industry'],
      skills: parsedSkills,
      isSaved: json['is_saved'] ?? false,
      hasApplied: json['has_applied'] ?? false,
    );
  }

  JobModel copyWith({bool? isSaved, bool? hasApplied}) {
    return JobModel(
      jobId: jobId,
      categoryId: categoryId,
      companyId: companyId,
      postedByUserId: postedByUserId,
      jobTitle: jobTitle,
      jobDescription: jobDescription,
      descriptionExcerpt: descriptionExcerpt,
      location: location,
      salaryMin: salaryMin,
      salaryMax: salaryMax,
      salaryCurrency: salaryCurrency,
      salaryPeriod: salaryPeriod,
      jobType: jobType,
      experienceRequired: experienceRequired,
      vacancies: vacancies,
      isFeatured: isFeatured,
      jobStatus: jobStatus,
      postedDate: postedDate,
      expiryDate: expiryDate,
      companyName: companyName,
      companyLogo: companyLogo,
      categoryName: categoryName,
      industry: industry,
      skills: skills,
      isSaved: isSaved ?? this.isSaved,
      hasApplied: hasApplied ?? this.hasApplied,
    );
  }
}
