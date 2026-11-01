# JobNest — Flutter & Laravel REST API Contract and Integration Plan

This document provides the complete, authoritative API contract and step-by-step implementation plan for connecting the **JobNest Flutter mobile application** (`jobnest`) with the **Laravel REST API backend** (`Flutter_Website`).

---

## 1. Environment & Base URL Configuration

The Laravel API serves all endpoints under `/api/v1`.

| Client Platform | Base URL | Notes |
|---|---|---|
| **Android Emulator** | `http://10.0.2.2:8000/api/v1` | `10.0.2.2` maps to the host machine's `127.0.0.1` |
| **Windows Desktop / Web / macOS** | `http://127.0.0.1:8000/api/v1` | Local loopback |
| **Physical Phone (Android / iOS)** | `http://<YOUR_LAN_IP>:8000/api/v1` | e.g. `http://192.168.1.100:8000/api/v1` |

### Required Headers

For authenticated JSON requests:
```http
Accept: application/json
Content-Type: application/json
Authorization: Bearer <sanctum_plain_text_token>
```

For multipart file uploads (Resumes, Profile Photos, Company Logos):
```http
Accept: application/json
Authorization: Bearer <sanctum_plain_text_token>
Content-Type: multipart/form-data
```

---

## 2. Standard API Response Envelopes

### 2.1 Success Response Envelope
```json
{
  "success": true,
  "message": "Request completed successfully.",
  "data": { ... }
}
```

### 2.2 Paginated Response Envelope
```json
{
  "success": true,
  "message": "Jobs retrieved successfully.",
  "data": [ ... ],
  "meta": {
    "current_page": 1,
    "last_page": 4,
    "per_page": 10,
    "total": 36
  },
  "links": {
    "first": "http://host/api/v1/jobs?page=1",
    "last": "http://host/api/v1/jobs?page=4",
    "prev": null,
    "next": "http://host/api/v1/jobs?page=2"
  }
}
```

### 2.3 Error Response Envelope
```json
{
  "success": false,
  "message": "The given data was invalid.",
  "errors": {
    "email": ["The email field must be a valid email address."],
    "password": ["The password confirmation does not match."]
  }
}
```

---

## 3. Screen-by-Screen API Contract

### Module 1: Authentication & Onboarding

#### 1.1 Splash Screen (`/`)
- **Action:** Check local storage (`SharedPreferences`) for `token`.
- **API Call (if token exists):** `GET /me`
- **Routing:**
  - If token valid and `user.role == 'job_seeker'` -> Navigate to `HomeScreen`
  - If token valid and `user.role == 'recruiter'` -> Navigate to `RecruiterDashboard`
  - If no token or 401 error -> Clear storage, navigate to `OnboardingScreen` / `LoginScreen`.

#### 1.2 Login Screen (`/login`)
- **API Endpoint:** `POST /auth/login`
- **Request Body:**
  ```json
  {
    "email": "dhara@example.com",
    "password": "Strong@123",
    "device_name": "Flutter Mobile"
  }
  ```
- **Response `200`:**
  ```json
  {
    "success": true,
    "message": "Login successful.",
    "data": {
      "token": "1|sanctum_plain_text_token",
      "token_type": "Bearer",
      "user": {
        "user_id": 1,
        "role": "job_seeker",
        "first_name": "Dhara",
        "last_name": "Desai",
        "full_name": "Dhara Desai",
        "email": "dhara@example.com",
        "phone": "+919876543210",
        "profile_photo_url": null,
        "location": "Rajkot, Gujarat, India"
      }
    }
  }
  ```
- **Action:** Save `token` and `user` to `SharedPreferences`. Route based on `data.user.role`.

#### 1.3 Job Seeker Registration (`/registration`)
- **API Endpoint:** `POST /auth/register/job-seeker`
- **Request Body:**
  ```json
  {
    "first_name": "Dhara",
    "last_name": "Desai",
    "email": "dhara@example.com",
    "phone": "+919876543210",
    "password": "Strong@123",
    "password_confirmation": "Strong@123",
    "terms_accepted": true
  }
  ```
