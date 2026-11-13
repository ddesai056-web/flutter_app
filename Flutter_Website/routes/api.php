<?php

use App\Http\Controllers\Api\V1\ApplicationController;
use App\Http\Controllers\Api\V1\AuthController;
use App\Http\Controllers\Api\V1\CertificationController;
use App\Http\Controllers\Api\V1\EducationController;
use App\Http\Controllers\Api\V1\JobCategoryController;
use App\Http\Controllers\Api\V1\JobController;
use App\Http\Controllers\Api\V1\MeController;
use App\Http\Controllers\Api\V1\PasswordResetController;
use App\Http\Controllers\Api\V1\ProjectController;
use App\Http\Controllers\Api\V1\RecruiterApplicationController;
use App\Http\Controllers\Api\V1\RecruiterCompanyController;
use App\Http\Controllers\Api\V1\RecruiterDashboardController;
use App\Http\Controllers\Api\V1\RecruiterInterviewController;
use App\Http\Controllers\Api\V1\RecruiterJobController;
use App\Http\Controllers\Api\V1\RecruiterProfileController;
use App\Http\Controllers\Api\V1\ResumeController;
use App\Http\Controllers\Api\V1\SavedJobController;
use App\Http\Controllers\Api\V1\SeekerDashboardController;
use App\Http\Controllers\Api\V1\SeekerInterviewController;
use App\Http\Controllers\Api\V1\SeekerProfileController;
use App\Http\Controllers\Api\V1\SkillController;
use App\Http\Controllers\Api\V1\WorkExperienceController;
use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| JobNest API v1 Routes
| Base URL: /api/v1
|--------------------------------------------------------------------------
*/

