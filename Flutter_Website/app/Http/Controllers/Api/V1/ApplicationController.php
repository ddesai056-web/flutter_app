<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Traits\ApiResponse;
use App\Models\Application;
use App\Models\ApplicationStatusHistory;
use App\Models\Job;
use App\Models\Resume;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class ApplicationController extends Controller
{
    use ApiResponse;

    /**
     * Apply to a job
     */
    public function store(Request $request, $jobId): JsonResponse
    {
        $user = $request->user();

        $job = Job::with('company')->find($jobId);
        if (!$job) {
            return $this->errorResponse('Job not found.', null, 404);
        }

        if ($job->job_status !== 'active' || ($job->expires_at && $job->expires_at->isPast())) {
            return $this->errorResponse('This job is no longer accepting applications.', null, 400);
        }

        $alreadyApplied = Application::where('job_id', $job->job_id)
            ->where('applicant_user_id', $user->user_id)
            ->exists();

        if ($alreadyApplied) {
            return $this->errorResponse('You have already applied for this job.', null, 409);
        }

        $validated = $request->validate([
            'resume_id' => ['nullable', 'integer'],
            'cover_letter' => ['nullable', 'string'],
        ]);

        $resume = null;
        if (!empty($validated['resume_id'])) {
            $resume = Resume::where('user_id', $user->user_id)
                ->where('resume_id', $validated['resume_id'])
                ->first();

            if (!$resume) {
                return $this->errorResponse('The selected resume was not found or does not belong to you.', null, 422);
            }
        } else {
            // Check primary resume
            $resume = Resume::where('user_id', $user->user_id)
                ->where('is_primary', true)
                ->first();
        }

        $application = DB::transaction(function () use ($job, $user, $resume, $validated) {
            $application = Application::create([
                'job_id' => $job->job_id,
                'applicant_user_id' => $user->user_id,
                'resume_id' => $resume?->resume_id,
                'cover_letter' => $validated['cover_letter'] ?? null,
                'application_status' => 'new',
                'applied_at' => now(),
            ]);

            ApplicationStatusHistory::create([
                'application_id' => $application->application_id,
                'old_status' => null,
                'new_status' => 'new',
                'changed_by_user_id' => $user->user_id,
                'remarks' => 'Application submitted',
                'changed_at' => now(),
            ]);

            return $application;
        });

        return $this->successResponse([
            'application_id' => $application->application_id,
            'job' => [
                'job_id' => $job->job_id,
                'job_title' => $job->job_title,
                'company_name' => $job->company?->company_name,
            ],
            'resume' => $resume ? [
                'resume_id' => $resume->resume_id,
                'file_name' => $resume->file_name,
            ] : null,
            'application_status' => $application->application_status,
            'applied_at' => $application->applied_at?->toIso8601String(),
        ], 'Application submitted successfully.', 201);
    }

    /**
     * List own applied jobs
     */
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();

        $query = Application::with(['job.company', 'latestInterview'])
            ->where('applicant_user_id', $user->user_id);

        if ($request->filled('status') && $request->status !== 'all') {
            $query->where('application_status', $request->status);
        }

        $query->orderByDesc('applied_at');

        $perPage = min((int) $request->input('per_page', 10), 50);
        $paginator = $query->paginate($perPage);

        return $this->paginatedResponse($paginator, 'Your applications retrieved successfully.', function ($app) {
            $interview = $app->latestInterview;

            return [
                'application_id' => $app->application_id,
                'application_status' => $app->application_status,
                'applied_at' => $app->applied_at?->toIso8601String(),
                'job' => [
                    'job_id' => $app->job?->job_id,
                    'job_title' => $app->job?->job_title,
                    'job_type' => $app->job?->job_type,
                    'location' => $app->job?->location,
                    'salary_min' => $app->job?->salary_min,
                    'salary_max' => $app->job?->salary_max,
                    'company' => [
                        'company_name' => $app->job?->company?->company_name,
                        'logo_url' => $app->job?->company?->logo_url,
                    ],
                ],
                'latest_interview' => $interview ? [
                    'interview_id' => $interview->interview_id,
                    'interview_date' => $interview->interview_date?->format('Y-m-d'),
                    'interview_time' => $interview->interview_time,
                    'interview_platform' => $interview->interview_platform,
                    'meeting_link_or_location' => $interview->meeting_link_or_location,
                    'interview_status' => $interview->interview_status,
                ] : null,
            ];
        });
    }

    /**
     * View own application details
     */
    public function show(Request $request, $id): JsonResponse
    {
        $user = $request->user();

        $application = Application::with([
            'job.company',
            'job.category',
            'resume',
            'statusHistory.changedBy',
            'interviews',
        ])
        ->where('applicant_user_id', $user->user_id)
        ->where('application_id', $id)
        ->first();

        if (!$application) {
            return $this->errorResponse('Application not found.', null, 404);
        }

        return $this->successResponse([
            'application_id' => $application->application_id,
            'application_status' => $application->application_status,
            'applied_at' => $application->applied_at?->toIso8601String(),
            'cover_letter' => $application->cover_letter,
            'job' => [
                'job_id' => $application->job?->job_id,
                'job_title' => $application->job?->job_title,
                'job_type' => $application->job?->job_type,
                'location' => $application->job?->location,
                'salary_min' => $application->job?->salary_min,
                'salary_max' => $application->job?->salary_max,
                'company' => [
                    'company_id' => $application->job?->company?->company_id,
                    'company_name' => $application->job?->company?->company_name,
                    'logo_url' => $application->job?->company?->logo_url,
                ],
            ],
            'resume' => $application->resume ? [
                'resume_id' => $application->resume->resume_id,
                'file_name' => $application->resume->file_name,
                'file_type' => $application->resume->file_type,
                'file_size_bytes' => $application->resume->file_size_bytes,
                'preview_url' => $application->resume->preview_url,
            ] : null,
            'status_history' => $application->statusHistory->map(function ($hist) {
                return [
                    'history_id' => $hist->history_id,
                    'old_status' => $hist->old_status,
                    'new_status' => $hist->new_status,
                    'remarks' => $hist->remarks,
                    'changed_at' => $hist->changed_at?->toIso8601String(),
                ];
            })->all(),
            'interviews' => $application->interviews->map(function ($interview) {
                return [
                    'interview_id' => $interview->interview_id,
                    'interview_date' => $interview->interview_date?->format('Y-m-d'),
                    'interview_time' => $interview->interview_time,
                    'interview_platform' => $interview->interview_platform,
                    'meeting_link_or_location' => $interview->meeting_link_or_location,
                    'interview_status' => $interview->interview_status,
                ];
            })->all(),
        ], 'Application retrieved successfully.');
    }

    /**
     * Withdraw own application
     */
    public function withdraw(Request $request, $id): JsonResponse
    {
        $user = $request->user();

        $application = Application::where('applicant_user_id', $user->user_id)
            ->where('application_id', $id)
            ->first();

        if (!$application) {
            return $this->errorResponse('Application not found.', null, 404);
        }

        if (in_array($application->application_status, ['withdrawn', 'rejected', 'hired'], true)) {
            return $this->errorResponse('Application cannot be withdrawn in its current status.', null, 400);
        }

        $reason = $request->input('reason', 'Application withdrawn by candidate.');

        DB::transaction(function () use ($application, $user, $reason) {
            $oldStatus = $application->application_status;
            $application->update(['application_status' => 'withdrawn']);

            ApplicationStatusHistory::create([
                'application_id' => $application->application_id,
                'old_status' => $oldStatus,
                'new_status' => 'withdrawn',
                'changed_by_user_id' => $user->user_id,
                'remarks' => $reason,
                'changed_at' => now(),
            ]);
        });

        return $this->successResponse([
            'application_id' => $application->application_id,
            'application_status' => 'withdrawn',
        ], 'Application withdrawn successfully.');
    }
}
