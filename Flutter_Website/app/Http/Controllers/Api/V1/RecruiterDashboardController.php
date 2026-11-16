<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Traits\ApiResponse;
use App\Models\Application;
use App\Models\Company;
use App\Models\Job;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class RecruiterDashboardController extends Controller
{
    use ApiResponse;

    /**
     * Recruiter dashboard
     */
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();

        $companyIds = Company::where('recruiter_user_id', $user->user_id)->pluck('company_id');

        $jobsQuery = Job::whereIn('company_id', $companyIds);

        $totalJobs = (clone $jobsQuery)->count();
        $activeJobs = (clone $jobsQuery)->where('job_status', 'active')->count();
        $closedJobs = (clone $jobsQuery)->where('job_status', 'closed')->count();

        $recentApplications = Application::with(['applicant', 'job'])
            ->whereHas('job', function ($q) use ($companyIds) {
                $q->whereIn('company_id', $companyIds);
            })
            ->orderByDesc('applied_at')
            ->limit(10)
            ->get()
            ->map(function ($app) {
                return [
                    'application_id' => $app->application_id,
                    'candidate' => [
                        'user_id' => $app->applicant?->user_id,
                        'full_name' => $app->applicant?->full_name,
                        'profile_photo_url' => $app->applicant?->profile_photo_url,
                        'headline' => $app->applicant?->seekerProfile?->headline,
                    ],
                    'job' => [
                        'job_id' => $app->job?->job_id,
                        'job_title' => $app->job?->job_title,
                    ],
                    'application_status' => $app->application_status,
                    'applied_at' => $app->applied_at?->toIso8601String(),
                ];
            })
            ->all();

        return $this->successResponse([
            'total_jobs' => $totalJobs,
            'active_jobs' => $activeJobs,
            'closed_jobs' => $closedJobs,
            'recent_applications' => $recentApplications,
        ], 'Recruiter dashboard retrieved successfully.');
    }
}
