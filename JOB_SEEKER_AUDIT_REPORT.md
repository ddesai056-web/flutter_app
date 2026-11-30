# JobNest - Job Seeker Module Comprehensive Audit Report

**Generated on:** 30 November 2026  
**Scope:** Complete Job Seeker Module (Flutter Frontend, Laravel Backend API, MySQL Database, and Authentication/Session Flow)  
**Project Path:** `D:\laragon\www\combine_flutter\jobnest`  
**Backend Path:** `D:\laragon\www\combine_flutter\Flutter_Website`  
**Database:** MySQL (`job_nest_database` on port 3306)

---

## Executive Summary

The Job Seeker module in JobNest is **approximately 82% complete**. The core architecture is solidly implemented:
- **Authentication & Security:** Sanctum token authentication, OTP password reset, secure password hashing, and role-based guards are fully functional.
- **Job Discovery & Feed:** Dynamic dashboard, category filtering, search, recent/featured jobs, and job details are 100% connected to live MySQL data.
- **Applications & Saved Jobs:** Applying with resume & cover letter, listing applied jobs, viewing application details, and saving/removing bookmarks are connected to live APIs.
- **Profile Sub-sections:** Work Experience, Projects, and Certifications have full CRUD connected to the database.

However, several critical gaps and partial implementations prevent the Job Seeker module from being 100% dynamic:
1. **Resume Upload:** `_pickAndUploadResume()` in `manage_resumes_screen.dart` is a dummy simulation with a SnackBar; it does not pick a real PDF/DOCX file from device storage or upload it to `/api/v1/seeker/resumes`.
2. **Missing Education Management Screen:** While the database table `seeker_educations` and Laravel controller `EducationController` (with full CRUD) exist, Flutter only displays education on the profile screen with no way to add, edit, or delete degrees.
3. **Missing "My Interviews" Screen:** While `/api/v1/my-interviews` exists and upcoming interviews are counted on the home screen, there is no UI screen to view scheduled interview dates, times, and meeting links.
4. **Edit Profile Inconsistencies:** In `edit_profile_screen.dart`, skills and location entered by the user are not submitted to the backend API.
5. **Missing Logout & Profile Photo Upload:** The Job Seeker profile has no logout button or image picker for profile photo changes.

---

## 1. Feature-by-Feature Status Matrix

