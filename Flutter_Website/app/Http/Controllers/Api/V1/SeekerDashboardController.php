<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Traits\ApiResponse;
use App\Models\Application;
use App\Models\Interview;
use App\Models\Job;
use App\Models\JobCategory;
use App\Models\SavedJob;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class SeekerDashboardController extends Controller
{
    use ApiResponse;

    /**
     * Get seeker home dashboard
     */
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();

        $applicationCount = Application::where('applicant_user_id', $user->user_id)->count();

        $upcomingInterviewCount = Interview::whereHas('application', function ($q) use ($user) {
            $q->where('applicant_user_id', $user->user_id);
        })
        ->where('interview_status', 'scheduled')
        ->where('interview_date', '>=', now()->toDateString())
        ->count();

        $savedJobCount = SavedJob::where('user_id', $user->user_id)->count();

        $categories = JobCategory::where('is_active', true)->limit(8)->get()->map(function ($cat) {
            return [
                'category_id' => $cat->category_id,
                'category_name' => $cat->category_name,
                'description' => $cat->description,
                'icon_name' => $cat->icon_name,
            ];
        });

        $featuredJobs = Job::with(['company', 'category', 'skills'])
            ->where('job_status', 'active')
            ->where('is_featured', true)
            ->where(function ($q) {
                $q->whereNull('expires_at')->orWhere('expires_at', '>', now());
            })
            ->orderByDesc('posted_at')
            ->limit(5)
            ->get();

        $recentJobs = Job::with(['company', 'category', 'skills'])
            ->where('job_status', 'active')
            ->where(function ($q) {
                $q->whereNull('expires_at')->orWhere('expires_at', '>', now());
            })
            ->orderByDesc('posted_at')
            ->limit(5)
            ->get();

        $savedJobIds = SavedJob::where('user_id', $user->user_id)
            ->whereIn('job_id', $featuredJobs->pluck('job_id')->merge($recentJobs->pluck('job_id'))->unique())
            ->pluck('job_id')
            ->all();

        $formattedFeatured = $featuredJobs->map(fn($job) => JobController::formatJobCard($job, $user, $savedJobIds))->all();
        $formattedRecent = $recentJobs->map(fn($job) => JobController::formatJobCard($job, $user, $savedJobIds))->all();

        return $this->successResponse([
            'application_count' => $applicationCount,
            'upcoming_interview_count' => $upcomingInterviewCount,
            'saved_job_count' => $savedJobCount,
            'categories' => $categories,
            'featured_jobs' => $formattedFeatured,
            'recent_jobs' => $formattedRecent,
        ], 'Dashboard retrieved successfully.');
    }
}
