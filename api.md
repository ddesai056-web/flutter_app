# JobNest — REST API Contract

## 1. API rules

**Base URL:** `https://<host>/api/v1`  
**Local Android emulator:** `http://10.0.2.2:8000/api/v1`  
**Authentication:** Laravel Sanctum bearer token  
**Content types:** `application/json`; `multipart/form-data` for uploads  
**JSON naming:** `snake_case`

### Headers

For protected JSON requests:

```http
Accept: application/json
Content-Type: application/json
Authorization: Bearer <token>
```

For uploads, set `Content-Type: multipart/form-data` automatically in the HTTP client and include:

```http
Accept: application/json
Authorization: Bearer <token>
```

### Standard success envelope

```json
{
  "success": true,
  "message": "Request completed successfully.",
  "data": {}
}
```

### Standard error envelope

```json
{
  "success": false,
  "message": "The given data was invalid.",
  "errors": {
    "email": ["The email field must be a valid email address."]
  }
}
```

### Pagination

All collection endpoints should paginate. Example:

```json
{
  "success": true,
  "message": "Jobs retrieved successfully.",
  "data": [],
  "meta": {
    "current_page": 1,
    "last_page": 4,
    "per_page": 10,
    "total": 36
  },
  "links": {
    "first": "https://host/api/v1/jobs?page=1",
    "last": "https://host/api/v1/jobs?page=4",
    "prev": null,
    "next": "https://host/api/v1/jobs?page=2"
  }
}
```

### Status codes

| Code | Meaning |
|---|---|
| 200 | Successful read/update/action |
| 201 | Resource created |
| 204 | Successfully deleted; no response body |
| 400 | Invalid business operation |
| 401 | Missing/invalid token |
| 403 | Wrong role or not authorized |
| 404 | Resource not found |
| 409 | Duplicate/conflicting operation |
| 422 | Validation error |
| 429 | Rate limit exceeded |
| 500 | Unexpected server error |

### Shared enums

- `role`: `job_seeker`, `recruiter`, `admin`
- `job_type`: `full_time`, `part_time`, `contract`, `freelance`, `internship`, `remote`
- `job_status`: `draft`, `active`, `closed`, `paused`
- `application_status`: `new`, `shortlisted`, `interview`, `selected`, `rejected`, `hired`, `withdrawn`
- `interview_status`: `scheduled`, `completed`, `cancelled`, `rescheduled`, `no_show`
- `interview_platform`: `online`, `in_person`, `phone`, `other`
- `gender`: `male`, `female`, `other`, `prefer_not_to_say`

**Important implementation rule:** derive user IDs and ownership from the authenticated Sanctum user. Do not accept a client-supplied owner ID as authority.

---

# 2. Authentication APIs

## 2.1 Register Job Seeker

`POST /auth/register/job-seeker` — Guest — `201`

Request:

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

Response:

```json
{
  "success": true,
  "message": "Job seeker account created successfully.",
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
      "location": null
    }
  }
}
```

Rules: unique valid email; confirmed password; terms accepted; password hashed with Laravel Hash; create `users` and `job_seeker_profiles` in one transaction.

## 2.2 Register Recruiter + Company

`POST /auth/register/recruiter` — Guest — `201`  
Use `multipart/form-data` when uploading `company_logo`; otherwise JSON is acceptable.

Request fields:

```json
{
  "recruiter_name": "Rahul Patel",
  "recruiter_email": "rahul@technova.com",
  "recruiter_phone": "+919876543210",
  "gender": "male",
  "password": "Strong@123",
  "password_confirmation": "Strong@123",
  "terms_accepted": true,
  "company_name": "TechNova Solutions",
  "industry": "Information Technology",
  "website": "https://technova.example",
  "company_description": "Software and technology services.",
  "company_email": "contact@technova.example",
  "company_phone": "+919876543211",
  "city": "Rajkot",
  "full_address": "Business Park, Rajkot, Gujarat"
}
```

Multipart file: `company_logo` (optional image).

Response:

```json
{
  "success": true,
  "message": "Recruiter account and company created successfully.",
  "data": {
    "token": "2|sanctum_plain_text_token",
    "token_type": "Bearer",
    "user": {
      "user_id": 2,
      "role": "recruiter",
      "first_name": "Rahul",
      "last_name": "Patel",
      "email": "rahul@technova.com",
      "phone": "+919876543210",
      "gender": "male"
    },
    "recruiter_profile": {
      "designation": null,
      "department": null
    },
    "company": {
      "company_id": 1,
      "company_name": "TechNova Solutions",
      "industry": "Information Technology",
      "website": "https://technova.example",
      "company_email": "contact@technova.example",
      "company_phone": "+919876543211",
      "city": "Rajkot",
      "full_address": "Business Park, Rajkot, Gujarat",
      "description": "Software and technology services.",
      "logo_url": null,
      "approval_status": "pending",
      "company_status": "active"
    }
  }
}
```

Rules: split `recruiter_name` into `first_name` and `last_name`; create user, recruiter profile, and company atomically; set role to `recruiter`; do not accept role from client. Set company approval to `pending` by default. If the app later supports multiple companies, provide a company selector.

## 2.3 Login

`POST /auth/login` — Guest — `200`

Request:

```json
{
  "email": "dhara@example.com",
  "password": "Strong@123",
  "device_name": "Dhara Android"
}
```

Response:

```json
{
  "success": true,
  "message": "Login successful.",
  "data": {
    "token": "3|sanctum_plain_text_token",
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
      "location": null
    }
  }
}
```

Return `401` for invalid credentials or blocked/inactive accounts. Never reveal whether the email exists.

## 2.4 Logout current device

`POST /auth/logout` — Authenticated — `200`

Request: no body.

Response:

```json
{
  "success": true,
  "message": "Logged out successfully.",
  "data": null
}
```

Revoke only the current Sanctum token.

## 2.5 Logout all devices

`POST /auth/logout-all` — Authenticated — `200`

Request: no body.

Response:

```json
{
  "success": true,
  "message": "All sessions have been logged out.",
  "data": null
}
```

Revoke all tokens belonging to the authenticated user.

## 2.6 Send password-reset OTP

`POST /auth/forgot-password/send-otp` — Guest — `200`

Request:

```json
{
  "email": "dhara@example.com"
}
```

Response:

```json
{
  "success": true,
  "message": "If the account exists, a verification code has been sent.",
  "data": {
    "email": "dhara@example.com",
    "expires_in_seconds": 300,
    "otp_length": 6
  }
}
```

