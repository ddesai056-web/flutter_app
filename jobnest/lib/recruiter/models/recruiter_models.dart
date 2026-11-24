
class RecruiterDashboardModel {
  final int totalJobs;
  final int activeJobs;
  final int closedJobs;
  final List<RecruiterApplicationModel> recentApplications;

  RecruiterDashboardModel({
    required this.totalJobs,
    required this.activeJobs,
    required this.closedJobs,
    required this.recentApplications,
  });

  factory RecruiterDashboardModel.fromJson(Map<String, dynamic> json) {
    final rawApps = json['recent_applications'];
    List<RecruiterApplicationModel> apps = [];

    if (rawApps is List) {
      apps = rawApps
          .map((e) => RecruiterApplicationModel.fromJson(
              Map<String, dynamic>.from(e)))
          .toList();
    }

    return RecruiterDashboardModel(
      totalJobs: json['total_jobs'] ?? 0,
      activeJobs: json['active_jobs'] ?? 0,
      closedJobs: json['closed_jobs'] ?? 0,
      recentApplications: apps,
    );
  }
}

class RecruiterJobModel {
  final int jobId;
  final String jobTitle;
  final String? location;
  final int? salaryMin;
  final int? salaryMax;
  final String? salaryCurrency;
  final String? salaryPeriod;
  final String jobStatus;
  final int applicationCount;
  final String? postedAt;
  final String? description;
  final List<String> skills;
  final int? categoryId;
  final String? jobType;
  final String? experienceRequired;
  final int vacancies;

  bool get isActive => jobStatus.toLowerCase() == 'active';

  RecruiterJobModel({
    required this.jobId,
    required this.jobTitle,
    this.location,
    this.salaryMin,
    this.salaryMax,
    this.salaryCurrency,
    this.salaryPeriod,
    required this.jobStatus,
    required this.applicationCount,
    this.postedAt,
    this.description,
    this.skills = const [],
    this.categoryId,
    this.jobType,
    this.experienceRequired,
    this.vacancies = 1,
  });

  String get salaryRange {
    if (salaryMin == null && salaryMax == null) {
      return 'Not Disclosed';
    }

    final cur = salaryCurrency ?? 'INR';

    if (salaryMin != null && salaryMax != null) {
      return '$cur ${salaryMin! ~/ 1000}k - '
          '${salaryMax! ~/ 1000}k / $salaryPeriod';
    }

    return '$cur ${(salaryMin ?? salaryMax)! ~/ 1000}k';
  }

  factory RecruiterJobModel.fromJson(Map<String, dynamic> json) {
    final rawSkills = json['skills'];
    List<String> parsedSkills = [];

    if (rawSkills is List) {
      parsedSkills = rawSkills.map((e) => e.toString()).toList();
    }

    return RecruiterJobModel(
      jobId: int.tryParse(json['job_id']?.toString() ?? '') ?? 0,
      jobTitle: json['job_title']?.toString() ?? '',
      location: json['location']?.toString(),

      salaryMin: json['salary_min'] != null
          ? (num.tryParse(json['salary_min'].toString())?.toInt())
          : null,

      salaryMax: json['salary_max'] != null
          ? (num.tryParse(json['salary_max'].toString())?.toInt())
          : null,

      salaryCurrency: json['salary_currency']?.toString() ?? 'INR',
      salaryPeriod: json['salary_period']?.toString() ?? 'yearly',
      jobStatus: json['job_status']?.toString() ?? 'active',

      applicationCount:
          int.tryParse(json['application_count']?.toString() ?? '') ?? 0,

      postedAt: json['posted_at']?.toString(),

      // IMPORTANT: Database column name is description
      description: json['description']?.toString() ??
          json['job_description']?.toString() ??
          '',

      skills: parsedSkills,

      categoryId: json['category_id'] != null
          ? int.tryParse(json['category_id'].toString())
          : null,

      jobType: json['job_type']?.toString(),
      experienceRequired: json['experience_required']?.toString(),

      vacancies:
          int.tryParse(json['vacancies']?.toString() ?? '') ?? 1,
    );
  }
}

class RecruiterApplicationModel {
  final int applicationId;
  final String applicationStatus;
  final String appliedAt;
  final int candidateUserId;
  final String candidateName;
  final String? candidateEmail;
  final String? candidatePhone;
  final String? candidateLocation;
  final String? candidateHeadline;
  final String? candidatePhotoUrl;
  final String? highestEducation;
  final String? experienceSummary;
  final List<String> skills;
  final int jobId;
  final String jobTitle;
  final String? jobType;
  final String? jobLocation;
  final int? resumeId;
  final String? resumeFileName;
  final String? coverLetter;
  final Map<String, dynamic>? latestInterview;

  RecruiterApplicationModel({
    required this.applicationId,
    required this.applicationStatus,
    required this.appliedAt,
    required this.candidateUserId,
    required this.candidateName,
    this.candidateEmail,
    this.candidatePhone,
    this.candidateLocation,
    this.candidateHeadline,
    this.candidatePhotoUrl,
    this.highestEducation,
    this.experienceSummary,
    this.skills = const [],
    required this.jobId,
    required this.jobTitle,
    this.jobType,
    this.jobLocation,
    this.resumeId,
    this.resumeFileName,
    this.coverLetter,
    this.latestInterview,
  });