| Feature / Screen | Flutter File Path | Connected Laravel API | Database Tables | Status | Notes / Identified Gaps |
|---|---|---|---|---|---|
| **Splash & Session Check** | `lib/Jobseeker/screens/splash_screen.dart` | Local token check | `personal_access_tokens` | **Completed** | Validates session & redirects by role. |
| **Onboarding Walkthrough** | `lib/Jobseeker/screens/onboarding_screen.dart` | None (Static) | None | **Completed** | Clean carousel UI. |
| **Role Selection** | `lib/Jobseeker/screens/role_selection_screen.dart` | None | None | **Completed** | Routes to Login or Register. |
| **Job Seeker Login** | `lib/Jobseeker/screens/login_screen.dart` | `POST /api/v1/auth/login` | `users`, `personal_access_tokens` | **Completed** | Full Sanctum authentication. |
| **Job Seeker Registration** | `lib/Jobseeker/screens/registration_screen.dart` | `POST /api/v1/auth/register/job-seeker` | `users`, `seeker_profiles` | **Completed** | Validates inputs, creates user & profile. |
| **Forgot Password & OTP** | `lib/Jobseeker/screens/forgot_password_screen.dart` | `POST /api/v1/auth/forgot-password/*` | `users`, `password_reset_otps` | **Completed** | 3-step flow (Send OTP -> Verify -> Reset). |
| **Change Password** | `lib/Jobseeker/screens/change_password_screen.dart` | `PUT /api/v1/me/change-password` | `users` | **Completed** | Validates current password and updates hash. |
| **Home Dashboard** | `lib/Jobseeker/screens/home_screen.dart` | `GET /api/v1/seeker/dashboard` | `jobs`, `job_categories`, `applications`, `interviews`, `saved_jobs` | **Completed** | Real-time stats, categories, featured/recent jobs. |
| **All Jobs List** | `lib/Jobseeker/screens/all_jobs_screen.dart` | `GET /api/v1/jobs` | `jobs`, `companies` | **Completed** | Paginated live job listings. |
| **Category Jobs** | `lib/Jobseeker/screens/category_jobs_screen.dart` | `GET /api/v1/jobs?category_id=X` | `jobs`, `job_categories`, `companies` | **Completed** | Filters jobs by category dynamically. |
| **Search Jobs** | `lib/Jobseeker/screens/search_screen.dart` | `GET /api/v1/jobs?search=X` | `jobs`, `companies` | **Completed** | Live search by job title, company, or keywords. |
| **Job Details** | `lib/Jobseeker/screens/job_details_screen.dart` | `GET /api/v1/jobs/{id}` | `jobs`, `companies`, `job_categories`, `saved_jobs` | **Completed** | Shows full job specs, toggle save bookmark. |
| **Save / Bookmark Jobs** | `lib/Jobseeker/screens/saved_screen.dart` | `GET/POST/DELETE /api/v1/jobs/{id}/save` | `saved_jobs`, `jobs` | **Completed** | Real-time toggle, persistence, remove confirmation. |
| **Job Application Form** | `lib/Jobseeker/screens/application_form_screen.dart` | `POST /api/v1/jobs/{id}/apply` | `applications`, `resumes`, `application_status_history` | **Completed** | Allows selecting uploaded resume, cover letter, submits to DB. |
| **Applied Jobs List** | `lib/Jobseeker/applied_job_list.dart` | `GET /api/v1/my-applications` | `applications`, `jobs`, `companies` | **Completed** | Lists submitted applications with color-coded status badges. |
| **Application Details** | `lib/Jobseeker/screens/application_details_screen.dart` | `GET /api/v1/my-applications/{id}`<br>`POST /my-applications/{id}/withdraw` | `applications`, `jobs`, `resumes` | **Completed** | Detailed status view, resume info, withdraw button. |
| **Job Seeker Profile** | `lib/Jobseeker/screens/profile_screen.dart` | `GET /api/v1/seeker/profile` | `users`, `seeker_profiles`, `seeker_educations`, `seeker_work_experiences`, `skills`, `resumes` | **Partially Completed** | Displays profile, but has **no Logout**, **no Change Password shortcut**, and **no photo upload**. |
| **Edit Profile Info** | `lib/Jobseeker/screens/edit_profile_screen.dart` | `PUT /api/v1/me`<br>`PUT /api/v1/seeker/profile` | `users`, `seeker_profiles` | **Partially Completed** | Saves name and headline, but **does not save skills or location** to API. |
| **Manage Resumes** | `lib/Jobseeker/screens/manage_resumes_screen.dart` | `GET /api/v1/seeker/resumes`<br>`PATCH /resumes/{id}/primary`<br>`DELETE /resumes/{id}` | `resumes` | **Partially Completed** | View, set primary, and delete work, but **File Upload is a mock simulation**. |
| **Work Experience CRUD** | `lib/Jobseeker/screens/work_experience_screen.dart`<br>`lib/Jobseeker/add_experience_sheet.dart` | `GET/POST/DELETE /api/v1/seeker/experiences` | `seeker_work_experiences` | **Completed** | Full dynamic CRUD with live database. |
| **Certificates CRUD** | `lib/Jobseeker/screens/certificates_screen.dart`<br>`lib/Jobseeker/add_certificate_sheet.dart` | `GET/POST/DELETE /api/v1/seeker/certifications` | `seeker_certifications` | **Completed** | Full dynamic CRUD with live database. |
| **Projects CRUD** | `lib/Jobseeker/screens/projects_screen.dart`<br>`lib/Jobseeker/add_project_sheet.dart` | `GET/POST/DELETE /api/v1/seeker/projects` | `seeker_projects` | **Completed** | Full dynamic CRUD with live database. |
| **Education Management** | *Missing Screen* | `GET/POST/PUT/DELETE /api/v1/seeker/educations` | `seeker_educations` | **Not Implemented** | Backend API & Service exist, but no screen exists to add or edit educations. |
| **My Interviews Screen** | *Missing Screen* | `GET /api/v1/my-interviews` | `interviews`, `applications`, `jobs` | **Not Implemented** | Backend API exists, home dashboard counts interviews, but no screen to view them. |
| **Profile Photo Upload** | *Missing Action* | `POST/DELETE /api/v1/me/profile-photo` | `users` | **Not Implemented** | Backend API exists, but UI has no image picker. |

---

## 2. Detailed Findings & Gap Analysis

### Gap 1: Resume File Upload is Simulated (High Priority)
- **Location:** `lib/Jobseeker/screens/manage_resumes_screen.dart` (lines 45-49)
- **Current Code:**
  ```dart
  Future<void> _pickAndUploadResume() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('File selection simulation: Uploading primary sample resume...')),
    );
  }
  ```
