<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Traits\ApiResponse;
use App\Models\Company;
use App\Models\Job;
use App\Models\JobSkill;
use App\Models\Skill;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;

class RecruiterJobController extends Controller
{
    use ApiResponse;

    /**
     * List own jobs
     */
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();

        $companyIds = Company::where('recruiter_user_id', $user->user_id)->pluck('company_id');

        $query = Job::withCount('applications')
            ->whereIn('company_id', $companyIds);

        if ($request->filled('status') && $request->status !== 'all') {
            $query->where('job_status', $request->status);
        }

        if ($request->filled('search')) {
            $search = $request->search;
            $query->where(function ($q) use ($search) {
                $q->where('job_title', 'like', "%{$search}%")
                  ->orWhere('location', 'like', "%{$search}%");
            });
        }

        $query->orderByDesc('posted_at');

        $perPage = min((int) $request->input('per_page', 10), 50);
        $paginator = $query->paginate($perPage);

        return $this->paginatedResponse($paginator, 'Recruiter jobs retrieved successfully.', function ($job) {
            return [
                'job_id' => $job->job_id,
                'job_title' => $job->job_title,
                'location' => $job->location,
                'salary_min' => $job->salary_min,
                'salary_max' => $job->salary_max,
                'salary_currency' => $job->salary_currency,
                'salary_period' => $job->salary_period,
                'job_status' => $job->job_status,
                'application_count' => $job->applications_count,
                'posted_at' => $job->posted_at?->toIso8601String(),
            ];
        });
    }

    /**
     * Create job
     */
    public function store(Request $request): JsonResponse
    {
        $user = $request->user();

        $company = Company::where('recruiter_user_id', $user->user_id)->latest('company_id')->first();
        if (!$company) {
            return $this->errorResponse('Please register a company first before creating jobs.', null, 400);
        }

        $validated = $request->validate([
            'job_title' => ['required', 'string', 'max:200'],
            'category_id' => ['nullable', 'exists:job_categories,category_id'],
            'job_type' => ['required', 'string', Rule::in(['full_time', 'part_time', 'contract', 'freelance', 'internship', 'remote'])],
            'experience_required' => ['nullable', 'string', 'max:100'],
            'salary_min' => ['nullable', 'numeric', 'min:0'],
            'salary_max' => ['nullable', 'numeric', 'gte:salary_min'],
            'salary_currency' => ['nullable', 'string', 'size:3'],
            'salary_period' => ['nullable', 'string', Rule::in(['hourly', 'monthly', 'yearly'])],
            'location' => ['nullable', 'string', 'max:255'],
            'vacancies' => ['nullable', 'integer', 'min:1'],
            'skills' => ['nullable', 'array'],
            'skills.*' => ['string', 'max:100'],
            'description' => ['required', 'string'],
            'is_featured' => ['nullable', 'boolean'],
            'job_status' => ['nullable', 'string', Rule::in(['draft', 'active', 'closed', 'paused'])],
            'expires_at' => ['nullable', 'date'],
        ]);

        $job = DB::transaction(function () use ($user, $company, $validated) {
            $job = Job::create([
                'company_id' => $company->company_id,
                'posted_by_user_id' => $user->user_id,
                'category_id' => $validated['category_id'] ?? null,
                'job_title' => $validated['job_title'],
                'job_type' => $validated['job_type'],
                'experience_required' => $validated['experience_required'] ?? null,
                'salary_min' => $validated['salary_min'] ?? null,
                'salary_max' => $validated['salary_max'] ?? null,
                'salary_currency' => $validated['salary_currency'] ?? 'INR',
                'salary_period' => $validated['salary_period'] ?? 'yearly',
                'location' => $validated['location'] ?? null,
                'vacancies' => $validated['vacancies'] ?? 1,
                'description' => $validated['description'],
                'is_featured' => $validated['is_featured'] ?? false,
                'job_status' => $validated['job_status'] ?? 'active',
                'expires_at' => $validated['expires_at'] ?? null,
            ]);

            if (!empty($validated['skills'])) {
                foreach ($validated['skills'] as $skillName) {
                    $skill = Skill::firstOrCreate(['skill_name' => trim($skillName)]);
                    JobSkill::firstOrCreate([
                        'job_id' => $job->job_id,
                        'skill_id' => $skill->skill_id,
                    ]);
                }
            }

            return $job->load(['skills', 'category', 'company']);
        });

        return $this->successResponse([
            'job_id' => $job->job_id,
            'job_title' => $job->job_title,
            'category_id' => $job->category_id,
            'job_type' => $job->job_type,
            'experience_required' => $job->experience_required,
            'salary_min' => $job->salary_min,
            'salary_max' => $job->salary_max,
            'salary_currency' => $job->salary_currency,
            'salary_period' => $job->salary_period,
            'location' => $job->location,
            'vacancies' => $job->vacancies,
            'skills' => $job->skills->pluck('skill_name')->values()->all(),
            'description' => $job->description,
            'job_status' => $job->job_status,
            'application_count' => 0,
        ], 'Job created successfully.', 201);
    }

    /**
     * View own job details
     */
    public function show(Request $request, $id): JsonResponse
    {
        $user = $request->user();

        $companyIds = Company::where('recruiter_user_id', $user->user_id)->pluck('company_id');

        $job = Job::with(['skills', 'category', 'company'])
            ->withCount('applications')
            ->whereIn('company_id', $companyIds)
            ->where('job_id', $id)
            ->first();

        if (!$job) {
            return $this->errorResponse('Job not found or access denied.', null, 404);
        }

        return $this->successResponse([
            'job_id' => $job->job_id,
            'job_title' => $job->job_title,
            'category_id' => $job->category_id,
            'job_type' => $job->job_type,
            'experience_required' => $job->experience_required,
            'salary_min' => $job->salary_min,
            'salary_max' => $job->salary_max,
            'salary_currency' => $job->salary_currency,
            'salary_period' => $job->salary_period,
            'location' => $job->location,
            'vacancies' => $job->vacancies,
            'skills' => $job->skills->pluck('skill_name')->values()->all(),
            'description' => $job->description,
            'is_featured' => (bool) $job->is_featured,
            'job_status' => $job->job_status,
            'posted_at' => $job->posted_at?->toIso8601String(),
            'expires_at' => $job->expires_at?->toIso8601String(),
            'application_count' => $job->applications_count,
            'company' => [
                'company_id' => $job->company?->company_id,
                'company_name' => $job->company?->company_name,
                'logo_url' => $job->company?->logo_url,
            ],
            'category' => [
                'category_id' => $job->category?->category_id,
                'category_name' => $job->category?->category_name,
            ],
        ], 'Job details retrieved successfully.');
    }

    /**
     * Update own job
     */
    public function update(Request $request, $id): JsonResponse
    {
        $user = $request->user();

        $companyIds = Company::where('recruiter_user_id', $user->user_id)->pluck('company_id');

        $job = Job::with(['skills', 'company', 'category'])
            ->whereIn('company_id', $companyIds)
            ->where('job_id', $id)
            ->first();

        if (!$job) {
            return $this->errorResponse('Job not found or access denied.', null, 404);
        }

        $validated = $request->validate([
            'job_title' => ['required', 'string', 'max:200'],
            'category_id' => ['nullable', 'exists:job_categories,category_id'],
            'job_type' => ['required', 'string', Rule::in(['full_time', 'part_time', 'contract', 'freelance', 'internship', 'remote'])],
            'experience_required' => ['nullable', 'string', 'max:100'],
            'salary_min' => ['nullable', 'numeric', 'min:0'],
            'salary_max' => ['nullable', 'numeric', 'gte:salary_min'],
            'salary_currency' => ['nullable', 'string', 'size:3'],
            'salary_period' => ['nullable', 'string', Rule::in(['hourly', 'monthly', 'yearly'])],
            'location' => ['nullable', 'string', 'max:255'],
            'vacancies' => ['nullable', 'integer', 'min:1'],
            'skills' => ['nullable', 'array'],
            'skills.*' => ['string', 'max:100'],
            'description' => ['required', 'string'],
            'is_featured' => ['nullable', 'boolean'],
            'job_status' => ['nullable', 'string', Rule::in(['draft', 'active', 'closed', 'paused'])],
            'expires_at' => ['nullable', 'date'],
        ]);

        $job = DB::transaction(function () use ($job, $validated) {
            $job->update([
                'category_id' => $validated['category_id'] ?? null,
                'job_title' => $validated['job_title'],
                'job_type' => $validated['job_type'],
                'experience_required' => $validated['experience_required'] ?? null,
                'salary_min' => $validated['salary_min'] ?? null,
                'salary_max' => $validated['salary_max'] ?? null,
                'salary_currency' => $validated['salary_currency'] ?? 'INR',
                'salary_period' => $validated['salary_period'] ?? 'yearly',
                'location' => $validated['location'] ?? null,
                'vacancies' => $validated['vacancies'] ?? 1,
                'description' => $validated['description'],
                'is_featured' => $validated['is_featured'] ?? $job->is_featured,
                'job_status' => $validated['job_status'] ?? $job->job_status,
                'expires_at' => $validated['expires_at'] ?? $job->expires_at,
            ]);

            if (isset($validated['skills'])) {
                JobSkill::where('job_id', $job->job_id)->delete();
                foreach ($validated['skills'] as $skillName) {
                    $skill = Skill::firstOrCreate(['skill_name' => trim($skillName)]);
                    JobSkill::create([
                        'job_id' => $job->job_id,
                        'skill_id' => $skill->skill_id,
                    ]);
                }
            }

            return $job->load(['skills', 'company', 'category']);
        });

        return $this->successResponse([
            'job_id' => $job->job_id,
            'job_title' => $job->job_title,
            'category_id' => $job->category_id,
            'job_type' => $job->job_type,
            'experience_required' => $job->experience_required,
            'salary_min' => $job->salary_min,
            'salary_max' => $job->salary_max,
            'salary_currency' => $job->salary_currency,
            'salary_period' => $job->salary_period,
            'location' => $job->location,
            'vacancies' => $job->vacancies,
            'skills' => $job->skills->pluck('skill_name')->values()->all(),
            'description' => $job->description,
            'job_status' => $job->job_status,
        ], 'Job updated successfully.');
    }

    /**
     * Change job status
     */
    public function updateStatus(Request $request, $id): JsonResponse
    {
        $user = $request->user();

        $companyIds = Company::where('recruiter_user_id', $user->user_id)->pluck('company_id');

        $job = Job::whereIn('company_id', $companyIds)->where('job_id', $id)->first();

        if (!$job) {
            return $this->errorResponse('Job not found or access denied.', null, 404);
        }

        $request->validate([
            'job_status' => ['required', 'string', Rule::in(['draft', 'active', 'closed', 'paused'])],
        ]);

        $job->update(['job_status' => $request->job_status]);

        return $this->successResponse([
            'job_id' => $job->job_id,
            'job_status' => $job->job_status,
        ], 'Job status updated successfully.');
    }

    /**
     * Delete own job
     */
    public function destroy(Request $request, $id): JsonResponse
    {
        $user = $request->user();

        $companyIds = Company::where('recruiter_user_id', $user->user_id)->pluck('company_id');

        $job = Job::whereIn('company_id', $companyIds)->where('job_id', $id)->first();

        if (!$job) {
            return $this->errorResponse('Job not found or access denied.', null, 404);
        }

        $job->delete();

        return $this->successResponse(null, 'Job deleted successfully.');
    }
}
