# JobNest — Backend Architecture

## 1. Purpose

This document defines the backend architecture for **JobNest**, a Flutter job-portal application with two primary user roles:

- **Job Seeker** — discovers jobs, saves jobs, maintains a professional profile and resume library, applies for jobs, and tracks application progress.
- **Recruiter** — maintains recruiter/company information, posts and manages jobs, reviews applicants, shortlists/rejects candidates, and schedules interviews.

The architecture is based on the 41-page Flutter UI reference PDF supplied for this project and the companion `jobnest_database.sql` schema. The UI PDF is the source for screen workflows and fields. Database/table names in this document follow the SQL file.

## 2. Technology stack

| Layer | Technology |
|---|---|
| Mobile client | Flutter |
| Backend | Laravel REST API |
| Database | MySQL 8+ |
| Authentication | Laravel Sanctum personal access tokens |
| Validation | Laravel Form Requests / Validator |
| File storage | Laravel Storage (`public` disk initially; private disk for sensitive files where appropriate) |
| API format | JSON over HTTPS |
| API version | `/api/v1` |
| API documentation | This `api.md`; keep it synchronized with implementation |

Use the Laravel version already installed in the backend repository. Do not upgrade framework dependencies solely to match this document.

## 3. High-level architecture

```text
┌─────────────────────────────┐
│       Flutter App           │
│                             │
│  Job Seeker UI              │
│  Recruiter UI               │
│  Shared auth / upload UI    │
└──────────────┬──────────────┘
               │ HTTPS + JSON / multipart
               ▼
┌─────────────────────────────┐
│       Laravel API           │
│         /api/v1              │
│                             │
│ Routes + Middleware         │
│ Authentication (Sanctum)    │
│ Form Request Validation     │
│ Controllers                 │
│ Services / Policies         │
│ API Resources               │
└──────────────┬──────────────┘
               │ Eloquent ORM
               ▼
┌─────────────────────────────┐
│          MySQL              │
│          jobnest_db         │
│                             │
│ Users / Profiles            │
│ Companies / Jobs            │
│ Skills / Education          │
│ Resumes / Applications      │
│ Interviews / OTPs           │
└─────────────────────────────┘

Laravel Storage: profile photos, company logos, resumes, certificates
Mail service: password-reset OTP delivery
```

## 4. Project structure (recommended)

Keep business logic out of controllers. Use the following structure, adapting names to the existing Laravel project rather than creating a second application.

```text
app/
├── Http/
│   ├── Controllers/Api/V1/
│   │   ├── AuthController.php
│   │   ├── PasswordResetController.php
│   │   ├── MeController.php
│   │   ├── JobController.php
│   │   ├── JobCategoryController.php
│   │   ├── SavedJobController.php
│   │   ├── ApplicationController.php
│   │   ├── RecruiterDashboardController.php
│   │   ├── RecruiterJobController.php
│   │   ├── RecruiterApplicationController.php
│   │   ├── InterviewController.php
│   │   ├── CompanyController.php
│   │   ├── SeekerProfileController.php
│   │   ├── ResumeController.php
│   │   ├── EducationController.php
│   │   ├── WorkExperienceController.php
│   │   ├── SkillController.php
│   │   ├── ProjectController.php
│   │   └── CertificationController.php
│   ├── Middleware/
│   │   └── EnsureUserRole.php
│   ├── Requests/Api/V1/
│   └── Resources/Api/V1/
├── Models/
├── Policies/
└── Services/
    ├── AuthService.php
    ├── JobSearchService.php
    ├── ApplicationWorkflowService.php
    ├── FileUploadService.php
    └── DashboardService.php

routes/
└── api.php

storage/app/public/
├── profile-photos/
├── company-logos/
├── resumes/
└── certificates/
```

This is a recommended organization, not a requirement to create every class before the matching feature is implemented.

## 5. Database model and relationships

The database name is `jobnest_db`. The SQL file is the schema authority for column names and enum values.

### Authentication and accounts

- `users` is the single account table for `job_seeker`, `recruiter`, and `admin`.
- `recruiter_profiles.user_id` is a one-to-one extension of a recruiter user.
- `job_seeker_profiles.user_id` is a one-to-one extension of a job-seeker user.
- `password_reset_otps.user_id` stores hashed OTP challenges for password reset.

### Recruiter and company

- `users (recruiter)` → many `companies` through `companies.recruiter_user_id`.
- A company → many `jobs`.
- Each job stores `company_id` and `posted_by_user_id`.
- The current UI shows a recruiter company registration/profile flow. The first implementation may allow one company per recruiter in the UI, but the database supports more than one.