- **Issue:** The user cannot upload their real resume (PDF or DOCX). It only shows a mock SnackBar.
- **Backend Readiness:** The backend endpoint `POST /api/v1/seeker/resumes` (`ResumeController@store`) is fully implemented and validates PDF/DOC/DOCX files up to 10MB, saves them in `storage/app/public/resumes`, and inserts a record into the `resumes` database table.
- **Required Fix:** Use `file_picker` package to pick `.pdf`, `.doc`, `.docx` files from the device and invoke `_profileService.uploadResume(file, isPrimary: true)`.

---

### Gap 2: Missing Education Management UI (High Priority)
- **Issue:** The user's education history is fetched and shown on `profile_screen.dart`, but unlike Work Experience, Certificates, and Projects, there is **no screen or sheet to add, edit, or delete education records**.
- **Backend Readiness:** Fully implemented!
  - `GET /api/v1/seeker/educations` -> `EducationController@index`
  - `POST /api/v1/seeker/educations` -> `EducationController@store`
  - `PUT /api/v1/seeker/educations/{id}` -> `EducationController@update`
  - `DELETE /api/v1/seeker/educations/{id}` -> `EducationController@destroy`
- **Database Table:** `seeker_educations` (`education_id`, `user_id`, `education_level`, `degree_major`, `school_university`, `start_year`, `end_year`, `grade_gpa`).
- **Required Fix:** Create `education_screen.dart` and `add_education_sheet.dart` (following the exact design of `work_experience_screen.dart`), and link it from `profile_screen.dart`.

---

### Gap 3: Missing "My Interviews" Screen (Medium Priority)
- **Issue:** On the Job Seeker `HomeScreen`, the top stats bar displays an **"Interviews (X)"** counter loaded dynamically from `SeekerDashboardData.upcomingInterviewCount`. However, tapping this stat or navigating anywhere in the app does not lead to an Interviews page.
- **Backend Readiness:** Fully implemented!
  - `GET /api/v1/my-interviews` -> `SeekerInterviewController@index`
  - Returns: `interview_id`, `interview_date`, `interview_time`, `interview_platform`, `meeting_link_or_location`, `interview_status`, `job_title`, `company_name`, `logo_url`.
- **Database Table:** `interviews` joined with `applications`, `jobs`, `companies`.
- **Required Fix:** Create `my_interviews_screen.dart` showing upcoming and completed interviews with interview dates, times, video platforms, and meeting links. Link it from `HomeScreen` interview card and bottom navigation/drawer.

---

### Gap 4: Edit Profile Screen Missing Skills & Location Sync (Medium Priority)
- **Location:** `lib/Jobseeker/screens/edit_profile_screen.dart` (lines 74-109)
- **Issue:**
  1. The form includes `skillsController` and `locationController`.
  2. In `_saveChanges()`, only `first_name`, `last_name`, `phone`, `headline`, and `bio` are sent to the API.
  3. The `location` field is omitted from `updateMe`.
  4. The `skills` field is never sent to `_seekerProfileService.updateSkills()`.
- **Required Fix:**
  - Pass `'location': locationController.text.trim()` to `_authService.updateMe()`.
  - Parse comma-separated skills in `skillsController` and invoke `_seekerProfileService.updateSkills(skillList)`.

---

### Gap 5: Missing Logout & Change Password on Job Seeker Profile (Medium Priority)
- **Location:** `lib/Jobseeker/screens/profile_screen.dart`
- **Issue:** The Job Seeker has no Logout button on their Profile screen. Once logged in, the user cannot log out to switch accounts unless they clear app storage. Also, there is no quick link to Change Password.
- **Backend Readiness:** `POST /api/v1/auth/logout` and `PUT /api/v1/me/change-password` are active and working.
- **Required Fix:** Add "Change Password" and "Logout" buttons with confirmation dialogs at the bottom of `profile_screen.dart`, identical to the recruiter profile.

---

### Gap 6: Profile Photo Upload (Low Priority)
- **Location:** `profile_screen.dart` and `edit_profile_screen.dart`
- **Issue:** The profile displays a colored avatar initial circle (`D`, `U`), but does not allow uploading a custom profile photo.
- **Backend Readiness:** `POST /api/v1/me/profile-photo` (`MeController@uploadPhoto`) and `DELETE /api/v1/me/profile-photo` (`MeController@deletePhoto`) exist and handle image storage.
- **Required Fix:** Add an image picker (camera/gallery) icon on the avatar in `edit_profile_screen.dart` calling `AuthService().uploadProfilePhoto(file)`.

---