Use a generic message to avoid email enumeration. Generate a six-digit OTP, store only its hash in `password_reset_otps`, send by email, expire it (recommended 5 minutes), and rate-limit sends.

## 2.7 Verify password-reset OTP

`POST /auth/forgot-password/verify-otp` — Guest — `200`

Request:

```json
{
  "email": "dhara@example.com",
  "otp": "123456"
}
```

Response:

```json
{
  "success": true,
  "message": "OTP verified successfully.",
  "data": {
    "reset_token": "short_lived_reset_token",
    "expires_in_seconds": 600
  }
}
```

The reset token must be random, short-lived, single-use, and securely linked to the verified OTP challenge. Do not use the plain OTP as the reset token.

## 2.8 Reset password

`POST /auth/forgot-password/reset` — Guest — `200`

Request:

```json
{
  "email": "dhara@example.com",
  "reset_token": "short_lived_reset_token",
  "password": "NewStrong@123",
  "password_confirmation": "NewStrong@123"
}
```

Response:

```json
{
  "success": true,
  "message": "Password reset successfully.",
  "data": null
}
```

Mark the OTP challenge used, invalidate the reset token, and optionally revoke all existing Sanctum tokens.

---

# 3. Current user APIs

## 3.1 Get current user

`GET /me` — Authenticated — `200`

Response:

```json
{
  "success": true,
  "message": "User retrieved successfully.",
  "data": {
    "user_id": 1,
    "role": "job_seeker",
    "first_name": "Dhara",
    "last_name": "Desai",
    "full_name": "Dhara Desai",
    "email": "dhara@example.com",
    "phone": "+919876543210",
    "gender": "female",
    "profile_photo_url": null,
    "location": "Rajkot, Gujarat, India",
    "account_status": "active"
  }
}
```

## 3.2 Update own account basics

`PUT /me` — Authenticated — `200`

Request:

```json
{
  "first_name": "Dhara",
  "last_name": "Desai",
  "phone": "+919876543210",
  "gender": "female",
  "location": "Rajkot, Gujarat, India"
}
```

Response: same user object as `GET /me`.

Do not allow updating `role`, `account_status`, `password_hash`, `email_verified_at`, or other protected fields here. Email changes require a separate verification workflow (not included in the current UI).

## 3.3 Upload/change own profile photo

`POST /me/profile-photo` — Authenticated — `200` — multipart

Fields: `profile_photo` (image file).

Response:

```json
{
  "success": true,
  "message": "Profile photo updated successfully.",
  "data": {
    "profile_photo_url": "https://host/storage/profile-photos/generated-name.jpg"
  }
}
```

## 3.4 Delete own profile photo

`DELETE /me/profile-photo` — Authenticated — `200`

Response:

```json
{
  "success": true,
  "message": "Profile photo removed successfully.",
  "data": {
    "profile_photo_url": null
  }
}
```

---

# 4. Job categories and job discovery APIs

## 4.1 List job categories

`GET /job-categories` — Public — `200`

Query: `page`, `per_page`, `search` (optional).

Response:

```json
{
  "success": true,
  "message": "Job categories retrieved successfully.",
  "data": [
    {
      "category_id": 1,
      "category_name": "Technology",
      "description": "Software, IT and technology jobs",
      "icon_name": "code"
    },
    {
      "category_id": 2,
      "category_name": "Design",
      "description": "UI, UX and graphic design jobs",
      "icon_name": "palette"
    }
  ],
  "meta": {
    "current_page": 1,
    "last_page": 1,
    "per_page": 20,
    "total": 8
  }
}
```

## 4.2 List/search jobs

`GET /jobs` — Public; optional auth to return `is_saved` — `200`

Query parameters:
- `search` — job title, description, or company name.
- `category_id`
- `location`
- `job_type`
- `experience_required`
- `salary_min`
- `salary_max`
- `featured` — `true`/`false`
- `sort` — `latest`, `salary_low`, `salary_high` (allow-list only).
- `page`, `per_page`

Example: `GET /jobs?search=flutter&location=Rajkot&job_type=full_time&page=1&per_page=10`

Response:

```json
{
  "success": true,
  "message": "Jobs retrieved successfully.",
  "data": [
    {
      "job_id": 15,
      "job_title": "Flutter Developer",
      "job_type": "full_time",
      "experience_required": "1-3 years",
      "salary_min": 500000,
      "salary_max": 800000,
      "salary_currency": "INR",
      "salary_period": "yearly",
      "location": "Rajkot, Gujarat, India",
      "vacancies": 2,
      "description_excerpt": "Build and maintain Flutter applications...",
      "is_featured": true,
      "job_status": "active",
      "posted_at": "2026-11-28T10:30:00Z",
      "company": {
        "company_id": 1,
        "company_name": "TechNova Solutions",
        "logo_url": null
      },
      "category": {
        "category_id": 1,
        "category_name": "Technology"
      },
      "skills": ["Flutter", "Dart", "REST API"],
      "is_saved": false
    }
  ],
  "meta": {
    "current_page": 1,
    "last_page": 3,
    "per_page": 10,
    "total": 26
  }
}
```

Only active, non-expired jobs should appear in the public feed by default. Guest `is_saved` is `false` or `null`.

## 4.3 Featured jobs

`GET /jobs/featured` — Public — `200`

Query: `limit` (default 10, max 30).

Response: same job-card object as `GET /jobs`, restricted to featured active jobs.

## 4.4 Recent jobs

`GET /jobs/recent` — Public — `200`

Query: `limit` (default 10, max 30).

Response: same job-card object as `GET /jobs`, ordered by newest posted date.

## 4.5 Job details

`GET /jobs/{job_id}` — Public; optional auth — `200`

Response:

```json
{
  "success": true,
  "message": "Job details retrieved successfully.",
  "data": {
    "job_id": 15,
    "job_title": "Flutter Developer",
    "job_type": "full_time",
    "experience_required": "1-3 years",
    "salary_min": 500000,
    "salary_max": 800000,
    "salary_currency": "INR",
    "salary_period": "yearly",
    "location": "Rajkot, Gujarat, India",
    "vacancies": 2,
    "description": "Full job description...",
    "is_featured": true,
    "job_status": "active",
    "posted_at": "2026-11-28T10:30:00Z",
    "expires_at": null,
    "company": {
      "company_id": 1,
      "company_name": "TechNova Solutions",
      "industry": "Information Technology",
      "website": "https://technova.example",
      "description": "Software services company.",
      "logo_url": null,
      "city": "Rajkot"
    },
    "category": {
      "category_id": 1,
      "category_name": "Technology"
    },
    "skills": ["Flutter", "Dart", "REST API"],
    "is_saved": false,
    "has_applied": false
  }
}
```