- **Response `201`:** Returns token and user object. Auto-login and navigate to `HomeScreen`.

#### 1.4 Recruiter + Company Registration (`RegisterCompany`)
- **API Endpoint:** `POST /auth/register/recruiter` (Multipart)
- **Fields:**
  - `recruiter_name`, `recruiter_email`, `recruiter_phone`, `gender`
  - `password`, `password_confirmation`, `terms_accepted: true`
  - `company_name`, `industry`, `website`, `company_description`, `company_email`, `company_phone`, `city`, `full_address`
  - `company_logo` (optional image file)
- **Response `201`:** Returns token, recruiter user, and company. Route to `RecruiterDashboard`.

#### 1.5 Forgot Password & OTP Flow
1. **Send OTP:** `POST /auth/forgot-password/send-otp` -> `{"email": "dhara@example.com"}`
2. **Verify OTP:** `POST /auth/forgot-password/verify-otp` -> `{"email": "...", "otp": "123456"}` -> returns `reset_token`
3. **Reset Password:** `POST /auth/forgot-password/reset` -> `{"email": "...", "reset_token": "...", "password": "...", "password_confirmation": "..."}`

---

### Module 2: Job Seeker Discovery & Home

#### 2.1 Seeker Home Dashboard (`/home`)
- **API Endpoint:** `GET /seeker/dashboard`
- **Response `200`:**
  ```json
  {
    "success": true,
    "message": "Dashboard retrieved successfully.",
    "data": {
      "application_count": 1,
      "upcoming_interview_count": 1,
      "saved_job_count": 3,
      "categories": [
        {"category_id": 1, "category_name": "Technology", "icon_name": "code"}
      ],
      "featured_jobs": [ ... ],
      "recent_jobs": [ ... ]
    }
  }
  ```
- **UI Binding:** Top metric cards (Applications count, Interviews count, Saved Jobs count), Category bubbles, Featured horizontal carousel, Recent jobs list.

#### 2.2 Category & Search Jobs
- **API Endpoint:** `GET /jobs`
- **Query Parameters:** `search`, `category_id`, `location`, `job_type`, `experience_required`, `salary_min`, `salary_max`, `featured`, `sort` (`latest`, `salary_low`, `salary_high`), `page`, `per_page`.
- **Response `200`:** Paginated job cards with `company`, `category`, `skills`, and `is_saved` boolean.

#### 2.3 Job Details Screen
- **API Endpoint:** `GET /jobs/{job_id}`
- **Response `200`:** Full job details with company profile, required skills, `is_saved` boolean, and `has_applied` boolean.
- **Action:** If `has_applied == true`, disable "Apply" button or change text to "Already Applied".

#### 2.4 Save & Unsave Job (Bookmark)
- **Save:** `POST /jobs/{job_id}/save`
- **Unsave:** `DELETE /jobs/{job_id}/save`

#### 2.5 Saved Jobs Screen (`/saved`)
- **API Endpoint:** `GET /saved-jobs`
- **Response `200`:** Paginated saved job cards.

---

### Module 3: Applications & Interviews (Seeker)

#### 3.1 Apply for a Job
- **API Endpoint:** `POST /jobs/{job_id}/apply`
- **Request Body:**
  ```json
  {
    "resume_id": 1,
    "cover_letter": "I have 2+ years of Flutter experience."
  }
  ```
- **Response `201`:** Application created with status `new`.

#### 3.2 Applied Jobs Screen (`AppliedJobList`)
- **API Endpoint:** `GET /my-applications`
- **Query Parameter:** `status` (optional: `all`, `new`, `shortlisted`, `interview`, `selected`, `rejected`, `hired`, `withdrawn`)
- **Response `200`:** List of user's applications with current status, applied date, and upcoming interview date/time.

#### 3.3 Candidate Interviews Screen (`MyInterviews`)
- **API Endpoint:** `GET /my-interviews?upcoming=true`
- **Response `200`:** List of scheduled interviews with date, time, platform, and meeting link.

