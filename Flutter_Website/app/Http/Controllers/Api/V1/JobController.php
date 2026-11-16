<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Traits\ApiResponse;
use App\Models\Application;
use App\Models\Job;
use App\Models\SavedJob;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class JobController extends Controller
{
    use ApiResponse;

    /**
     * Transform job model to card format
     */
    public static function formatJobCard(Job $job, $user = null, $savedJobIds = null): array
    {
        $isSaved = false;
        if ($user) {
            if ($savedJobIds !== null) {
                $isSaved = in_array($job->job_id, $savedJobIds, true);
            } else {
                $isSaved = SavedJob::where('user_id', $user->user_id)->where('job_id', $job->job_id)->exists();
            }
        }

        return [
            'job_id' => $job->job_id,
            'job_title' => $job->job_title,
            'job_type' => $job->job_type,
            'experience_required' => $job->experience_required,
            'salary_min' => $job->salary_min,
            'salary_max' => $job->salary_max,
            'salary_currency' => $job->salary_currency,
            'salary_period' => $job->salary_period,
            'location' => $job->location,
            'vacancies' => $job->vacancies,
            'description_excerpt' => $job->description_excerpt,
            'is_featured' => (bool) $job->is_featured,
            'job_status' => $job->job_status,
            'posted_at' => $job->posted_at?->toIso8601String(),
            'company' => [
                'company_id' => $job->company?->company_id,
                'company_name' => $job->company?->company_name,
                'logo_url' => $job->company?->logo_url,
            ],
            'category' => [
                'category_id' => $job->category?->category_id,
                'category_name' => $job->category?->category_name,
            ],
            'skills' => $job->skills->pluck('skill_name')->values()->all(),
            'is_saved' => $isSaved,
        ];
    }

    /**
     * List / search jobs
     */
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();

        $query = Job::with(['company', 'category', 'skills'])
            ->where('job_status', 'active')
            ->where(function ($q) {
                $q->whereNull('expires_at')->orWhere('expires_at', '>', now());
            });

        if ($request->filled('search')) {
            $search = $request->search;
            $query->where(function ($q) use ($search) {
                $q->where('job_title', 'like', "%{$search}%")
                  ->orWhere('description', 'like', "%{$search}%")
                  ->orWhereHas('company', function ($cq) use ($search) {
                      $cq->where('company_name', 'like', "%{$search}%");
                  });
            });
        }

        if ($request->filled('category_id')) {
            $query->where('category_id', $request->category_id);
        }

        if ($request->filled('location')) {
            $query->where('location', 'like', "%{$request->location}%");
        }

        if ($request->filled('job_type')) {
            $query->where('job_type', $request->job_type);
        }

        if ($request->filled('experience_required')) {
            $query->where('experience_required', 'like', "%{$request->experience_required}%");
        }

        if ($request->filled('salary_min')) {
            $query->where('salary_max', '>=', (float) $request->salary_min);
        }

        if ($request->filled('salary_max')) {
            $query->where('salary_min', '<=', (float) $request->salary_max);
        }

        if ($request->filled('featured')) {
            $isFeatured = filter_var($request->featured, FILTER_VALIDATE_BOOLEAN);
            $query->where('is_featured', $isFeatured);
        }

        // Sorting
        $sort = $request->input('sort', 'latest');
        match ($sort) {
            'salary_low' => $query->orderBy('salary_min', 'asc'),
            'salary_high' => $query->orderBy('salary_max', 'desc'),
            default => $query->orderBy('posted_at', 'desc'),
        };

        $perPage = min((int) $request->input('per_page', 10), 50);
        $paginator = $query->paginate($perPage);

        $savedJobIds = [];
        if ($user) {
            $jobIdsOnPage = collect($paginator->items())->pluck('job_id')->all();
            $savedJobIds = SavedJob::where('user_id', $user->user_id)
                ->whereIn('job_id', $jobIdsOnPage)
                ->pluck('job_id')
                ->all();
        }

        return $this->paginatedResponse($paginator, 'Jobs retrieved successfully.', function ($job) use ($user, $savedJobIds) {
            return self::formatJobCard($job, $user, $savedJobIds);
        });
    }

    /**
     * Featured jobs
     */
    public function featured(Request $request): JsonResponse
    {
        $user = $request->user();
        $limit = min((int) $request->input('limit', 10), 30);

        $jobs = Job::with(['company', 'category', 'skills'])
            ->where('job_status', 'active')
            ->where('is_featured', true)
            ->where(function ($q) {
                $q->whereNull('expires_at')->orWhere('expires_at', '>', now());
            })
            ->orderBy('posted_at', 'desc')
            ->limit($limit)
            ->get();

        $savedJobIds = [];
        if ($user) {
            $savedJobIds = SavedJob::where('user_id', $user->user_id)
                ->whereIn('job_id', $jobs->pluck('job_id'))
                ->pluck('job_id')
                ->all();
        }

        $data = $jobs->map(fn($job) => self::formatJobCard($job, $user, $savedJobIds))->all();

        return $this->successResponse($data, 'Featured jobs retrieved successfully.');
    }

    /**
     * Recent jobs
     */
    public function recent(Request $request): JsonResponse
    {
        $user = $request->user();
        $limit = min((int) $request->input('limit', 10), 30);

        $jobs = Job::with(['company', 'category', 'skills'])
            ->where('job_status', 'active')
            ->where(function ($q) {
                $q->whereNull('expires_at')->orWhere('expires_at', '>', now());
            })
            ->orderBy('posted_at', 'desc')
            ->limit($limit)
            ->get();

        $savedJobIds = [];
        if ($user) {
            $savedJobIds = SavedJob::where('user_id', $user->user_id)
                ->whereIn('job_id', $jobs->pluck('job_id'))
                ->pluck('job_id')
                ->all();
        }

        $data = $jobs->map(fn($job) => self::formatJobCard($job, $user, $savedJobIds))->all();

        return $this->successResponse($data, 'Recent jobs retrieved successfully.');
    }

    /**
     * Job details
     */
    public function show(Request $request, $id): JsonResponse
    {
        $user = $request->user();

        $job = Job::with(['company', 'category', 'skills'])->find($id);

        if (!$job) {
            return $this->errorResponse('Job not found.', null, 404);
        }

        $isSaved = false;
        $hasApplied = false;

        if ($user) {
            $isSaved = SavedJob::where('user_id', $user->user_id)->where('job_id', $job->job_id)->exists();
            $hasApplied = Application::where('applicant_user_id', $user->user_id)->where('job_id', $job->job_id)->exists();
        }

        return $this->successResponse([
            'job_id' => $job->job_id,
            'job_title' => $job->job_title,
            'job_type' => $job->job_type,
            'experience_required' => $job->experience_required,
            'salary_min' => $job->salary_min,
            'salary_max' => $job->salary_max,
            'salary_currency' => $job->salary_currency,
            'salary_period' => $job->salary_period,
            'location' => $job->location,
            'vacancies' => $job->vacancies,
            'description' => $job->description,
            'is_featured' => (bool) $job->is_featured,
            'job_status' => $job->job_status,
            'posted_at' => $job->posted_at?->toIso8601String(),
            'expires_at' => $job->expires_at?->toIso8601String(),
            'company' => [
                'company_id' => $job->company?->company_id,
                'company_name' => $job->company?->company_name,
                'industry' => $job->company?->industry,
                'website' => $job->company?->website,
                'description' => $job->company?->description,
                'logo_url' => $job->company?->logo_url,
                'city' => $job->company?->city,
            ],
            'category' => [
                'category_id' => $job->category?->category_id,
                'category_name' => $job->category?->category_name,
            ],
            'skills' => $job->skills->pluck('skill_name')->values()->all(),
            'is_saved' => $isSaved,
            'has_applied' => $hasApplied,
        ], 'Job details retrieved successfully.');
    }
}
