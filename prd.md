# JobNest — Product Requirements Document (PRD)

## 1. Product overview

**Product name:** JobNest  
**Client:** Flutter mobile application  
**Backend:** Laravel REST API  
**Database:** MySQL (`jobnest_db`)

JobNest is a job portal connecting job seekers with recruiters. The Flutter reference contains onboarding, role selection, authentication, recruiter hiring screens, and job-seeker job discovery/profile screens.

This PRD translates the supplied 41-page UI reference into backend product requirements. It does not redesign the UI.

## 2. Product goals

1. Let job seekers discover relevant job opportunities.
2. Let job seekers maintain a reusable professional profile and resume library.
3. Let job seekers save jobs, apply, and track application status.
4. Let recruiters register their company and publish/manage job listings.
5. Let recruiters review applicants, shortlist/reject candidates, and schedule interviews.
6. Provide dashboards with counts derived from real database records.

## 3. User roles

### 3.1 Guest

Can:
- View onboarding.
- Select Job Seeker or Recruiter registration.
- Register and log in.
- Request a password reset OTP, verify it, and reset password.
- Browse public job listings and categories if the API permits guest browsing.

Cannot:
- Save jobs, apply, edit profiles, or use recruiter management features.

### 3.2 Job Seeker

Can:
- Register and log in.
- View home dashboard and browse job categories.
- Search/filter jobs and view job details.
- Save and unsave jobs.
- Upload, view, download, set primary, and delete resumes.
- View and edit personal profile.
- Manage professional details, skills, employment preferences, work experience, and education.
- Create, update, view, and delete projects.
- Create, update, view, and delete certifications.
- Apply to a job using a resume.
- View own applied jobs and application statuses.
- View upcoming interview information associated with own applications.

Cannot:
- Create or edit jobs.
- View other candidates' private information.
- Change application status on behalf of recruiter.
- Access another user's resume/profile editing endpoints.

### 3.3 Recruiter

Can:
- Register as recruiter with recruiter and company information.
- View and edit recruiter/company profile.
- View recruiter dashboard totals and recent applications.
- Create, list, view, update, close, pause, and delete own jobs (subject to business rules).
- View applications received for own jobs.
- Filter applications by status.
- View candidate profile information relevant to recruitment and their submitted resume.
- Shortlist or reject applicants.
- Schedule interviews, mark interviews completed, or cancel interviews.
- View interview details.

Cannot:
- Manage jobs belonging to another recruiter/company.
- Access unrelated applicants or resumes.
- Edit a candidate's profile or resume.
- Change account role through profile update.

### 3.4 Admin

The database includes an `admin` role, but the supplied mobile UI does not define an admin panel. Admin-specific workflows are out of scope for this API delivery unless separately requested. Do not create unrequested admin screens or expose admin operations to mobile roles.

## 4. UI-derived modules and requirements

### 4.1 Onboarding and role selection

Reference screens show:
- Find Your Dream Job.
- Build Your Profile.
- Get Hired Faster.
- Skip / Next / Get Started.
- Role choice: Job Seeker or Recruiter.

Requirements:
- Onboarding may remain client-side; it does not require a database record.
- Registration must persist the selected role.
- Role is immutable through normal profile update endpoints.

### 4.2 Authentication

Reference screens show:
- Login with email and password.
- Job seeker registration: first name, last name, email, phone, password, confirm password, terms acceptance.
- Recruiter registration: recruiter name, phone, email, gender, company name, industry, website, company description, company email, company phone, city, full address, company logo, password, confirm password.
- Forgot password with email → six-digit OTP → reset password.

Requirements:
- Validate required fields and unique email.
- Hash passwords; never return password.
- Require password confirmation.
- Record terms acceptance timestamp.
- Return an authenticated token after successful registration/login.
- OTP expires and can only be used once; enforce resend and verification rate limits.
- Email delivery provider is configured in Laravel environment.

### 4.3 Recruiter dashboard

Reference screen shows:
- Welcome/company greeting.
- Total Jobs, Active Jobs, Closed Jobs.
- Recent Applications list with candidate name, job title, and View action.
- Bottom navigation: Dashboard, Jobs, Applications, Profile.

Requirements:
- Counts are computed from recruiter's jobs.
- Recent applications are scoped to recruiter's jobs and sorted newest first.
- View opens an application/candidate detail endpoint.

### 4.4 Recruiter jobs

