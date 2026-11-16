<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Traits\ApiResponse;
use App\Models\Application;
use App\Models\ApplicationStatusHistory;
use App\Models\Company;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Illuminate\Validation\Rule;

class RecruiterApplicationController extends Controller
{
    use ApiResponse;

    /**
     * Get owned application by ID
     */
    private function getOwnedApplication($userId, $applicationId)
    {
        $companyIds = Company::where('recruiter_user_id', $userId)->pluck('company_id');

        return Application::whereHas('job', function ($q) use ($companyIds) {
            $q->whereIn('company_id', $companyIds);
        })->where('application_id', $applicationId)->first();
    }

    /**
     * List applications for own jobs
     */
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();

        $companyIds = Company::where('recruiter_user_id', $user->user_id)->pluck('company_id');

        $query = Application::with([
            'applicant.seekerProfile',
            'applicant.educations',
            'applicant.workExperiences',
            'applicant.skills',
            'job',
            'resume',
            'latestInterview',
        ])
        ->whereHas('job', function ($q) use ($companyIds) {
            $q->whereIn('company_id', $companyIds);
        });

        if ($request->filled('status') && $request->status !== 'all') {
            $query->where('application_status', $request->status);
        }

        if ($request->filled('job_id')) {
            $query->where('job_id', $request->job_id);
        }

        if ($request->filled('search')) {
            $search = $request->search;
            $query->where(function ($q) use ($search) {
                $q->whereHas('applicant', function ($uq) use ($search) {
                    $uq->where('first_name', 'like', "%{$search}%")
                       ->orWhere('last_name', 'like', "%{$search}%");
                })->orWhereHas('job', function ($jq) use ($search) {
                    $jq->where('job_title', 'like', "%{$search}%");
                });
            });
        }

        $query->orderByDesc('applied_at');

        $perPage = min((int) $request->input('per_page', 10), 50);
        $paginator = $query->paginate($perPage);