## 4.6 Get seeker home dashboard

`GET /seeker/dashboard` — Job Seeker — `200`

Response:

```json
{
  "success": true,
  "message": "Dashboard retrieved successfully.",
  "data": {
    "application_count": 12,
    "upcoming_interview_count": 3,
    "saved_job_count": 28,
    "categories": [],
    "featured_jobs": [],
    "recent_jobs": []
  }
}
```

`categories`, `featured_jobs`, and `recent_jobs` use the same object contracts defined above. Counts are computed for the authenticated seeker.

---

# 5. Saved job APIs

## 5.1 List saved jobs

`GET /saved-jobs` — Job Seeker — `200`

Query: `page`, `per_page`.

Response: paginated saved-job objects. Each item contains `saved_job_id`, `saved_at`, and the job-card object including company, salary, location, job type, and `is_saved: true`.

## 5.2 Save a job

`POST /jobs/{job_id}/save` — Job Seeker — `201` (or `200` if already saved)

Request: no body.

Response:

```json
{
  "success": true,
  "message": "Job saved successfully.",
  "data": {
    "saved_job_id": 5,
    "job_id": 15,
    "is_saved": true,
    "saved_at": "2026-11-28T10:30:00Z"
  }
}
```

Use authenticated user ID. Enforce unique `(user_id, job_id)`.

## 5.3 Unsave a job

`DELETE /jobs/{job_id}/save` — Job Seeker — `200`

Response:

```json
{
  "success": true,
  "message": "Job removed from saved jobs.",
  "data": {
    "job_id": 15,
    "is_saved": false
  }
}
```

---

# 6. Job seeker application APIs

## 6.1 Apply to a job

`POST /jobs/{job_id}/apply` — Job Seeker — `201`

Request:

```json
{
  "resume_id": 7,
  "cover_letter": "I am interested in this position and believe my Flutter experience is relevant."
}
```

Response:

```json
{
  "success": true,
  "message": "Application submitted successfully.",
  "data": {
    "application_id": 101,
    "job": {
      "job_id": 15,
      "job_title": "Flutter Developer",
      "company_name": "TechNova Solutions"
    },
    "resume": {
      "resume_id": 7,
      "file_name": "Dhara_Resume.pdf"
    },
    "application_status": "new",
    "applied_at": "2026-11-28T10:30:00Z"
  }
}
```

Rules: job must be active and not expired; resume must belong to current seeker; prevent duplicate application; create initial history row with `new`. `resume_id` may be nullable only if the product owner explicitly enables applying without a resume; default UI flow should select a resume.

## 6.2 List own applied jobs

`GET /my-applications` — Job Seeker — `200`

Query: `status` (optional), `page`, `per_page`.

Response:

```json
{
  "success": true,
  "message": "Your applications retrieved successfully.",
  "data": [
    {
      "application_id": 101,
      "application_status": "new",
      "applied_at": "2026-11-28T10:30:00Z",
      "job": {
        "job_id": 15,
        "job_title": "Flutter Developer",
        "job_type": "full_time",
        "location": "Rajkot, Gujarat, India",
        "salary_min": 500000,
        "salary_max": 800000,
        "company": {
          "company_name": "TechNova Solutions",
          "logo_url": null
        }
      },
      "latest_interview": null
    }
  ],
  "meta": {
    "current_page": 1,
    "last_page": 1,
    "per_page": 10,
    "total": 1
  }
}
```

## 6.3 View own application details

`GET /my-applications/{application_id}` — Job Seeker — `200`

Response: application summary, job/company summary, selected resume metadata (not private storage path), cover letter, application status, applied date, status history timeline, and interview details visible to the candidate.

## 6.4 Withdraw own application

`POST /my-applications/{application_id}/withdraw` — Job Seeker — `200`

Request:

```json
{
  "reason": "I have accepted another opportunity."
}
```

Response:

```json
{
  "success": true,
  "message": "Application withdrawn successfully.",
  "data": {
    "application_id": 101,
    "application_status": "withdrawn"
  }
}
```

Only allow withdrawal from statuses configured by the business rule (recommended `new` or `shortlisted`). Record status history. If withdrawal is not desired in the product, omit this endpoint from Flutter navigation but retain it as an optional API.

---

# 7. Recruiter company and profile APIs

## 7.1 Get recruiter profile and company

`GET /recruiter/profile` — Recruiter — `200`

Response:

```json
{
  "success": true,
  "message": "Recruiter profile retrieved successfully.",
  "data": {
    "recruiter": {
      "user_id": 2,
      "first_name": "Rahul",
      "last_name": "Patel",
      "full_name": "Rahul Patel",
      "email": "rahul@technova.com",
      "phone": "+919876543210",
      "gender": "male",
      "profile_photo_url": null,
      "designation": null,
      "department": null
    },
    "company": {
      "company_id": 1,
      "company_name": "TechNova Solutions",
      "industry": "Information Technology",
      "website": "https://technova.example",
      "company_email": "contact@technova.example",
      "company_phone": "+919876543211",
      "city": "Rajkot",
      "full_address": "Business Park, Rajkot, Gujarat",
      "description": "Software and technology services.",
      "logo_url": null,
      "company_size": null,
      "founded_year": null,
      "approval_status": "pending",
      "company_status": "active"
    }
  }
}
```

## 7.2 Update recruiter personal information

`PUT /recruiter/profile` — Recruiter — `200`

Request:

```json
{
  "first_name": "Rahul",
  "last_name": "Patel",
  "phone": "+919876543210",
  "gender": "male",
  "designation": "Talent Acquisition Manager",
  "department": "Human Resources"
}
```

Response: updated recruiter object.

## 7.3 Update company information

`PUT /recruiter/company` — Recruiter — `200`

Request:

```json
{
  "company_name": "TechNova Solutions",
  "industry": "IT Services & Consulting",
  "website": "https://technova.example",
  "company_email": "hr@technova.example",
  "company_phone": "+919876543211",
  "city": "Rajkot",
  "full_address": "Business Park, Rajkot, Gujarat, India",
  "description": "We build web and mobile software.",
  "company_size": "11-50",
  "founded_year": 2018
}
```

Response: updated company object.

Do not allow the recruiter to change `approval_status` through this endpoint.

## 7.4 Upload company logo

`POST /recruiter/company/logo` — Recruiter — `200` — multipart

Field: `company_logo`.

Response:

```json
{
  "success": true,
  "message": "Company logo updated successfully.",
  "data": {
    "logo_url": "https://host/storage/company-logos/generated-logo.png"
  }
}
```

## 7.5 Delete company logo

`DELETE /recruiter/company/logo` — Recruiter — `200`

Response:

```json
{
  "success": true,
  "message": "Company logo removed successfully.",
  "data": {
    "logo_url": null
  }
}
```

---

# 8. Recruiter dashboard and job management APIs

## 8.1 Recruiter dashboard

`GET /recruiter/dashboard` — Recruiter — `200`

Response:

```json
{
  "success": true,
  "message": "Recruiter dashboard retrieved successfully.",
  "data": {
    "total_jobs": 12,
    "active_jobs": 8,
    "closed_jobs": 3,
    "recent_applications": [
      {
        "application_id": 101,
        "candidate": {
          "user_id": 20,
          "full_name": "Rahul Patel",
          "profile_photo_url": null,
          "headline": "Flutter Developer"
        },
        "job": {
          "job_id": 15,
          "job_title": "Flutter Developer"
        },
        "application_status": "new",
        "applied_at": "2026-11-28T10:30:00Z"
      }
    ]
  }
}
```

All counts and recent records must be scoped to the authenticated recruiter's company/jobs.

## 8.2 List own jobs

`GET /recruiter/jobs` — Recruiter — `200`

Query: `status=all|active|closed|draft|paused`, `search`, `page`, `per_page`.

Response:

```json
{
  "success": true,
  "message": "Recruiter jobs retrieved successfully.",
  "data": [
    {
      "job_id": 15,
      "job_title": "Flutter Developer",
      "location": "Ahmedabad, India",
      "salary_min": 500000,
      "salary_max": 800000,
      "salary_currency": "INR",
      "salary_period": "yearly",
      "job_status": "active",
      "application_count": 25,
      "posted_at": "2026-11-28T10:30:00Z"
    }
  ],
  "meta": {
    "current_page": 1,
    "last_page": 1,
    "per_page": 10,
    "total": 1
  }
}
```

## 8.3 Create job

`POST /recruiter/jobs` — Recruiter — `201`

Request:

```json
{
  "job_title": "Flutter Developer",
  "category_id": 1,
  "job_type": "full_time",
  "experience_required": "1-3 years",
  "salary_min": 500000,
  "salary_max": 800000,
  "salary_currency": "INR",
  "salary_period": "yearly",
  "location": "Ahmedabad, India",
  "vacancies": 2,
  "skills": ["Flutter", "Dart", "REST API"],
  "description": "We are looking for a Flutter Developer...",
  "is_featured": false,
  "job_status": "active",
  "expires_at": "2027-01-31T23:59:59Z"
}
```

Response:

```json
{
  "success": true,
  "message": "Job created successfully.",
  "data": {
    "job_id": 16,
    "job_title": "Flutter Developer",
    "category_id": 1,
    "job_type": "full_time",
    "experience_required": "1-3 years",
    "salary_min": 500000,
    "salary_max": 800000,
    "salary_currency": "INR",
    "salary_period": "yearly",
    "location": "Ahmedabad, India",
    "vacancies": 2,
    "skills": ["Flutter", "Dart", "REST API"],
    "description": "We are looking for a Flutter Developer...",
    "job_status": "active",
    "application_count": 0
  }
}
```

Set `company_id` and `posted_by_user_id` from authenticated recruiter context, not request body. Resolve/create skill records and sync `job_skills`.

## 8.4 View own job details

`GET /recruiter/jobs/{job_id}` — Recruiter — `200`

Response: full job fields, category, skills, company summary, status, dates, and application count.

## 8.5 Update own job

`PUT /recruiter/jobs/{job_id}` — Recruiter — `200`

Request: same editable fields as create job (all fields optional for partial update if using PATCH; use PUT as complete replacement or support PATCH consistently).

Response: updated job object.

Return `404` or `403` if job does not belong to recruiter.

## 8.6 Change job status

`PATCH /recruiter/jobs/{job_id}/status` — Recruiter — `200`

Request:

```json
{
  "job_status": "closed"
}
```

Response:

```json
{
  "success": true,
  "message": "Job status updated successfully.",
  "data": {
    "job_id": 15,
    "job_status": "closed"
  }
}
```

Allowed: `draft`, `active`, `closed`, `paused`. Closed/paused jobs cannot accept new applications.

## 8.7 Delete own job

`DELETE /recruiter/jobs/{job_id}` — Recruiter — `200`

Response:

```json
{
  "success": true,
  "message": "Job deleted successfully.",
  "data": null
}
```

Prefer soft deletion if the existing Laravel project uses soft deletes. Do not cascade-delete historical applications unintentionally. If using the provided SQL schema as-is, review FK behavior before implementing permanent deletion; closing a job is safer when applications exist.

---

# 9. Recruiter application management APIs

## 9.1 List applications for own jobs

`GET /recruiter/applications` — Recruiter — `200`

Query:
- `status=all|new|shortlisted|interview|selected|rejected|hired`
- `job_id` (optional)
- `search` (candidate name/job title)
- `page`, `per_page`

Response:

```json
{
  "success": true,
  "message": "Applications retrieved successfully.",
  "data": [
    {
      "application_id": 101,
      "application_status": "new",
      "applied_at": "2026-11-28T10:30:00Z",
      "candidate": {
        "user_id": 20,
        "full_name": "Rahul Patel",
        "headline": "Flutter Developer",
        "profile_photo_url": null,
        "highest_education": "B.Tech",
        "experience_summary": "2 years"
      },
      "job": {
        "job_id": 15,
        "job_title": "Flutter Developer"
      },
      "resume": {
        "resume_id": 7,
        "file_name": "Rahul_Patel_Resume.pdf"
      }
    }
  ],
  "meta": {
    "current_page": 1,
    "last_page": 4,
    "per_page": 10,
    "total": 32
  }
}
```

## 9.2 View application/candidate details

`GET /recruiter/applications/{application_id}` — Recruiter — `200`

Response:

```json
{
  "success": true,
  "message": "Application details retrieved successfully.",
  "data": {
    "application_id": 101,
    "application_status": "new",
    "applied_at": "2026-11-28T10:30:00Z",
    "cover_letter": "I am interested in this position...",
    "candidate": {
      "user_id": 20,
      "full_name": "Rahul Patel",
      "email": "rahul@example.com",
      "phone": "+919876543210",
      "location": "Ahmedabad, Gujarat, India",
      "headline": "Flutter Developer",
      "about_me": "Software developer...",
      "skills": ["Flutter", "Dart", "Firebase"],
      "educations": [
        {
          "education_level": "Bachelor's Degree",
          "degree_major": "B.Tech in Computer Engineering",
          "school_university": "GTU",
          "start_year": 2017,
          "end_year": 2021
        }
      ],
      "work_experiences": [
        {
          "job_title": "Flutter Developer",
          "company_name": "Tech Solutions",
          "location": "Ahmedabad",
          "start_date": "2022-01-01",
          "end_date": null,
          "currently_working": true,
          "description": "Mobile application development"
        }
      ]
    },
    "job": {
      "job_id": 15,
      "job_title": "Flutter Developer"
    },
    "resume": {
      "resume_id": 7,
      "file_name": "Rahul_Patel_Resume.pdf",
      "file_type": "pdf",
      "file_size_bytes": 1258291,
      "download_url": "https://host/api/v1/resumes/7/download"
    },
    "status_history": []
  }
}
```

Only expose candidate email/phone and private resume download to the recruiter who owns the job/application. Do not return password or internal storage path.

## 9.3 Shortlist applicant

`POST /recruiter/applications/{application_id}/shortlist` — Recruiter — `200`

Request:

```json
{
  "remarks": "Profile matches the required skills."
}
```

Response:

```json
{
  "success": true,
  "message": "Candidate shortlisted successfully.",
  "data": {
    "application_id": 101,
    "application_status": "shortlisted"
  }
}
```

Update application and insert status history in one transaction.

## 9.4 Reject applicant

`POST /recruiter/applications/{application_id}/reject` — Recruiter — `200`

Request:

```json
{
  "remarks": "Required experience does not match."
}
```

Response:

```json
{
  "success": true,
  "message": "Application rejected successfully.",
  "data": {
    "application_id": 101,
    "application_status": "rejected"
  }
}
```

## 9.5 Change application status

`PATCH /recruiter/applications/{application_id}/status` — Recruiter — `200`

Request:

```json
{
  "application_status": "selected",
  "remarks": "Selected after interview."
}
```

Response:

```json
{
  "success": true,
  "message": "Application status updated successfully.",
  "data": {
    "application_id": 101,
    "application_status": "selected"
  }
}
```

Validate allowed transitions and append history. Use this endpoint for `selected` or `hired` and other supported states; keep the shortlist/reject endpoints as convenient action endpoints for the UI.

## 9.6 Download candidate resume

`GET /recruiter/applications/{application_id}/resume` — Recruiter — file response / signed URL — `200`

Response if returning JSON URL:

```json
{
  "success": true,
  "message": "Resume download link generated successfully.",
  "data": {
    "download_url": "https://host/temporary-private-download-url",
    "expires_in_seconds": 300
  }
}
```

Authorize recruiter ownership before streaming or creating a short-lived signed URL.

---

# 10. Interview APIs

## 10.1 Schedule interview

`POST /recruiter/applications/{application_id}/interviews` — Recruiter — `201`

Request:

```json
{
  "interview_date": "2026-12-05",
  "interview_time": "11:30:00",
  "interview_platform": "online",
  "meeting_link_or_location": "https://meet.example.com/room/abc"
}
```

Response:

```json
{
  "success": true,
  "message": "Interview scheduled successfully.",
  "data": {
    "interview_id": 8,
    "application_id": 101,
    "interview_date": "2026-12-05",
    "interview_time": "11:30:00",
    "interview_platform": "online",
    "meeting_link_or_location": "https://meet.example.com/room/abc",
    "interview_status": "scheduled"
  }
}
```

Create interview, update application status to `interview`, and insert status history transactionally.

## 10.2 List interviews for recruiter

`GET /recruiter/interviews` — Recruiter — `200`

Query: `status`, `from_date`, `to_date`, `page`, `per_page`.

Response: paginated interviews with candidate name, job title, interview date/time, platform, and status.

## 10.3 View interview

`GET /recruiter/interviews/{interview_id}` — Recruiter — `200`

Response: full interview details plus application, candidate, and job summary.

## 10.4 Update/reschedule interview

`PUT /recruiter/interviews/{interview_id}` — Recruiter — `200`

Request:

```json
{
  "interview_date": "2026-12-06",
  "interview_time": "14:00:00",
  "interview_platform": "online",
  "meeting_link_or_location": "https://meet.example.com/room/new",
  "interview_status": "rescheduled"
}
```

Response: updated interview object.

## 10.5 Mark interview completed

`PATCH /recruiter/interviews/{interview_id}/complete` — Recruiter — `200`

Request:

```json
{
  "interviewer_notes": "Technical interview completed."
}
```

Response:

```json
{
  "success": true,
  "message": "Interview marked as completed.",
  "data": {
    "interview_id": 8,
    "interview_status": "completed"
  }
}
```

## 10.6 Cancel interview

`PATCH /recruiter/interviews/{interview_id}/cancel` — Recruiter — `200`

Request:

```json
{
  "reason": "Candidate requested a new date."
}
```

Response:

```json
{
  "success": true,
  "message": "Interview cancelled successfully.",
  "data": {
    "interview_id": 8,
    "interview_status": "cancelled"
  }
}
```

Do not delete the interview row. If a new date is agreed, create/update a rescheduled interview according to the product's interview-history policy.

## 10.7 List interviews for job seeker

`GET /my-interviews` — Job Seeker — `200`

Query: `status`, `upcoming=true|false`, `page`, `per_page`.

Response: only interviews connected to the authenticated seeker's applications, including job/company summary and meeting information.

---

# 11. Job seeker profile APIs

## 11.1 Get complete seeker profile

`GET /seeker/profile` — Job Seeker — `200`

Response:

```json
{
  "success": true,
  "message": "Profile retrieved successfully.",
  "data": {
    "user": {
      "user_id": 1,
      "first_name": "Dhara",
      "last_name": "Desai",
      "email": "dhara@example.com",
      "phone": "+919876543210",
      "location": "Rajkot, Gujarat, India",
      "profile_photo_url": null
    },
    "profile": {
      "headline": "Flutter Developer",
      "about_me": "Passionate software developer...",
      "current_job_title": "Flutter Developer",
      "desired_job_title": "Senior Flutter Developer",
      "experience_level": "intermediate",
      "total_experience_years": 2.0,
      "preferred_location": "Rajkot"
    },
    "skills": [],
    "employment_preferences": ["full_time"],
    "work_experiences": [],
    "educations": [],
    "projects": [],
    "certifications": [],
    "resumes": []
  }
}
```