Reference screens show:
- Add New Job / Edit Job.
- Job Title, Category, Job Type, Experience, Salary, Location, Vacancies, Skills, Job Description.
- Manage Jobs tabs: All, Active, Closed.
- Job cards show title, location, salary range, status, and application count.
- Edit action and Post New Job action.

Requirements:
- Recruiter can create and update own jobs.
- Validate salary minimum <= salary maximum and vacancies >= 1.
- Job type values: full time, part time, contract, freelance, internship, remote.
- Job skills link to shared skills catalogue.
- Job list supports status filters and pagination.
- Closing a job prevents new applications.
- Application count is calculated from applications, not stored as a duplicated counter.

### 4.5 Recruiter applications and candidate detail

Reference screens show:
- Applications tabs: All, New, Shortlisted, Interviews, Selected.
- Candidate list includes name, job title, applied date, education/experience summary, Resume and View actions.
- Candidate detail shows education, experience, skills, resume, Shortlist and Reject actions.
- Shortlisted screen shows candidate details and Schedule Interview / Reject actions.

Requirements:
- Only applications for recruiter's own jobs are visible.
- Filters use application status.
- Candidate detail returns only profile information relevant to recruitment.
- Resume download is authorized only for the recruiter who owns the job/application.
- Shortlist/reject actions update application status and create history.
- Prevent duplicate application per seeker/job.

### 4.6 Interview scheduling

Reference screens show:
- Candidate details and resume.
- Interview date.
- Interview time.
- Interview platform (example: Online / Google Meet).
- Meeting link / location.
- Mark as Completed and Cancel Interview actions.

Requirements:
- Store date, time, platform, meeting link/location, status, and scheduling recruiter.
- Validate recruiter ownership.
- New interview scheduling moves the application to `interview`.
- Mark completed/cancelled updates interview status.
- Do not delete completed/cancelled interview history.

### 4.7 Job seeker home and job discovery

Reference screens show:
- Greeting and profile shortcut.
- Search job/company.
- Filter action.
- Counts for Applications, Interview, Saved Jobs.
- Browse Categories.
- Featured Jobs and Recent Jobs.
- Job cards with title, company, location, salary, employment type, and bookmark.

Requirements:
- Public job feed returns active jobs.
- Search supports keyword/company/title, category, location, job type, experience, and salary range.
- Featured and recent jobs are available.
- Authenticated seeker response includes `is_saved`.
- Dashboard counters are calculated from the authenticated seeker's data.

### 4.8 Saved jobs

Reference screen shows saved job cards with:
- Job title, company, location, salary, job type.
- Bookmark action.
- View & Apply action.

Requirements:
- Save and unsave are idempotent where practical.
- A seeker can list only their saved jobs.
- Deleted/closed jobs should be clearly marked or omitted from actionable saved listings; do not allow applying to closed jobs.

### 4.9 Job application and applied jobs

Reference screen shows an Applied Jobs tab and an empty state when no applications exist. The UI's recruiter side shows application review.

Requirements:
- Apply to a job with a selected resume and optional cover letter.
- One application per seeker/job.
- Applied jobs list shows job/company/date/status.
- Seeker can view application detail and withdraw an application if withdrawal is allowed by product rules.
- Seeker cannot set recruiter statuses.

### 4.10 Job seeker profile

Reference screens show:
- Profile photo, name, headline/current job title, location, email, phone.
- About Me.
- Skills.
- Experience.
- Education.
- Projects and Certificates entry points.
- Edit Profile tabs: Personal, Professional, Education.

Requirements:
- Personal information: first name, last name, email, phone, location, profile photo.
- Professional information: headline, current/desired job title, experience level, employment preferences, skills.
- Work experience: job title, company, location, currently working, start/end date, description.
- Education: education level, degree/major, school/university, start/end year.
- Multiple education and experience records supported.
- Email change must be separately verified if implemented; basic profile update should not silently change email.

### 4.11 Resume management

Reference screens show:
- Upload new resume.
- PDF, DOC, DOCX up to 5 MB.
- Multiple uploaded resumes.
- Primary resume marker.
- ATS score label in the sample UI.
- Preview, download, set primary, delete actions.