---

### Module 4: Job Seeker Profile & Library

#### 4.1 Seeker Profile Screen (`/profile`)
- **API Endpoint:** `GET /seeker/profile`
- **Response `200`:** Complete seeker portfolio:
  - User details (name, email, phone, photo)
  - Professional profile (headline, about me, experience years, preferred location)
  - Skills list with proficiency levels
  - Employment preferences
  - Educations array
  - Work experiences array
  - Projects array with technologies
  - Certifications array
  - Resumes array

#### 4.2 Profile Updates
- **Update Basic Info:** `PUT /me` -> `{"first_name": "...", "last_name": "...", "phone": "...", "gender": "...", "location": "..."}`
- **Upload Photo:** `POST /me/profile-photo` (Multipart image)
- **Update Professional Details:** `PUT /seeker/profile` -> `{"headline": "...", "about_me": "...", "total_experience_years": 2.5}`
- **Update Preferences:** `PUT /seeker/employment-preferences` -> `{"employment_types": ["full_time", "remote"]}`
- **Update Skills:** `PUT /seeker/skills` -> `{"skills": [{"skill_name": "Flutter", "proficiency_level": "expert"}]}`

#### 4.3 Education, Experience, Projects, Certifications CRUD
- **Educations:** `GET /seeker/educations`, `POST /seeker/educations`, `PUT /seeker/educations/{id}`, `DELETE /seeker/educations/{id}`
- **Experiences:** `GET /seeker/experiences`, `POST /seeker/experiences`, `PUT /seeker/experiences/{id}`, `DELETE /seeker/experiences/{id}`
- **Projects:** `GET /seeker/projects`, `POST /seeker/projects`, `PUT /seeker/projects/{id}`, `DELETE /seeker/projects/{id}`
- **Certifications:** `GET /seeker/certifications`, `POST /seeker/certifications`, `PUT /seeker/certifications/{id}`, `DELETE /seeker/certifications/{id}`

#### 4.4 Resume Management (`/manage_resumes`)
- **List Resumes:** `GET /seeker/resumes`
- **Upload Resume:** `POST /seeker/resumes` (Multipart: `resume` file, `is_primary` boolean)
- **Set Primary:** `PATCH /seeker/resumes/{id}/primary`
- **Delete Resume:** `DELETE /seeker/resumes/{id}`

---

### Module 5: Recruiter Management

#### 5.1 Recruiter Dashboard (`RecruiterDashboard`)
- **API Endpoint:** `GET /recruiter/dashboard`
- **Response `200`:**
  - `total_jobs`: Total jobs posted
  - `active_jobs`: Active jobs count
  - `closed_jobs`: Closed jobs count
  - `recent_applications`: List of latest 10 candidate applications

#### 5.2 Manage Jobs (`ManageJobs`)
- **API Endpoint:** `GET /recruiter/jobs?status=all|active|closed`
- **Change Status:** `PATCH /recruiter/jobs/{id}/status` -> `{"job_status": "closed"}`
- **Delete Job:** `DELETE /recruiter/jobs/{id}`

#### 5.3 Post / Edit Job (`AddJob` & `EditJob`)
- **Post Job:** `POST /recruiter/jobs`
- **Edit Job:** `PUT /recruiter/jobs/{id}`
- **Fields:** `job_title`, `category_id`, `job_type`, `experience_required`, `salary_min`, `salary_max`, `salary_currency`, `salary_period`, `location`, `vacancies`, `skills` (string array), `description`, `job_status`.

#### 5.4 Review Applications (`Applications`)
- **API Endpoint:** `GET /recruiter/applications?status=all|new|shortlisted|interview|selected|rejected|hired`
- **View Candidate:** `GET /recruiter/applications/{id}` (returns complete candidate profile, education, work experience, skills, and resume download URL)