  factory RecruiterApplicationModel.fromJson(
      Map<String, dynamic> json) {
    final cand = json['candidate'] is Map
        ? Map<String, dynamic>.from(json['candidate'])
        : null;

    final job = json['job'] is Map
        ? Map<String, dynamic>.from(json['job'])
        : null;

    final resume = json['resume'] is Map
        ? Map<String, dynamic>.from(json['resume'])
        : null;

    final itv = json['latest_interview'] is Map
        ? Map<String, dynamic>.from(json['latest_interview'])
        : null;

    final rawSkills = cand?['skills'];
    List<String> parsedSkills = [];

    if (rawSkills is List) {
      parsedSkills = rawSkills.map((e) => e.toString()).toList();
    }

    return RecruiterApplicationModel(
      applicationId:
          int.tryParse(json['application_id']?.toString() ?? '') ?? 0,
      applicationStatus:
          json['application_status']?.toString() ?? 'new',
      appliedAt: json['applied_at']?.toString() ?? '',
      candidateUserId:
          int.tryParse(cand?['user_id']?.toString() ?? '') ?? 0,
      candidateName: cand?['full_name']?.toString() ?? 'Candidate',
      candidateEmail: cand?['email']?.toString(),
      candidatePhone: cand?['phone']?.toString(),
      candidateLocation: cand?['location']?.toString(),
      candidateHeadline: cand?['headline']?.toString(),
      candidatePhotoUrl: cand?['profile_photo_url']?.toString(),
      highestEducation: cand?['highest_education']?.toString(),
      experienceSummary: cand?['experience_summary']?.toString(),
      skills: parsedSkills,
      jobId: int.tryParse(job?['job_id']?.toString() ?? '') ?? 0,
      jobTitle: job?['job_title']?.toString() ?? '',
      jobType: job?['job_type']?.toString(),
      jobLocation: job?['location']?.toString(),
      resumeId: int.tryParse(resume?['resume_id']?.toString() ?? ''),
      resumeFileName: resume?['file_name']?.toString(),
      coverLetter: json['cover_letter']?.toString(),
      latestInterview: itv,
    );
  }
}

class InterviewModel {
  final int interviewId;
  final int applicationId;
  final String interviewDate;
  final String interviewTime;
  final String interviewPlatform;
  final String? meetingLinkOrLocation;
  final String interviewStatus;
  final String? interviewerNotes;
  final String? candidateName;
  final String? jobTitle;

  InterviewModel({
    required this.interviewId,
    required this.applicationId,
    required this.interviewDate,
    required this.interviewTime,
    required this.interviewPlatform,
    this.meetingLinkOrLocation,
    required this.interviewStatus,
    this.interviewerNotes,
    this.candidateName,
    this.jobTitle,
  });

  factory InterviewModel.fromJson(Map<String, dynamic> json) {
    final job = json['job'] is Map
        ? Map<String, dynamic>.from(json['job'])
        : null;

    return InterviewModel(
      interviewId:
          int.tryParse(json['interview_id']?.toString() ?? '') ?? 0,
      applicationId:
          int.tryParse(json['application_id']?.toString() ?? '') ?? 0,
      interviewDate: json['interview_date']?.toString() ?? '',
      interviewTime: json['interview_time']?.toString() ?? '',
      interviewPlatform:
          json['interview_platform']?.toString() ?? 'online',
      meetingLinkOrLocation:
          json['meeting_link_or_location']?.toString(),
      interviewStatus:
          json['interview_status']?.toString() ?? 'scheduled',
      interviewerNotes: json['interviewer_notes']?.toString(),
      candidateName: json['candidate_name']?.toString(),
      jobTitle: job?['job_title']?.toString() ??
          json['job_title']?.toString(),
    );
  }
}

class CompanyModel {
  final int companyId;
  final String companyName;
  final String? industry;
  final String? website;
  final String? companyEmail;
  final String? companyPhone;
  final String? city;
  final String? fullAddress;
  final String? description;
  final String? companySize;
  final int? foundedYear;
  final String? logoUrl;
  final String approvalStatus;
  final String companyStatus;

  CompanyModel({
    required this.companyId,
    required this.companyName,
    this.industry,
    this.website,
    this.companyEmail,
    this.companyPhone,
    this.city,
    this.fullAddress,
    this.description,
    this.companySize,
    this.foundedYear,
    this.logoUrl,
    this.approvalStatus = 'pending',
    this.companyStatus = 'active',
  });

  factory CompanyModel.fromJson(Map<String, dynamic> json) {
    return CompanyModel(
      companyId:
          int.tryParse(json['company_id']?.toString() ?? '') ?? 0,
      companyName: json['company_name']?.toString() ?? '',
      industry: json['industry']?.toString(),
      website: json['website']?.toString(),
      companyEmail: json['company_email']?.toString(),
      companyPhone: json['company_phone']?.toString(),
      city: json['city']?.toString(),
      fullAddress: json['full_address']?.toString(),
      description: json['description']?.toString(),
      companySize: json['company_size']?.toString(),
      foundedYear: int.tryParse(json['founded_year']?.toString() ?? ''),
      logoUrl: json['logo_url']?.toString(),
      approvalStatus: json['approval_status']?.toString() ?? 'pending',
      companyStatus: json['company_status']?.toString() ?? 'active',
    );
  }
}