Route::prefix('v1')->group(function () {

    // ------------------------------------------------------------
    // 1. Guest Authentication & Password Reset Routes
    // ------------------------------------------------------------
    Route::prefix('auth')->group(function () {
        Route::post('register/job-seeker', [AuthController::class, 'registerJobSeeker']);
        Route::post('register/recruiter', [AuthController::class, 'registerRecruiter']);
        Route::post('login', [AuthController::class, 'login']);

        // Password Reset
        Route::prefix('forgot-password')->group(function () {
            Route::post('send-otp', [PasswordResetController::class, 'sendOtp']);
            Route::post('verify-otp', [PasswordResetController::class, 'verifyOtp']);
            Route::post('reset', [PasswordResetController::class, 'reset']);
        });

        // Authenticated Auth routes
        Route::middleware('api.auth')->group(function () {
            Route::post('logout', [AuthController::class, 'logout']);
            Route::post('logout-all', [AuthController::class, 'logoutAll']);
        });
    });

    // ------------------------------------------------------------
    // 2. Public / Optional Auth Job Discovery & Categories Routes
    // ------------------------------------------------------------
    Route::get('job-categories', [JobCategoryController::class, 'index']);

    Route::middleware('api.optional_auth')->group(function () {
        Route::get('jobs', [JobController::class, 'index']);
        Route::get('jobs/featured', [JobController::class, 'featured']);
        Route::get('jobs/recent', [JobController::class, 'recent']);
        Route::get('jobs/{job_id}', [JobController::class, 'show'])->whereNumber('job_id');
    });

    // ------------------------------------------------------------
    // 3. Authenticated Common Routes (All roles)
    // ------------------------------------------------------------
    Route::middleware('api.auth')->group(function () {
        // Current user
        Route::get('me', [MeController::class, 'show']);
        Route::put('me', [MeController::class, 'update']);
        Route::put('me/change-password', [MeController::class, 'changePassword']);
        Route::post('me/profile-photo', [MeController::class, 'uploadPhoto']);
        Route::delete('me/profile-photo', [MeController::class, 'deletePhoto']);

        // Shared skill catalogue
        Route::get('skills', [SkillController::class, 'index']);
    });

    // ------------------------------------------------------------
    // 4. Job Seeker Protected Routes
    // ------------------------------------------------------------
    Route::middleware(['api.auth', 'role:job_seeker'])->group(function () {
        // Seeker Dashboard
        Route::get('seeker/dashboard', [SeekerDashboardController::class, 'index']);

        // Saved Jobs
        Route::get('saved-jobs', [SavedJobController::class, 'index']);
        Route::post('jobs/{job_id}/save', [SavedJobController::class, 'store'])->whereNumber('job_id');
        Route::delete('jobs/{job_id}/save', [SavedJobController::class, 'destroy'])->whereNumber('job_id');

        // Applications
        Route::post('jobs/{job_id}/apply', [ApplicationController::class, 'store'])->whereNumber('job_id');
        Route::get('my-applications', [ApplicationController::class, 'index']);
        Route::get('my-applications/{application_id}', [ApplicationController::class, 'show'])->whereNumber('application_id');
        Route::post('my-applications/{application_id}/withdraw', [ApplicationController::class, 'withdraw'])->whereNumber('application_id');

        // Seeker Interviews
        Route::get('my-interviews', [SeekerInterviewController::class, 'index']);

        // Seeker Profile & Preferences
        Route::get('seeker/profile', [SeekerProfileController::class, 'show']);
        Route::put('seeker/profile', [SeekerProfileController::class, 'update']);
        Route::put('seeker/employment-preferences', [SeekerProfileController::class, 'updatePreferences']);
        Route::put('seeker/skills', [SeekerProfileController::class, 'updateSkills']);

        // Educations
        Route::get('seeker/educations', [EducationController::class, 'index']);
        Route::post('seeker/educations', [EducationController::class, 'store']);
        Route::put('seeker/educations/{education_id}', [EducationController::class, 'update'])->whereNumber('education_id');
        Route::delete('seeker/educations/{education_id}', [EducationController::class, 'destroy'])->whereNumber('education_id');

        // Work Experiences
        Route::get('seeker/experiences', [WorkExperienceController::class, 'index']);
        Route::post('seeker/experiences', [WorkExperienceController::class, 'store']);
        Route::put('seeker/experiences/{experience_id}', [WorkExperienceController::class, 'update'])->whereNumber('experience_id');
        Route::delete('seeker/experiences/{experience_id}', [WorkExperienceController::class, 'destroy'])->whereNumber('experience_id');

        // Resumes
        Route::get('seeker/resumes', [ResumeController::class, 'index']);
        Route::post('seeker/resumes', [ResumeController::class, 'store']);
        Route::patch('seeker/resumes/{resume_id}/primary', [ResumeController::class, 'setPrimary'])->whereNumber('resume_id');
        Route::get('seeker/resumes/{resume_id}/preview', [ResumeController::class, 'preview'])->whereNumber('resume_id');
        Route::get('seeker/resumes/{resume_id}/download', [ResumeController::class, 'download'])->whereNumber('resume_id');
        Route::delete('seeker/resumes/{resume_id}', [ResumeController::class, 'destroy'])->whereNumber('resume_id');

        // Projects
        Route::get('seeker/projects', [ProjectController::class, 'index']);
        Route::post('seeker/projects', [ProjectController::class, 'store']);
        Route::get('seeker/projects/{project_id}', [ProjectController::class, 'show'])->whereNumber('project_id');
        Route::put('seeker/projects/{project_id}', [ProjectController::class, 'update'])->whereNumber('project_id');
        Route::delete('seeker/projects/{project_id}', [ProjectController::class, 'destroy'])->whereNumber('project_id');

        // Certifications
        Route::get('seeker/certifications', [CertificationController::class, 'index']);
        Route::post('seeker/certifications', [CertificationController::class, 'store']);
        Route::put('seeker/certifications/{certification_id}', [CertificationController::class, 'update'])->whereNumber('certification_id');
        Route::post('seeker/certifications/{certification_id}/file', [CertificationController::class, 'uploadFile'])->whereNumber('certification_id');
        Route::get('seeker/certifications/{certification_id}/file', [CertificationController::class, 'getFile'])->whereNumber('certification_id');
        Route::delete('seeker/certifications/{certification_id}', [CertificationController::class, 'destroy'])->whereNumber('certification_id');
    });

    // ------------------------------------------------------------
    // 5. Recruiter Protected Routes
    // ------------------------------------------------------------
    Route::middleware(['api.auth', 'role:recruiter'])->group(function () {
        // Recruiter Profile & Company
        Route::get('recruiter/profile', [RecruiterProfileController::class, 'show']);
        Route::put('recruiter/profile', [RecruiterProfileController::class, 'update']);
        Route::put('recruiter/company', [RecruiterCompanyController::class, 'update']);
        Route::post('recruiter/company/logo', [RecruiterCompanyController::class, 'uploadLogo']);
        Route::delete('recruiter/company/logo', [RecruiterCompanyController::class, 'deleteLogo']);

        // Recruiter Dashboard
        Route::get('recruiter/dashboard', [RecruiterDashboardController::class, 'index']);

        // Recruiter Jobs
        Route::get('recruiter/jobs', [RecruiterJobController::class, 'index']);
        Route::post('recruiter/jobs', [RecruiterJobController::class, 'store']);
        Route::get('recruiter/jobs/{job_id}', [RecruiterJobController::class, 'show'])->whereNumber('job_id');
        Route::put('recruiter/jobs/{job_id}', [RecruiterJobController::class, 'update'])->whereNumber('job_id');
        Route::patch('recruiter/jobs/{job_id}/status', [RecruiterJobController::class, 'updateStatus'])->whereNumber('job_id');
        Route::delete('recruiter/jobs/{job_id}', [RecruiterJobController::class, 'destroy'])->whereNumber('job_id');

        // Recruiter Applications
        Route::get('recruiter/applications', [RecruiterApplicationController::class, 'index']);
        Route::get('recruiter/applications/{application_id}', [RecruiterApplicationController::class, 'show'])->whereNumber('application_id');
        Route::post('recruiter/applications/{application_id}/shortlist', [RecruiterApplicationController::class, 'shortlist'])->whereNumber('application_id');
        Route::post('recruiter/applications/{application_id}/select', [RecruiterApplicationController::class, 'select'])->whereNumber('application_id');
        Route::post('recruiter/applications/{application_id}/reject', [RecruiterApplicationController::class, 'reject'])->whereNumber('application_id');
        Route::patch('recruiter/applications/{application_id}/status', [RecruiterApplicationController::class, 'updateStatus'])->whereNumber('application_id');
        Route::get('recruiter/applications/{application_id}/resume', [RecruiterApplicationController::class, 'downloadResume'])->whereNumber('application_id');

        // Recruiter Interviews
        Route::post('recruiter/applications/{application_id}/interviews', [RecruiterInterviewController::class, 'store'])->whereNumber('application_id');
        Route::get('recruiter/interviews', [RecruiterInterviewController::class, 'index']);
        Route::get('recruiter/interviews/{interview_id}', [RecruiterInterviewController::class, 'show'])->whereNumber('interview_id');
        Route::put('recruiter/interviews/{interview_id}', [RecruiterInterviewController::class, 'update'])->whereNumber('interview_id');
        Route::patch('recruiter/interviews/{interview_id}/complete', [RecruiterInterviewController::class, 'complete'])->whereNumber('interview_id');
        Route::patch('recruiter/interviews/{interview_id}/cancel', [RecruiterInterviewController::class, 'cancel'])->whereNumber('interview_id');
    });

});