        return $this->paginatedResponse($paginator, 'Applications retrieved successfully.', function ($app) {
            $applicant = $app->applicant;
            $highestEdu = $applicant?->educations->first()?->degree_major;
            $yearsExp = $applicant?->seekerProfile?->total_experience_years;
            $expSummary = $yearsExp ? "{$yearsExp} yrs exp" : 'Fresher';
            $interview = $app->latestInterview;

            return [
                'application_id' => $app->application_id,
                'application_status' => $app->application_status,
                'applied_at' => $app->applied_at?->toIso8601String(),
                'candidate' => [
                    'user_id' => $applicant?->user_id,
                    'full_name' => $applicant?->full_name,
                    'email' => $applicant?->email,
                    'phone' => $applicant?->phone,
                    'location' => $applicant?->location,
                    'headline' => $applicant?->seekerProfile?->headline,
                    'profile_photo_url' => $applicant?->profile_photo_url,
                    'highest_education' => $highestEdu,
                    'experience_summary' => $expSummary,
                    'skills' => $applicant?->skills ? $applicant->skills->pluck('skill_name')->take(4)->values()->all() : [],
                ],
                'job' => [
                    'job_id' => $app->job?->job_id,
                    'job_title' => $app->job?->job_title,
                    'job_type' => $app->job?->job_type,
                    'location' => $app->job?->location,
                ],
                'resume' => $app->resume ? [
                    'resume_id' => $app->resume->resume_id,
                    'file_name' => $app->resume->file_name,
                ] : null,
                'latest_interview' => $interview ? [
                    'interview_id' => $interview->interview_id,
                    'interview_date' => $interview->interview_date?->format('Y-m-d'),
                    'interview_time' => $interview->interview_time,
                    'interview_platform' => $interview->interview_platform,
                    'interview_status' => $interview->interview_status,
                ] : null,
            ];
        });
    }

    /**
     * View application / candidate details
     */
    public function show(Request $request, $id): JsonResponse
    {
        $user = $request->user();

        $application = $this->getOwnedApplication($user->user_id, $id);

        if (!$application) {
            return $this->errorResponse('Application not found or access denied.', null, 404);
        }

        $application->load([
            'applicant.seekerProfile',
            'applicant.skills',
            'applicant.educations',
            'applicant.workExperiences',
            'job',
            'resume',
            'statusHistory.changedBy',
        ]);

        $candidate = $application->applicant;

        return $this->successResponse([
            'application_id' => $application->application_id,
            'application_status' => $application->application_status,
            'applied_at' => $application->applied_at?->toIso8601String(),
            'cover_letter' => $application->cover_letter,
            'candidate' => [
                'user_id' => $candidate?->user_id,
                'full_name' => $candidate?->full_name,
                'email' => $candidate?->email,
                'phone' => $candidate?->phone,
                'location' => $candidate?->location,
                'headline' => $candidate?->seekerProfile?->headline,
                'about_me' => $candidate?->seekerProfile?->about_me,
                'skills' => $candidate?->skills->pluck('skill_name')->values()->all() ?? [],
                'educations' => $candidate?->educations->map(function ($edu) {
                    return [
                        'education_level' => $edu->education_level,
                        'degree_major' => $edu->degree_major,
                        'school_university' => $edu->school_university,
                        'start_year' => $edu->start_year,
                        'end_year' => $edu->end_year,
                    ];
                })->all() ?? [],
                'work_experiences' => $candidate?->workExperiences->map(function ($exp) {
                    return [
                        'job_title' => $exp->job_title,
                        'company_name' => $exp->company_name,
                        'location' => $exp->location,
                        'start_date' => $exp->start_date?->format('Y-m-d'),
                        'end_date' => $exp->end_date?->format('Y-m-d'),
                        'currently_working' => (bool) $exp->currently_working,
                        'description' => $exp->description,
                    ];
                })->all() ?? [],
            ],
            'job' => [
                'job_id' => $application->job?->job_id,
                'job_title' => $application->job?->job_title,
            ],
            'resume' => $application->resume ? [
                'resume_id' => $application->resume->resume_id,
                'file_name' => $application->resume->file_name,
                'file_type' => $application->resume->file_type,
                'file_size_bytes' => $application->resume->file_size_bytes,
                'download_url' => url("api/v1/recruiter/applications/{$application->application_id}/resume"),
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
                    'interviewer_notes' => $interview->interviewer_notes,
                ];
            })->all(),
        ], 'Application details retrieved successfully.');
    }

    /**
     * Shortlist applicant
     */
    public function shortlist(Request $request, $id): JsonResponse
    {
        $user = $request->user();

        $application = $this->getOwnedApplication($user->user_id, $id);
        if (!$application) {
            return $this->errorResponse('Application not found or access denied.', null, 404);
        }

        $remarks = $request->input('remarks', 'Profile matches the required skills.');

        DB::transaction(function () use ($application, $user, $remarks) {
            $oldStatus = $application->application_status;
            $application->update(['application_status' => 'shortlisted']);

            ApplicationStatusHistory::create([
                'application_id' => $application->application_id,
                'old_status' => $oldStatus,
                'new_status' => 'shortlisted',
                'changed_by_user_id' => $user->user_id,
                'remarks' => $remarks,
                'changed_at' => now(),
            ]);
        });

        return $this->successResponse([
            'application_id' => $application->application_id,
            'application_status' => 'shortlisted',
        ], 'Candidate shortlisted successfully.');
    }

    /**
     * Select / Hire applicant
     */
    public function select(Request $request, $id): JsonResponse
    {
        $user = $request->user();

        $application = $this->getOwnedApplication($user->user_id, $id);
        if (!$application) {
            return $this->errorResponse('Application not found or access denied.', null, 404);
        }

        $remarks = $request->input('remarks', 'Candidate selected after interview evaluation.');

        DB::transaction(function () use ($application, $user, $remarks) {
            $oldStatus = $application->application_status;
            $application->update(['application_status' => 'selected']);

            ApplicationStatusHistory::create([
                'application_id' => $application->application_id,
                'old_status' => $oldStatus,
                'new_status' => 'selected',
                'changed_by_user_id' => $user->user_id,
                'remarks' => $remarks,
                'changed_at' => now(),
            ]);
        });

        return $this->successResponse([
            'application_id' => $application->application_id,
            'application_status' => 'selected',
        ], 'Candidate selected successfully.');
    }

    /**
     * Reject applicant
     */
    public function reject(Request $request, $id): JsonResponse
    {
        $user = $request->user();

        $application = $this->getOwnedApplication($user->user_id, $id);
        if (!$application) {
            return $this->errorResponse('Application not found or access denied.', null, 404);
        }

        $remarks = $request->input('remarks', 'Required experience does not match.');

        DB::transaction(function () use ($application, $user, $remarks) {
            $oldStatus = $application->application_status;
            $application->update(['application_status' => 'rejected']);

            ApplicationStatusHistory::create([
                'application_id' => $application->application_id,
                'old_status' => $oldStatus,
                'new_status' => 'rejected',
                'changed_by_user_id' => $user->user_id,
                'remarks' => $remarks,
                'changed_at' => now(),
            ]);
        });

        return $this->successResponse([
            'application_id' => $application->application_id,
            'application_status' => 'rejected',
        ], 'Application rejected successfully.');
    }

    /**
     * Change application status
     */
    public function updateStatus(Request $request, $id): JsonResponse
    {
        $user = $request->user();

        $application = $this->getOwnedApplication($user->user_id, $id);
        if (!$application) {
            return $this->errorResponse('Application not found or access denied.', null, 404);
        }

        $request->validate([
            'application_status' => ['required', 'string', Rule::in(['new', 'shortlisted', 'interview', 'selected', 'rejected', 'hired', 'withdrawn'])],
            'remarks' => ['nullable', 'string'],
        ]);

        $remarks = $request->input('remarks');

        DB::transaction(function () use ($application, $user, $request, $remarks) {
            $oldStatus = $application->application_status;
            $application->update(['application_status' => $request->application_status]);

            ApplicationStatusHistory::create([
                'application_id' => $application->application_id,
                'old_status' => $oldStatus,
                'new_status' => $request->application_status,
                'changed_by_user_id' => $user->user_id,
                'remarks' => $remarks,
                'changed_at' => now(),
            ]);
        });

        return $this->successResponse([
            'application_id' => $application->application_id,
            'application_status' => $application->application_status,
        ], 'Application status updated successfully.');
    }

    /**
     * Download candidate resume
     */
    public function downloadResume(Request $request, $id)
    {
        $user = $request->user();

        $application = $this->getOwnedApplication($user->user_id, $id);
        if (!$application) {
            return $this->errorResponse('Application not found or access denied.', null, 404);
        }

        $resume = $application->resume;
        if (!$resume || !Storage::disk('public')->exists($resume->file_path)) {
            return $this->errorResponse('Resume file not found.', null, 404);
        }

        return Storage::disk('public')->download($resume->file_path, $resume->file_name);
    }
}