### Job seeker profile

- `users` → one `job_seeker_profiles`.
- `users` → many `user_skills`, `educations`, `work_experiences`, `projects`, `certifications`, and `resumes`.
- `projects` → many `project_technologies`.
- `user_skills` joins users to the shared `skills` catalogue.
- `user_employment_preferences` stores one row per selected employment type.

### Jobs and recruitment

- `job_categories` → many `jobs`.
- `jobs` ↔ `skills` through `job_skills`.
- `users` ↔ `jobs` through `saved_jobs`.
- `jobs` → many `applications`.
- An application belongs to one applicant user and optionally references the resume selected at application time.
- An application → many `application_status_history` rows.
- An application → many `interviews`.

### Main relationship sketch

```text
users ──1:1── recruiter_profiles
  │
  ├──1:N── companies ──1:N── jobs ──1:N── applications ──1:N── interviews
  │                          │                │
  │                          ├──N:M── skills  └──1:N── application_status_history
  │                          └──1:N── saved_jobs
  │
  └──1:1── job_seeker_profiles
       ├──1:N── user_skills ──N:1── skills
       ├──1:N── educations
       ├──1:N── work_experiences
       ├──1:N── projects ──1:N── project_technologies
       ├──1:N── certifications
       ├──1:N── resumes
       └──1:N── user_employment_preferences
```

## 6. Role and authorization rules

Enforce authorization on the server for every protected route. Hiding a Flutter button is not authorization.

| Role | Allowed areas |
|---|---|
| Guest | Register, login, password reset, public job/category browsing |
| Job Seeker | Own profile, own resumes/portfolio, browse/save/apply, view own applications |
| Recruiter | Own recruiter profile/company, own jobs, applicants for own jobs, interviews for own applications |
| Admin | Reserved for future administrative endpoints; do not expose admin powers to either mobile role |

Required middleware:

- `auth:sanctum` for authenticated routes.
- Role middleware such as `role:job_seeker` and `role:recruiter`.
- Ownership policies for records (e.g. a recruiter may only edit jobs belonging to their company; a seeker may only edit their own resume).

Do not trust `user_id`, `recruiter_user_id`, `company_id`, `applicant_user_id`, or `posted_by_user_id` supplied by the client when they can be derived from the authenticated user and owned records.

## 7. Key workflows

### 7.1 Job seeker registration and login

1. User selects **Job Seeker** on the role-selection screen.
2. Flutter submits first name, last name, email, phone, password, confirmation, and terms acceptance.
3. Laravel validates uniqueness and password confirmation, hashes the password, creates a `users` row with role `job_seeker`, and creates `job_seeker_profiles`.
4. Login returns a Sanctum token and the authenticated user summary.
5. Flutter loads `/me` and the seeker profile.

### 7.2 Recruiter registration

1. User selects **Recruiter**.
2. Submit recruiter personal details and company information shown in the registration screens.
3. Create `users` with role `recruiter`, `recruiter_profiles`, and `companies` in a single database transaction.
4. Store uploaded company logo through Laravel Storage.
5. Set `companies.approval_status` to `pending` unless the existing business rule explicitly approves companies automatically.
6. Return the user, company, and token. Do not allow pending status to bypass any job publishing policy that the product owner chooses to enforce.

### 7.3 Job seeker job discovery

1. Flutter loads categories and home data.
2. Flutter requests jobs with optional keyword, category, location, job type, experience, and salary filters.
3. The API returns paginated job cards with company summary and saved state for the authenticated seeker.
4. Seeker can save/unsave a job or open job details.

### 7.4 Apply for a job

1. Seeker opens a job and chooses a resume from their resume library.
2. API verifies the job is active and not expired, the resume belongs to the authenticated user, and the seeker has not already applied.
3. Create one `applications` row. Unique `(job_id, applicant_user_id)` prevents duplicate applications.
4. Set initial status to `new` and create an initial status-history record.
5. Return application details. The Applied Jobs tab reads the seeker's applications.

### 7.5 Recruiter application workflow

Supported status values in the SQL schema:

`new`, `shortlisted`, `interview`, `selected`, `rejected`, `hired`, `withdrawn`.

Typical workflow:

```text
new ──> shortlisted ──> interview ──> selected ──> hired
  └───────────────> rejected
```

The recruiter may reject a candidate from the candidate profile/shortlisted flow. The API must validate allowed transitions, update `applications.application_status`, and append `application_status_history` in the same transaction.

### 7.6 Schedule interview