## 11.2 Update seeker professional profile

`PUT /seeker/profile` — Job Seeker — `200`

Request:

```json
{
  "headline": "Flutter Developer",
  "about_me": "Passionate software developer...",
  "current_job_title": "Flutter Developer",
  "desired_job_title": "Senior Flutter Developer",
  "experience_level": "intermediate",
  "total_experience_years": 2.0,
  "preferred_location": "Rajkot"
}
```

Response: updated `profile` object.

## 11.3 Replace employment preferences

`PUT /seeker/employment-preferences` — Job Seeker — `200`

Request:

```json
{
  "employment_types": ["full_time", "part_time", "contract", "freelance"]
}
```

Response:

```json
{
  "success": true,
  "message": "Employment preferences updated successfully.",
  "data": {
    "employment_types": ["full_time", "part_time", "contract", "freelance"]
  }
}
```

Allowed values follow `job_type` values except `remote` should be treated consistently: either allow it as a preference or represent remote as a work arrangement. The SQL enum currently includes `remote`; keep API and DB aligned.

## 11.4 List skill catalogue

`GET /skills` — Authenticated — `200`

Query: `search`, `page`, `per_page`.

Response:

```json
{
  "success": true,
  "message": "Skills retrieved successfully.",
  "data": [
    {
      "skill_id": 1,
      "skill_name": "Flutter"
    },
    {
      "skill_id": 2,
      "skill_name": "Dart"
    }
  ]
}
```

## 11.5 Replace seeker's skills

`PUT /seeker/skills` — Job Seeker — `200`

Request:

```json
{
  "skills": [
    {"skill_name": "Flutter", "proficiency_level": "advanced"},
    {"skill_name": "Dart", "proficiency_level": "intermediate"},
    {"skill_name": "REST API", "proficiency_level": "intermediate"}
  ]
}
```

Response:

```json
{
  "success": true,
  "message": "Skills updated successfully.",
  "data": {
    "skills": [
      {"skill_id": 1, "skill_name": "Flutter", "proficiency_level": "advanced"},
      {"skill_id": 2, "skill_name": "Dart", "proficiency_level": "intermediate"}
    ]
  }
}
```

Resolve skill names to shared `skills` rows and sync `user_skills`. Do not create duplicate skill names.

---

# 12. Education APIs

All education endpoints are Job Seeker only.

## 12.1 List education

`GET /seeker/educations` — `200`

Response: array of education objects with `education_id`, `education_level`, `degree_major`, `school_university`, `start_year`, `end_year`, and `grade`.

## 12.2 Add education

`POST /seeker/educations` — `201`

Request:

```json
{
  "education_level": "Bachelor's Degree",
  "degree_major": "B.Tech in Computer Engineering",
  "school_university": "RK University",
  "start_year": 2022,
  "end_year": 2026,
  "grade": "8.72 CGPA"
}
```

Response: created education object including `education_id`.

## 12.3 Update education

`PUT /seeker/educations/{education_id}` — `200`

Request: same fields as add education.

Response: updated education object.

## 12.4 Delete education

`DELETE /seeker/educations/{education_id}` — `200`

Response:

```json
{
  "success": true,
  "message": "Education deleted successfully.",
  "data": null
}
```

Only operate on records owned by the authenticated seeker.

---

# 13. Work experience APIs

All work-experience endpoints are Job Seeker only.

## 13.1 List work experiences

`GET /seeker/experiences` — `200`

Response: array of work experience objects.

## 13.2 Add work experience

`POST /seeker/experiences` — `201`

Request:

```json
{
  "job_title": "Flutter Developer",
  "company_name": "Tech Solutions",
  "location": "Rajkot",
  "start_date": "2024-01-01",
  "end_date": null,
  "currently_working": true,
  "description": "Developing Flutter mobile applications."
}
```

Response: created experience object with `experience_id`.

## 13.3 Update work experience

`PUT /seeker/experiences/{experience_id}` — `200`

Request: same fields as add.

Response: updated experience object.

## 13.4 Delete work experience

`DELETE /seeker/experiences/{experience_id}` — `200`

Response:

```json
{
  "success": true,
  "message": "Work experience deleted successfully.",
  "data": null
}
```

---

# 14. Resume APIs

Resume UI accepts PDF, DOC, DOCX up to 5 MB.

## 14.1 List own resumes

`GET /seeker/resumes` — Job Seeker — `200`

Response:

```json
{
  "success": true,
  "message": "Resumes retrieved successfully.",
  "data": [
    {
      "resume_id": 7,
      "file_name": "Dhara_Resume.pdf",
      "file_type": "pdf",
      "file_size_bytes": 1258291,
      "ats_score": null,
      "is_primary": true,
      "uploaded_at": "2026-11-28T10:30:00Z",
      "preview_url": "https://host/api/v1/seeker/resumes/7/preview",
      "download_url": "https://host/api/v1/seeker/resumes/7/download"
    }
  ]
}
```

Do not expose raw `file_path`. `ats_score` stays `null` unless a real scoring service calculates it.

## 14.2 Upload resume

`POST /seeker/resumes` — Job Seeker — `201` — multipart

Fields:
- `resume` — required file, PDF/DOC/DOCX, max 5120 KB.
- `is_primary` — optional boolean.

Response:

```json
{
  "success": true,
  "message": "Resume uploaded successfully.",
  "data": {
    "resume_id": 8,
    "file_name": "Dhara_Resume_2026.pdf",
    "file_type": "pdf",
    "file_size_bytes": 1258291,
    "ats_score": null,
    "is_primary": false,
    "uploaded_at": "2026-11-28T10:30:00Z"
  }
}
```

If `is_primary=true`, clear any previous primary resume in the same transaction.

## 14.3 Set primary resume

`PATCH /seeker/resumes/{resume_id}/primary` — Job Seeker — `200`

Request: no body.

Response:

```json
{
  "success": true,
  "message": "Primary resume updated successfully.",
  "data": {
    "resume_id": 8,
    "is_primary": true
  }
}
```

## 14.4 Preview resume

`GET /seeker/resumes/{resume_id}/preview` — Job Seeker — file/stream — `200`

Return an authorized inline file response or short-lived URL. Only owner may preview through this route.

## 14.5 Download own resume

`GET /seeker/resumes/{resume_id}/download` — Job Seeker — file/stream — `200`

Return an authorized attachment response or short-lived URL.

## 14.6 Delete own resume

`DELETE /seeker/resumes/{resume_id}` — Job Seeker — `200`

Response:

```json
{
  "success": true,
  "message": "Resume deleted successfully.",
  "data": null
}
```

If applications reference the resume, preserve application history; set `applications.resume_id` to null (as the provided schema FK specifies) before deleting the resume record/file.

## 14.7 Recruiter resume preview/download

Use `GET /recruiter/applications/{application_id}/resume` defined in section 9.6. Do not let a recruiter call the seeker-owned resume endpoint.

---

# 15. Project APIs

All project endpoints are Job Seeker only.

## 15.1 List projects

`GET /seeker/projects` — `200`

Response:

```json
{
  "success": true,
  "message": "Projects retrieved successfully.",
  "data": [
    {
      "project_id": 3,
      "project_title": "JobNest Mobile App",
      "category": "Mobile App",
      "user_role": "Lead Developer",
      "is_ongoing": false,
      "start_month": 1,
      "start_year": 2023,
      "end_month": 12,
      "end_year": 2024,
      "description": "A job portal application built with Flutter...",
      "project_url": "https://example.com/project",
      "technologies": ["Flutter", "Dart", "Firebase", "Riverpod"]
    }
  ]
}
```

## 15.2 Add project

`POST /seeker/projects` — `201`

Request:

```json
{
  "project_title": "JobNest Mobile App",
  "category": "Mobile App",
  "user_role": "Lead Developer",
  "is_ongoing": false,
  "start_month": 1,
  "start_year": 2023,
  "end_month": 12,
  "end_year": 2024,
  "description": "A job portal application built with Flutter...",
  "project_url": "https://example.com/project",
  "technologies": ["Flutter", "Dart", "Firebase", "Riverpod"]
}
```

Response: created project object with `project_id` and technologies array.

## 15.3 View project

`GET /seeker/projects/{project_id}` — `200`

Response: full project object as defined in 15.1.

## 15.4 Update project

`PUT /seeker/projects/{project_id}` — `200`

Request: same fields as add project.

Response: updated project object.

## 15.5 Delete project

`DELETE /seeker/projects/{project_id}` — `200`

Response:

```json
{
  "success": true,
  "message": "Project deleted successfully.",
  "data": null
}
```

---

# 16. Certification APIs

All certification endpoints are Job Seeker only. Certificate fields are a minimal proposed contract because the reference shows a Certificates entry point but not a complete certificate form.

## 16.1 List certifications

`GET /seeker/certifications` — `200`

Response: array of certification objects containing `certification_id`, `certification_name`, `issuing_organization`, `issue_date`, `expiry_date`, `credential_id`, `credential_url`, and optional file URL.

## 16.2 Add certification

`POST /seeker/certifications` — `201`

Request:

```json
{
  "certification_name": "Flutter Development",
  "issuing_organization": "Example Academy",
  "issue_date": "2025-06-01",
  "expiry_date": null,
  "credential_id": "CERT-12345",
  "credential_url": "https://example.com/verify/CERT-12345"
}
```

Response: created certification object with `certification_id`.

## 16.3 Update certification

`PUT /seeker/certifications/{certification_id}` — `200`

Request: same fields as add certification.

Response: updated certification object.

## 16.4 Upload/replace certificate file

`POST /seeker/certifications/{certification_id}/file` — `200` — multipart

Field: `certificate_file`.

Response:

```json
{
  "success": true,
  "message": "Certificate file uploaded successfully.",
  "data": {
    "certification_id": 4,
    "certificate_file_url": "https://host/api/v1/seeker/certifications/4/file"
  }
}
```

## 16.5 Delete certification

`DELETE /seeker/certifications/{certification_id}` — `200`

Response:

```json
{
  "success": true,
  "message": "Certification deleted successfully.",
  "data": null
}
```

---

# 17. Endpoint inventory for implementation

This is the complete endpoint checklist described in this document.