Requirements:
- Validate type and 5 MB max.
- Store files through Laravel Storage and persist relative file path.
- User can list/manage only own resumes.
- A seeker can set one primary resume; setting one primary must clear the previous primary in a transaction.
- Deleting a resume referenced by an application must not break the application; set the application's `resume_id` to null or implement a safe retention policy.
- `ats_score` is nullable. Do not fabricate ATS scores. If no ATS service exists, return `null` and hide the score UI or show a not-yet-available state.

### 4.12 Projects

Reference screens show project list cards and Add Project form:
- Project title.
- Category (e.g. Mobile App).
- Your Role.
- Ongoing toggle.
- Start month/year and end month/year.
- Description.
- Technologies Used.
- Optional project link is visible in project cards.

Requirements:
- CRUD for own projects.
- Store technologies as rows in `project_technologies`.
- Validate start date and end date; ongoing projects may have no end date.
- Return technology names as an array.

### 4.13 Certifications

The profile screen has a Certificates entry point. The UI reference does not clearly show all certificate form fields. Use a conventional minimal certificate record consistent with the database:
- Certification name.
- Issuing organization.
- Issue date and optional expiry date.
- Credential ID and credential URL.
- Optional certificate file.
Do not invent additional mandatory certificate fields.

## 5. Functional requirements (summary)

| ID | Requirement |
|---|---|
| FR-01 | Register and authenticate job seekers and recruiters |
| FR-02 | Reset password using email OTP |
| FR-03 | Return current authenticated user and role |
| FR-04 | Register and manage recruiter/company profile |
| FR-05 | Recruiter dashboard with real job counts and recent applications |
| FR-06 | Recruiter CRUD and status management for own jobs |
| FR-07 | Public job listing, search, filters, featured and recent jobs |
| FR-08 | List job categories |
| FR-09 | Save and unsave jobs |
| FR-10 | Submit and track applications |
| FR-11 | Recruiter application filtering and candidate detail |
| FR-12 | Shortlist/reject candidates and preserve status history |
| FR-13 | Schedule, complete, and cancel interviews |
| FR-14 | Manage seeker personal/professional profile |
| FR-15 | Manage multiple education and work experience entries |
| FR-16 | Manage skills and employment preferences |
| FR-17 | Manage resume files and primary resume |
| FR-18 | Manage projects and project technologies |
| FR-19 | Manage certifications |
| FR-20 | Enforce role-based access, ownership, validation, and file security |

## 6. Non-functional requirements

- Security: Sanctum auth, role middleware, ownership checks, password hashing, OTP hashing, HTTPS in production.
- Performance: paginate lists; eager-load relationships; index common filters; avoid N+1 queries.
- Reliability: transactions for multi-table registration, application status changes, and primary resume changes.
- Maintainability: Form Requests, API Resources, service classes, tests.
- Compatibility: JSON keys and response shapes must match `api.md`.
- File safety: validate file MIME/extension/size and authorize every download.
- Time: store timestamps consistently in UTC; display local time in Flutter.
- Error handling: stable validation/error envelopes; never expose SQL or stack traces to clients.

## 7. Out of scope for this delivery

- Admin dashboard and admin moderation UI.
- Push notifications and in-app chat.
- Payments/subscriptions.
- AI resume parsing or ATS scoring integration.
- External calendar integration.
- Social login.
- Multi-language content management.
- Recruiter team seats/permissions.

These may be added later only after product-owner approval.

## 8. Data and business rules

1. `users.role` is one of `job_seeker`, `recruiter`, `admin`.
2. Emails are unique.
3. Recruiter/company records are created atomically.
4. Job seeker cannot apply twice to the same job.
5. Only active, non-expired jobs accept applications.
6. Only the recruiter who owns the job may manage its applicants.
7. Only the seeker who owns a resume/profile may edit or delete it.
8. Application statuses must use the enum values in the SQL schema.
9. Status changes are written to `application_status_history`.
10. Resume upload maximum is 5 MB, types PDF/DOC/DOCX.
11. Dashboard totals must be derived from records.
12. File storage paths must be private/controlled as appropriate; never trust a client-provided path.

## 9. Success criteria

- Both roles can complete their UI flows using the API.
- Data entered in a profile is reflected on candidate detail screens.
- Recruiter job counts and application counts match database records.
- Job seekers can search, save, apply, and track applications.
- Recruiters can manage jobs and process applicants through interview stages.
- Cross-user and cross-role access attempts return `403` or `404` without leaking private data.
- All endpoints in `api.md` have feature tests for success, validation, unauthenticated access, wrong role, and ownership failure.