1. Recruiter opens an application and selects date, time, platform, and meeting link/location.
2. API confirms the application belongs to one of the recruiter's jobs.
3. Create `interviews` row.
4. Move application status to `interview` and append status history (unless already in that status).
5. Recruiter can mark the interview completed or cancelled. Preserve interview history rather than deleting it.

### 7.7 Profile and resume management

- Personal tab: first name, last name, email (read-only or email-change verification), phone, location, profile photo.
- Professional tab: headline/current or desired job title, experience level, employment preferences, skills, work experiences.
- Education tab: multiple education records and work experience records as shown in the UI.
- Projects tab: multiple projects and technology tags.
- Certificates: multiple certification records.
- Resume screen: upload PDF/DOC/DOCX, list, preview/download, set primary, delete.
- Enforce the UI's stated resume limit: PDF/DOC/DOCX up to 5 MB. Server-side validation is mandatory.

## 8. API conventions

- Base URL: `https://<your-domain>/api/v1`
- Local development example: `http://10.0.2.2:8000/api/v1` for Android emulator; use the machine LAN IP for a physical phone.
- JSON request/response keys use `snake_case`.
- IDs are numeric database IDs.
- Timestamps use ISO 8601 UTC strings, e.g. `2026-11-28T10:30:00Z`.
- Paginated lists return `data`, `meta`, and `links`.
- Protected requests use `Authorization: Bearer <sanctum-token>`.
- File upload requests use `multipart/form-data`.
- Use HTTP status codes correctly: `200`, `201`, `204`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `500`.

Standard success envelope:

```json
{
  "success": true,
  "message": "Request completed successfully.",
  "data": {}
}
```

Standard validation error:

```json
{
  "success": false,
  "message": "The given data was invalid.",
  "errors": {
    "email": ["The email field must be a valid email address."]
  }
}
```

## 9. File handling and security

- Never store raw file bytes or public absolute local paths in MySQL. Store relative storage paths.
- Validate file extension, MIME type, size, and ownership. Do not trust the original filename.
- Resume limit from UI: 5 MB; accepted types: PDF, DOC, DOCX.
- Company logo, profile photo, and certificate upload limits should be configured centrally and documented in Laravel validation.
- Use generated filenames; do not expose internal storage paths.
- Download private resumes only after checking the authenticated recruiter has access through an application or the seeker owns the resume.
- Hash passwords with Laravel `Hash::make()` and verify using Laravel Hash.
- Store only a hash of password-reset OTPs. OTP must expire, be single-use, and have attempt/rate limits.
- Use database transactions for registration and application-status changes.
- Do not return password hashes, OTP hashes, internal storage paths, or tokens belonging to another user.

## 10. Dashboard calculations

Do not store duplicate dashboard counters. Calculate from source records.

### Recruiter dashboard

- `total_jobs`: jobs belonging to recruiter's company/companies.
- `active_jobs`: those jobs with `job_status = active`.
- `closed_jobs`: those jobs with `job_status = closed`.
- `recent_applications`: latest applications for jobs owned by recruiter, with candidate name and job title.

### Recruiter applications screen

- `all`: all applications for recruiter's jobs.
- `new`: `application_status = new`.
- `shortlisted`: `application_status = shortlisted`.
- `interviews`: `application_status = interview`.
- `selected`: `application_status = selected`.
- `rejected`: `application_status = rejected`.
- `hired`: `application_status = hired`.

### Job seeker home

- `applications_count`: applications by current seeker.
- `interviews_count`: applications with interview status and/or upcoming interviews (define one consistent meaning; recommended: count upcoming scheduled interviews).
- `saved_jobs_count`: rows in `saved_jobs`.

## 11. Implementation phases

1. Database connection, models, migrations/schema verification, Sanctum.
2. Job seeker and recruiter registration/login/logout and password reset.
3. Recruiter company profile and dashboard.
4. Job categories, public job listing/details/search and recruiter job CRUD.
5. Seeker profile, skills, education, experience, projects, certifications, resumes.
6. Saved jobs and applications.
7. Recruiter applicant workflow and interviews.
8. API tests, Flutter integration, security/authorization review.

## 12. Acceptance criteria

- A user can register as either role and cannot use endpoints for the other role.
- Recruiter registration creates the related recruiter profile and company atomically.
- Recruiters can only manage their own company/jobs/applicants.
- Job seekers can only manage their own profile, resumes, saved jobs, and applications.
- A seeker cannot apply twice to the same job.
- A seeker cannot apply to closed/expired jobs.
- Status changes are recorded in history.
- Resume downloads are access-controlled.
- All list endpoints paginate and validate filter/sort inputs.
- The API responses match the contracts in `api.md`.