#### 5.5 Applicant Actions
- **Shortlist Candidate:** `POST /recruiter/applications/{id}/shortlist` -> `{"remarks": "Good fit"}`
- **Reject Candidate:** `POST /recruiter/applications/{id}/reject` -> `{"remarks": "Not qualified"}`
- **Update Status:** `PATCH /recruiter/applications/{id}/status` -> `{"application_status": "selected"}`
- **Download Resume:** `GET /recruiter/applications/{id}/resume`

#### 5.6 Interview Management
- **Schedule Interview:** `POST /recruiter/applications/{id}/interviews`
  - Body: `{"interview_date": "2026-12-15", "interview_time": "14:30:00", "interview_platform": "online", "meeting_link_or_location": "https://meet.google.com/xyz"}`
- **List Interviews:** `GET /recruiter/interviews`
- **Mark Complete:** `PATCH /recruiter/interviews/{id}/complete` -> `{"interviewer_notes": "Passed"}`
- **Cancel Interview:** `PATCH /recruiter/interviews/{id}/cancel` -> `{"reason": "Rescheduled"}`

---

## 4. Phased Implementation Plan

```mermaid
gantt
    title Flutter Backend Integration Roadmap
    dateFormat  YYYY-MM-DD
    section Phase 1: Core Networking
    ApiClient & TokenStorage         :p1_1, 2026-11-28, 1d
    snake_case Models & Parsers      :p1_2, after p1_1, 1d
    section Phase 2: Auth & Discovery
    Auth & Role Routing              :p2_1, after p1_2, 1d
    Home Dashboard & Job Search      :p2_2, after p2_1, 1d
    section Phase 3: Seeker Features
    Applications & Resumes           :p3_1, after p2_2, 1d
    Profile, Skills, Education, Exp  :p3_2, after p3_1, 1d
    section Phase 4: Recruiter Features
    Recruiter Dashboard & Jobs CRUD  :p4_1, after p3_2, 1d
    Candidate Review & Interviews    :p4_2, after p4_1, 1d
    section Phase 5: Verification
    End-to-End Testing & Flutter Build :p5_1, after p4_2, 1d
```

### Phase 1: Core Networking & Architecture
1. Implement `ApiClient` with baseUrl switching (`10.0.2.2` vs `127.0.0.1`), token interceptor, and standard envelope decoders.
2. Implement `AuthManager` with `SharedPreferences` token persistence.
3. Update `UserModel`, `JobModel`, `CategoryModel`, and add `ApplicationModel`, `ResumeModel`, `RecruiterModels`.

### Phase 2: Authentication & Job Discovery
1. Connect `LoginScreen` with role-based navigation.
2. Connect `RegistrationScreen` (Job Seeker) and `RegisterCompany` (Recruiter).
3. Connect `ForgotPasswordScreen` and OTP verification.
4. Connect `HomeScreen` with `GET /seeker/dashboard`, real categories, and featured/recent jobs.
5. Connect `SearchScreen` and `JobDetailsScreen` with real bookmarking.

### Phase 3: Job Seeker Applications & Profile
1. Connect `ApplicationFormScreen` to let seeker pick resume and apply.
2. Connect `AppliedJobList` with live status tracking.
3. Connect `ManageResumesScreen` with real file uploads, primary toggle, and deletion.
4. Connect `ProfileScreen` and `EditProfileScreen` with full portfolio tabs (Work Experience, Education, Projects, Certifications).

### Phase 4: Recruiter Management
1. Connect `RecruiterDashboard` with real counters and recent candidate applications.
2. Connect `ManageJobs`, `AddJob`, and `EditJob` with job posting & status controls.
3. Connect `Applications` tabbed review with candidate profile details.
4. Connect Shortlist, Reject, and `ScheduleInterview` flow.

### Phase 5: Verification & Quality Assurance
1. Run `flutter analyze` across the entire codebase.
2. Verify all user journeys using the seeded accounts:
   - Seeker: `dhara@example.com` / `Strong@123`
   - Recruiter: `rahul@technova.com` / `Strong@123`
