-- ============================================================
-- JobNest Database
-- MySQL 8.0+
-- Designed from the 41-page JobNest Flutter UI reference PDF
-- Backend target: Laravel API + MySQL
-- ============================================================

CREATE DATABASE IF NOT EXISTS jobnest_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE jobnest_db;

-- Safe setup: existing tables are not dropped, so existing data is preserved.

-- ------------------------------------------------------------
-- 1. USERS: common authentication/account table for both roles
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS users (
    user_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    role ENUM('job_seeker', 'recruiter', 'admin') NOT NULL DEFAULT 'job_seeker',
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(191) NOT NULL UNIQUE,
    phone VARCHAR(25) NULL,
    password_hash VARCHAR(255) NOT NULL,
    gender ENUM('male', 'female', 'other', 'prefer_not_to_say') NULL,
    profile_photo VARCHAR(500) NULL,
    location VARCHAR(255) NULL,
    terms_accepted_at DATETIME NULL,
    email_verified_at DATETIME NULL,
    account_status ENUM('active', 'inactive', 'blocked') NOT NULL DEFAULT 'active',
    last_login_at DATETIME NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_users_role (role),
    INDEX idx_users_status (account_status)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 2. RECRUITER PROFILE
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS recruiter_profiles (
    recruiter_profile_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NOT NULL UNIQUE,
    designation VARCHAR(150) NULL,
    department VARCHAR(150) NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_recruiter_profile_user
        FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 3. COMPANIES: recruiter company registration and profile
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS companies (
    company_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    recruiter_user_id BIGINT UNSIGNED NOT NULL,
    company_name VARCHAR(200) NOT NULL,
    industry VARCHAR(150) NULL,
    website VARCHAR(255) NULL,
    company_email VARCHAR(191) NULL,
    company_phone VARCHAR(25) NULL,
    city VARCHAR(100) NULL,
    full_address TEXT NULL,
    description TEXT NULL,
    logo_path VARCHAR(500) NULL,
    company_size VARCHAR(80) NULL,
    founded_year YEAR NULL,
    approval_status ENUM('pending', 'approved', 'rejected') NOT NULL DEFAULT 'pending',
    company_status ENUM('active', 'inactive') NOT NULL DEFAULT 'active',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_company_recruiter
        FOREIGN KEY (recruiter_user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    INDEX idx_companies_name (company_name),
    INDEX idx_companies_industry (industry)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 4. JOB SEEKER PROFILE: personal/professional profile details
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS job_seeker_profiles (
    user_id BIGINT UNSIGNED PRIMARY KEY,
    headline VARCHAR(200) NULL,
    about_me TEXT NULL,
    current_job_title VARCHAR(150) NULL,
    desired_job_title VARCHAR(150) NULL,
    experience_level VARCHAR(100) NULL,
    total_experience_years DECIMAL(4,1) NULL,
    preferred_location VARCHAR(255) NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_seeker_profile_user
        FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 5. SKILLS and user skills
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS skills (
    skill_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    skill_name VARCHAR(100) NOT NULL UNIQUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS user_skills (
    user_skill_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NOT NULL,
    skill_id BIGINT UNSIGNED NOT NULL,
    proficiency_level ENUM('beginner', 'intermediate', 'advanced', 'expert') NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_user_skills_user
        FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    CONSTRAINT fk_user_skills_skill
        FOREIGN KEY (skill_id) REFERENCES skills(skill_id) ON DELETE CASCADE,
    UNIQUE KEY uq_user_skill (user_id, skill_id)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 6. JOB SEEKER EMPLOYMENT PREFERENCES
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS user_employment_preferences (
    preference_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NOT NULL,
    employment_type ENUM('full_time', 'part_time', 'contract', 'freelance', 'internship', 'remote') NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_employment_preference_user
        FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    UNIQUE KEY uq_user_employment_type (user_id, employment_type)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 7. WORK EXPERIENCE
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS work_experiences (
    experience_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NOT NULL,
    job_title VARCHAR(150) NOT NULL,
    company_name VARCHAR(200) NOT NULL,
    location VARCHAR(255) NULL,
    start_date DATE NULL,
    end_date DATE NULL,
    currently_working BOOLEAN NOT NULL DEFAULT FALSE,
    description TEXT NULL,
    display_order INT NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_experience_user
        FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    INDEX idx_experience_user (user_id)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 8. EDUCATION
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS educations (
    education_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NOT NULL,
    education_level VARCHAR(100) NULL,
    degree_major VARCHAR(200) NOT NULL,
    school_university VARCHAR(200) NOT NULL,
    start_year YEAR NULL,
    end_year YEAR NULL,
    grade VARCHAR(50) NULL,
    display_order INT NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_education_user
        FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    INDEX idx_education_user (user_id)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 9. PROJECTS and technologies used in projects
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS projects (
    project_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NOT NULL,
    project_title VARCHAR(200) NOT NULL,
    category VARCHAR(100) NULL,
    user_role VARCHAR(150) NOT NULL,
    is_ongoing BOOLEAN NOT NULL DEFAULT FALSE,
    start_month TINYINT UNSIGNED NULL,
    start_year YEAR NULL,
    end_month TINYINT UNSIGNED NULL,
    end_year YEAR NULL,
    description TEXT NOT NULL,
    project_url VARCHAR(500) NULL,
    display_order INT NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_project_user
        FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    INDEX idx_projects_user (user_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS project_technologies (
    project_technology_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    project_id BIGINT UNSIGNED NOT NULL,
    technology_name VARCHAR(100) NOT NULL,
    CONSTRAINT fk_project_technology_project
        FOREIGN KEY (project_id) REFERENCES projects(project_id) ON DELETE CASCADE,
    UNIQUE KEY uq_project_technology (project_id, technology_name)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 10. CERTIFICATIONS
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS certifications (
    certification_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NOT NULL,
    certification_name VARCHAR(200) NOT NULL,
    issuing_organization VARCHAR(200) NULL,
    issue_date DATE NULL,
    expiry_date DATE NULL,
    credential_id VARCHAR(150) NULL,
    credential_url VARCHAR(500) NULL,
    certificate_file_path VARCHAR(500) NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_certification_user
        FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 11. RESUMES: multiple uploaded resumes and primary resume
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS resumes (
    resume_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NOT NULL,
    file_name VARCHAR(255) NOT NULL,
    file_path VARCHAR(500) NOT NULL,
    file_type ENUM('pdf', 'doc', 'docx') NOT NULL,
    file_size_bytes BIGINT UNSIGNED NULL,
    ats_score DECIMAL(5,2) NULL,
    is_primary BOOLEAN NOT NULL DEFAULT FALSE,
    uploaded_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_resume_user
        FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    INDEX idx_resumes_user (user_id),
    INDEX idx_resumes_primary (user_id, is_primary)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 12. JOB CATEGORIES
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS job_categories (
    category_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(120) NOT NULL UNIQUE,
    description VARCHAR(500) NULL,
    icon_name VARCHAR(100) NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 13. JOBS: add/edit/manage jobs and job listing screens
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS jobs (
    job_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    company_id BIGINT UNSIGNED NOT NULL,
    posted_by_user_id BIGINT UNSIGNED NOT NULL,
    category_id BIGINT UNSIGNED NULL,
    job_title VARCHAR(200) NOT NULL,
    job_type ENUM('full_time', 'part_time', 'contract', 'freelance', 'internship', 'remote') NOT NULL,
    experience_required VARCHAR(100) NULL,
    salary_min DECIMAL(14,2) NULL,
    salary_max DECIMAL(14,2) NULL,
    salary_currency CHAR(3) NOT NULL DEFAULT 'INR',
    salary_period ENUM('hourly', 'monthly', 'yearly') NOT NULL DEFAULT 'yearly',
    location VARCHAR(255) NULL,
    vacancies INT UNSIGNED NOT NULL DEFAULT 1,
    description LONGTEXT NOT NULL,
    is_featured BOOLEAN NOT NULL DEFAULT FALSE,
    job_status ENUM('draft', 'active', 'closed', 'paused') NOT NULL DEFAULT 'active',
    posted_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    expires_at DATETIME NULL,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_job_company
        FOREIGN KEY (company_id) REFERENCES companies(company_id) ON DELETE CASCADE,
    CONSTRAINT fk_job_poster
        FOREIGN KEY (posted_by_user_id) REFERENCES users(user_id) ON DELETE RESTRICT,
    CONSTRAINT fk_job_category
        FOREIGN KEY (category_id) REFERENCES job_categories(category_id) ON DELETE SET NULL,
    INDEX idx_jobs_status (job_status),
    INDEX idx_jobs_featured (is_featured),
    INDEX idx_jobs_category (category_id),
    INDEX idx_jobs_location (location),
    INDEX idx_jobs_posted_at (posted_at),
    FULLTEXT KEY ft_jobs_search (job_title, description, location)
) ENGINE=InnoDB;

-- Skills required for a job (many-to-many)
CREATE TABLE IF NOT EXISTS job_skills (
    job_skill_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    job_id BIGINT UNSIGNED NOT NULL,
    skill_id BIGINT UNSIGNED NOT NULL,
    CONSTRAINT fk_job_skills_job
        FOREIGN KEY (job_id) REFERENCES jobs(job_id) ON DELETE CASCADE,
    CONSTRAINT fk_job_skills_skill
        FOREIGN KEY (skill_id) REFERENCES skills(skill_id) ON DELETE CASCADE,
    UNIQUE KEY uq_job_skill (job_id, skill_id)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 14. SAVED JOBS
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS saved_jobs (
    saved_job_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NOT NULL,
    job_id BIGINT UNSIGNED NOT NULL,
    saved_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_saved_job_user
        FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    CONSTRAINT fk_saved_job_job
        FOREIGN KEY (job_id) REFERENCES jobs(job_id) ON DELETE CASCADE,
    UNIQUE KEY uq_saved_user_job (user_id, job_id),
    INDEX idx_saved_user (user_id)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 15. APPLICATIONS: job seeker applies; recruiter reviews candidates
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS applications (
    application_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    job_id BIGINT UNSIGNED NOT NULL,
    applicant_user_id BIGINT UNSIGNED NOT NULL,
    resume_id BIGINT UNSIGNED NULL,
    cover_letter TEXT NULL,
    application_status ENUM(
        'new', 'shortlisted', 'interview', 'selected',
        'rejected', 'hired', 'withdrawn'
    ) NOT NULL DEFAULT 'new',
    applied_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    recruiter_notes TEXT NULL,
    CONSTRAINT fk_application_job
        FOREIGN KEY (job_id) REFERENCES jobs(job_id) ON DELETE CASCADE,
    CONSTRAINT fk_application_user
        FOREIGN KEY (applicant_user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    CONSTRAINT fk_application_resume
        FOREIGN KEY (resume_id) REFERENCES resumes(resume_id) ON DELETE SET NULL,
    UNIQUE KEY uq_application_job_user (job_id, applicant_user_id),
    INDEX idx_applications_job_status (job_id, application_status),
    INDEX idx_applications_user (applicant_user_id),
    INDEX idx_applications_applied_at (applied_at)
) ENGINE=InnoDB;

-- Every change in an application's recruitment status is recorded here
CREATE TABLE IF NOT EXISTS application_status_history (
    history_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    application_id BIGINT UNSIGNED NOT NULL,
    old_status ENUM(
        'new', 'shortlisted', 'interview', 'selected',
        'rejected', 'hired', 'withdrawn'
    ) NULL,
    new_status ENUM(
        'new', 'shortlisted', 'interview', 'selected',
        'rejected', 'hired', 'withdrawn'
    ) NOT NULL,
    changed_by_user_id BIGINT UNSIGNED NULL,
    remarks TEXT NULL,
    changed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_status_history_application
        FOREIGN KEY (application_id) REFERENCES applications(application_id) ON DELETE CASCADE,
    CONSTRAINT fk_status_history_user
        FOREIGN KEY (changed_by_user_id) REFERENCES users(user_id) ON DELETE SET NULL,
    INDEX idx_status_history_application (application_id, changed_at)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 16. INTERVIEWS: recruiter scheduling and completion/cancellation
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS interviews (
    interview_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    application_id BIGINT UNSIGNED NOT NULL,
    scheduled_by_user_id BIGINT UNSIGNED NOT NULL,
    interview_date DATE NOT NULL,
    interview_time TIME NOT NULL,
    interview_platform ENUM('online', 'in_person', 'phone', 'other') NOT NULL DEFAULT 'online',
    meeting_link_or_location VARCHAR(1000) NULL,
    interview_status ENUM('scheduled', 'completed', 'cancelled', 'rescheduled', 'no_show')
        NOT NULL DEFAULT 'scheduled',
    interviewer_notes TEXT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_interview_application
        FOREIGN KEY (application_id) REFERENCES applications(application_id) ON DELETE CASCADE,
    CONSTRAINT fk_interview_scheduler
        FOREIGN KEY (scheduled_by_user_id) REFERENCES users(user_id) ON DELETE RESTRICT,
    INDEX idx_interviews_date (interview_date, interview_time),
    INDEX idx_interviews_status (interview_status)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 17. PASSWORD RESET OTP: email -> OTP -> password reset flow
-- Store a hash of the OTP, never the plain OTP.
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS password_reset_otps (
    otp_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NOT NULL,
    otp_hash VARCHAR(255) NOT NULL,
    expires_at DATETIME NOT NULL,
    verified_at DATETIME NULL,
    used_at DATETIME NULL,
    attempts INT UNSIGNED NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_password_otp_user
        FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    INDEX idx_password_otp_user_expiry (user_id, expires_at)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- Initial job categories shown in the UI (can be edited later)
-- ------------------------------------------------------------
INSERT INTO job_categories (category_name, description, icon_name) VALUES
('Technology', 'Software, IT and technology jobs', 'code'),
('Design', 'UI, UX and graphic design jobs', 'palette'),
('Marketing', 'Marketing, branding and advertising jobs', 'campaign'),
('Finance', 'Accounting, banking and finance jobs', 'payments'),
('Sales', 'Sales and business development jobs', 'trending_up'),
('Human Resources', 'Recruitment and HR jobs', 'people'),
('Healthcare', 'Healthcare and medical jobs', 'health'),
('Education', 'Teaching and education jobs', 'school')
ON DUPLICATE KEY UPDATE description = VALUES(description), icon_name = VALUES(icon_name);

-- ============================================================
-- IMPLEMENTATION NOTES
-- 1. Store uploaded files in Laravel storage; save only their
--    relative paths in file_path/logo_path/profile_photo columns.
-- 2. Hash account passwords with Laravel Hash::make().
-- 3. Hash OTP values before saving them in password_reset_otps.
-- 4. A recruiter's company is connected through companies.recruiter_user_id.
-- 5. Job seeker profile sections are separate rows/tables so users
--    can add multiple skills, educations, experiences, projects,
--    certifications and resumes.
-- 6. Use applications.application_status for New, Shortlisted,
--    Interview, Selected, Rejected and Hired filters.
-- 7. The UI's dashboard totals can be calculated from jobs and
--    applications; do not store duplicate counters.
-- 8. This script uses CREATE TABLE IF NOT EXISTS and does not drop
--    existing tables. If a table already exists, review/ALTER it
--    manually to add any missing columns or constraints.
-- 9. Ensure the API checks the user's role and ownership before
--    allowing recruiter/job-seeker operations.
-- ============================================================