| # | Method | Endpoint | Access |
|---:|---|---|---|
| 1 | POST | `/auth/register/job-seeker` | Guest |
| 2 | POST | `/auth/register/recruiter` | Guest |
| 3 | POST | `/auth/login` | Guest |
| 4 | POST | `/auth/logout` | Auth |
| 5 | POST | `/auth/logout-all` | Auth |
| 6 | POST | `/auth/forgot-password/send-otp` | Guest |
| 7 | POST | `/auth/forgot-password/verify-otp` | Guest |
| 8 | POST | `/auth/forgot-password/reset` | Guest |
| 9 | GET | `/me` | Auth |
| 10 | PUT | `/me` | Auth |
| 11 | POST | `/me/profile-photo` | Auth |
| 12 | DELETE | `/me/profile-photo` | Auth |
| 13 | GET | `/job-categories` | Public |
| 14 | GET | `/jobs` | Public/optional auth |
| 15 | GET | `/jobs/featured` | Public |
| 16 | GET | `/jobs/recent` | Public |
| 17 | GET | `/jobs/{job_id}` | Public/optional auth |
| 18 | GET | `/seeker/dashboard` | Job Seeker |
| 19 | GET | `/saved-jobs` | Job Seeker |
| 20 | POST | `/jobs/{job_id}/save` | Job Seeker |
| 21 | DELETE | `/jobs/{job_id}/save` | Job Seeker |
| 22 | POST | `/jobs/{job_id}/apply` | Job Seeker |
| 23 | GET | `/my-applications` | Job Seeker |
| 24 | GET | `/my-applications/{application_id}` | Job Seeker |
| 25 | POST | `/my-applications/{application_id}/withdraw` | Job Seeker |
| 26 | GET | `/recruiter/profile` | Recruiter |
| 27 | PUT | `/recruiter/profile` | Recruiter |
| 28 | PUT | `/recruiter/company` | Recruiter |
| 29 | POST | `/recruiter/company/logo` | Recruiter |
| 30 | DELETE | `/recruiter/company/logo` | Recruiter |
| 31 | GET | `/recruiter/dashboard` | Recruiter |
| 32 | GET | `/recruiter/jobs` | Recruiter |
| 33 | POST | `/recruiter/jobs` | Recruiter |
| 34 | GET | `/recruiter/jobs/{job_id}` | Recruiter |
| 35 | PUT | `/recruiter/jobs/{job_id}` | Recruiter |
| 36 | PATCH | `/recruiter/jobs/{job_id}/status` | Recruiter |
| 37 | DELETE | `/recruiter/jobs/{job_id}` | Recruiter |
| 38 | GET | `/recruiter/applications` | Recruiter |
| 39 | GET | `/recruiter/applications/{application_id}` | Recruiter |
| 40 | POST | `/recruiter/applications/{application_id}/shortlist` | Recruiter |
| 41 | POST | `/recruiter/applications/{application_id}/reject` | Recruiter |
| 42 | PATCH | `/recruiter/applications/{application_id}/status` | Recruiter |
| 43 | GET | `/recruiter/applications/{application_id}/resume` | Recruiter |
| 44 | POST | `/recruiter/applications/{application_id}/interviews` | Recruiter |
| 45 | GET | `/recruiter/interviews` | Recruiter |
| 46 | GET | `/recruiter/interviews/{interview_id}` | Recruiter |
| 47 | PUT | `/recruiter/interviews/{interview_id}` | Recruiter |
| 48 | PATCH | `/recruiter/interviews/{interview_id}/complete` | Recruiter |
| 49 | PATCH | `/recruiter/interviews/{interview_id}/cancel` | Recruiter |
| 50 | GET | `/my-interviews` | Job Seeker |
| 51 | GET | `/seeker/profile` | Job Seeker |
| 52 | PUT | `/seeker/profile` | Job Seeker |
| 53 | PUT | `/seeker/employment-preferences` | Job Seeker |
| 54 | GET | `/skills` | Auth |
| 55 | PUT | `/seeker/skills` | Job Seeker |
| 56 | GET | `/seeker/educations` | Job Seeker |
| 57 | POST | `/seeker/educations` | Job Seeker |
| 58 | PUT | `/seeker/educations/{education_id}` | Job Seeker |
| 59 | DELETE | `/seeker/educations/{education_id}` | Job Seeker |
| 60 | GET | `/seeker/experiences` | Job Seeker |
| 61 | POST | `/seeker/experiences` | Job Seeker |
| 62 | PUT | `/seeker/experiences/{experience_id}` | Job Seeker |
| 63 | DELETE | `/seeker/experiences/{experience_id}` | Job Seeker |
| 64 | GET | `/seeker/resumes` | Job Seeker |
| 65 | POST | `/seeker/resumes` | Job Seeker |
| 66 | PATCH | `/seeker/resumes/{resume_id}/primary` | Job Seeker |
| 67 | GET | `/seeker/resumes/{resume_id}/preview` | Job Seeker |
| 68 | GET | `/seeker/resumes/{resume_id}/download` | Job Seeker |
| 69 | DELETE | `/seeker/resumes/{resume_id}` | Job Seeker |
| 70 | GET | `/seeker/projects` | Job Seeker |
| 71 | POST | `/seeker/projects` | Job Seeker |
| 72 | GET | `/seeker/projects/{project_id}` | Job Seeker |
| 73 | PUT | `/seeker/projects/{project_id}` | Job Seeker |
| 74 | DELETE | `/seeker/projects/{project_id}` | Job Seeker |
| 75 | GET | `/seeker/certifications` | Job Seeker |
| 76 | POST | `/seeker/certifications` | Job Seeker |
| 77 | PUT | `/seeker/certifications/{certification_id}` | Job Seeker |
| 78 | POST | `/seeker/certifications/{certification_id}/file` | Job Seeker |
| 79 | DELETE | `/seeker/certifications/{certification_id}` | Job Seeker |

Total: **79 endpoint operations** (some may share controller methods).

---

# 18. SQL schema alignment notes for the Laravel developer

Use the supplied `jobnest_database.sql` as the intended schema baseline. Do not silently rename columns or create parallel tables.

Important mappings:
- `users.password_hash` stores the Laravel hashed password. Configure the User model's password field mapping appropriately, or change the schema consistently to Laravel's conventional `password` column before implementation.
- `users.user_id` is the primary key; configure the Eloquent model primary key and authentication model accordingly.
- `companies.recruiter_user_id` identifies company ownership.
- `jobs.posted_by_user_id` and `jobs.company_id` are assigned server-side.
- `jobs.job_status` uses `draft`, `active`, `closed`, `paused`.
- `applications.application_status` uses `new`, `shortlisted`, `interview`, `selected`, `rejected`, `hired`, `withdrawn`.
- `applications.applicant_user_id` is always the authenticated seeker on apply.
- `resumes.file_path`, `companies.logo_path`, `users.profile_photo`, and `certifications.certificate_file_path` store relative paths, not public URLs.
- `application_status_history` records every application status change.
- `interviews` belongs to an application and the scheduling recruiter.
- `skills` is shared between candidate skills and job required skills.

### Schema gaps / decisions to resolve before production

1. **Recruiter multiple companies:** SQL supports multiple companies per recruiter, but the initial UI may show one company. Decide whether Flutter should select a company when posting a job.
2. **Company approval:** SQL defaults to `pending`; decide whether pending recruiters may post jobs or only submit company details.
3. **Resume application retention:** SQL uses `ON DELETE SET NULL` for application resume. Ensure the API handles deleting a resume already used by an application.
4. **OTP reset token:** `password_reset_otps` has OTP hash/expiry/verified/used fields but no separate reset-token column. Implement a secure short-lived reset token in Laravel cache or add a dedicated column/table; do not store a plain reset token.
5. **Project month/year:** SQL stores month and year separately. Validate month 1–12 and require end date only when not ongoing.
6. **Experience level:** SQL column is a string; define allowed values in Laravel validation and keep them consistent with Flutter dropdown values.
7. **Application status transition:** SQL enum lists values but does not enforce transition rules. Enforce transitions in a service/policy and add history transactionally.
8. **Soft deletion:** SQL does not define `deleted_at` columns. If soft deletes are required, add them through migrations and ensure query scopes are consistent.
9. **ATS score:** UI sample displays a score, but no ATS provider is specified. Keep nullable and do not invent a score.
10. **Certificate form:** The supplied PDF shows the Certificates entry point but not the full form. Implement only the minimal fields listed in the PRD unless the UI is updated.

---

# 19. Required Laravel implementation quality

- Use `routes/api.php` and group routes under `v1`.
- Use `auth:sanctum` and role middleware.
- Use Form Request classes for validation.
- Use API Resource classes for stable response shapes.
- Use Eloquent relationships and eager loading.
- Use DB transactions for multi-table operations.
- Use Policies for record ownership.
- Use Laravel Storage for file uploads/downloads.
- Add rate limits to login, OTP send, and OTP verify.
- Add feature tests for every route group: success, validation, unauthorized, wrong role, and wrong owner.
- Keep response property names exactly aligned with this document.
- Do not build or change Flutter UI as part of backend implementation.
- Do not seed fake user, recruiter, job, candidate, or application records in production. Seed only the job-category catalogue and optional standard skill catalogue.