## 3. Database Tables Directly Connected to Job Seeker

| Table Name | Primary Key | Key Foreign Keys | Columns Used by Job Seeker |
|---|---|---|---|
| **`users`** | `user_id` | - | `first_name`, `last_name`, `email`, `phone`, `gender`, `profile_photo_url`, `location`, `role`, `password_hash` |
| **`seeker_profiles`** | `profile_id` | `user_id` | `headline`, `about_me`, `expected_salary`, `total_experience_years` |
| **`seeker_educations`** | `education_id` | `user_id` | `education_level`, `degree_major`, `school_university`, `start_year`, `end_year`, `grade_gpa` |
| **`seeker_work_experiences`** | `experience_id` | `user_id` | `job_title`, `company_name`, `location`, `start_date`, `end_date`, `currently_working`, `description` |
| **`seeker_certifications`** | `certification_id` | `user_id` | `certification_name`, `issuing_organization`, `issue_date`, `credential_id`, `credential_url` |
| **`seeker_projects`** | `project_id` | `user_id` | `project_title`, `user_role`, `description`, `is_ongoing`, `start_year`, `start_month`, `project_url` |
| **`seeker_skills`** | `user_skill_id` | `user_id`, `skill_id` | Pivot table linking job seeker to catalogue skills |
| **`skills`** | `skill_id` | - | Master skill names (`skill_name`, `category`) |
| **`resumes`** | `resume_id` | `user_id` | `file_name`, `file_path`, `file_type`, `file_size_bytes`, `is_primary`, `uploaded_at` |
| **`jobs`** | `job_id` | `company_id`, `recruiter_user_id` | `job_title`, `job_type`, `location`, `salary_min`, `salary_max`, `description`, `requirements`, `job_status` |
| **`job_categories`** | `category_id` | - | `category_name`, `icon_name`, `is_active` |
| **`saved_jobs`** | `saved_id` | `user_id`, `job_id` | Tracks bookmarks (`saved_at`) |
| **`applications`** | `application_id` | `job_id`, `applicant_user_id`, `resume_id` | `application_status`, `applied_at`, `cover_letter` |
| **`application_status_history`** | `history_id` | `application_id`, `changed_by_user_id` | Audit trail of status transitions (`old_status`, `new_status`, `remarks`, `changed_at`) |
| **`interviews`** | `interview_id` | `application_id` | `interview_date`, `interview_time`, `interview_platform`, `meeting_link_or_location`, `interview_status` |
| **`password_reset_otps`** | `otp_id` | `user_id` | Temporary OTP codes for password recovery |

---

## 4. Prioritized Action Plan to Complete Job Seeker Module

```
Priority 1 (Critical): Real Resume Upload
  ├── File: lib/Jobseeker/screens/manage_resumes_screen.dart
  └── Action: Replace dummy SnackBar in _pickAndUploadResume() with real FilePicker and uploadResume().

Priority 2 (High): Education Management Screen & Add Sheet
  ├── Create: lib/Jobseeker/screens/education_screen.dart
  ├── Create: lib/Jobseeker/add_education_sheet.dart
  ├── Update: lib/Jobseeker/screens/profile_screen.dart (link to Education screen)
  └── Update: lib/Jobseeker/routes.dart (register /education route)

Priority 3 (High): Logout & Change Password on Profile
  ├── File: lib/Jobseeker/screens/profile_screen.dart
  └── Action: Add "Change Password" and "Logout" buttons with confirmation dialog.

Priority 4 (Medium): Edit Profile Skills & Location Sync
  ├── File: lib/Jobseeker/screens/edit_profile_screen.dart
  └── Action: Save location to updateMe() and save skills to updateSkills().

Priority 5 (Medium): My Interviews Screen
  ├── Create: lib/Jobseeker/screens/my_interviews_screen.dart
  ├── File: lib/Jobseeker/services/job_service.dart (ensure fetchMyInterviews is linked)
  └── File: lib/Jobseeker/screens/home_screen.dart (make interview stat card clickable to open interviews)

Priority 6 (Low): Profile Photo Upload
  ├── File: lib/Jobseeker/screens/edit_profile_screen.dart
  └── Action: Add ImagePicker to avatar to upload real photo to /api/v1/me/profile-photo.
```

---

## Conclusion

The Job Seeker module's core foundation is solid and already communicating with your Laravel API and MySQL database. By implementing the **6 prioritized tasks above**, the Job Seeker module will be **100% complete, fully dynamic, and production-ready** without modifying any recruiter or admin features and without changing your UI styling or database schema.
