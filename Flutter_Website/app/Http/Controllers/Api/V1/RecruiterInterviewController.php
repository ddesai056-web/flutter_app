<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Traits\ApiResponse;
use App\Models\Application;
use App\Models\ApplicationStatusHistory;
use App\Models\Company;
use App\Models\Interview;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;

class RecruiterInterviewController extends Controller
{
    use ApiResponse;

    /**
     * Helper to verify application ownership
     */
    private function getOwnedApplication($userId, $applicationId)
    {
        $companyIds = Company::where('recruiter_user_id', $userId)->pluck('company_id');

        return Application::whereHas('job', function ($q) use ($companyIds) {
            $q->whereIn('company_id', $companyIds);
        })->where('application_id', $applicationId)->first();
    }

    /**
     * Helper to verify interview ownership
     */
    private function getOwnedInterview($userId, $interviewId)
    {
        $companyIds = Company::where('recruiter_user_id', $userId)->pluck('company_id');

        return Interview::whereHas('application.job', function ($q) use ($companyIds) {
            $q->whereIn('company_id', $companyIds);
        })->where('interview_id', $interviewId)->first();
    }

    /**
     * Schedule interview
     */
    public function store(Request $request, $applicationId): JsonResponse
    {
        $user = $request->user();

        $application = $this->getOwnedApplication($user->user_id, $applicationId);
        if (!$application) {
            return $this->errorResponse('Application not found or access denied.', null, 404);
        }

        $validated = $request->validate([
            'interview_date' => ['required', 'date_format:Y-m-d'],
            'interview_time' => ['required'],
            'interview_platform' => ['required', 'string', Rule::in(['online', 'in_person', 'phone', 'other'])],
            'meeting_link_or_location' => ['nullable', 'string', 'max:1000'],
        ]);

        $interview = DB::transaction(function () use ($application, $user, $validated) {
            $interview = Interview::create([
                'application_id' => $application->application_id,
                'scheduled_by_user_id' => $user->user_id,
                'interview_date' => $validated['interview_date'],
                'interview_time' => $validated['interview_time'],
                'interview_platform' => $validated['interview_platform'],
                'meeting_link_or_location' => $validated['meeting_link_or_location'] ?? null,
                'interview_status' => 'scheduled',
            ]);

            $oldStatus = $application->application_status;
            $application->update(['application_status' => 'interview']);

            ApplicationStatusHistory::create([
                'application_id' => $application->application_id,
                'old_status' => $oldStatus,
                'new_status' => 'interview',
                'changed_by_user_id' => $user->user_id,
                'remarks' => "Interview scheduled for {$validated['interview_date']} at {$validated['interview_time']}",
                'changed_at' => now(),
            ]);

            return $interview;
        });

        return $this->successResponse([
            'interview_id' => $interview->interview_id,
            'application_id' => $interview->application_id,
            'interview_date' => $interview->interview_date?->format('Y-m-d'),
            'interview_time' => $interview->interview_time,
            'interview_platform' => $interview->interview_platform,
            'meeting_link_or_location' => $interview->meeting_link_or_location,
            'interview_status' => $interview->interview_status,
        ], 'Interview scheduled successfully.', 201);
    }

    /**
     * List interviews for recruiter
     */
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();

        $companyIds = Company::where('recruiter_user_id', $user->user_id)->pluck('company_id');

        $query = Interview::with(['application.applicant', 'application.job'])
            ->whereHas('application.job', function ($q) use ($companyIds) {
                $q->whereIn('company_id', $companyIds);
            });

        if ($request->filled('status')) {
            $query->where('interview_status', $request->status);
        }

        if ($request->filled('from_date')) {
            $query->where('interview_date', '>=', $request->from_date);
        }

        if ($request->filled('to_date')) {
            $query->where('interview_date', '<=', $request->to_date);
        }

        $query->orderBy('interview_date', 'asc')->orderBy('interview_time', 'asc');

        $perPage = min((int) $request->input('per_page', 10), 50);
        $paginator = $query->paginate($perPage);

        return $this->paginatedResponse($paginator, 'Interviews retrieved successfully.', function ($interview) {
            $app = $interview->application;
            $candidate = $app?->applicant;
            $job = $app?->job;

            return [
                'interview_id' => $interview->interview_id,
                'application_id' => $interview->application_id,
                'candidate_name' => $candidate?->full_name,
                'job_title' => $job?->job_title,
                'interview_date' => $interview->interview_date?->format('Y-m-d'),
                'interview_time' => $interview->interview_time,
                'interview_platform' => $interview->interview_platform,
                'meeting_link_or_location' => $interview->meeting_link_or_location,
                'interview_status' => $interview->interview_status,
            ];
        });
    }

    /**
     * View interview
     */
    public function show(Request $request, $id): JsonResponse
    {
        $user = $request->user();

        $interview = $this->getOwnedInterview($user->user_id, $id);
        if (!$interview) {
            return $this->errorResponse('Interview not found or access denied.', null, 404);
        }

        $interview->load(['application.applicant.seekerProfile', 'application.job']);
        $app = $interview->application;
        $candidate = $app?->applicant;
        $job = $app?->job;

        return $this->successResponse([
            'interview_id' => $interview->interview_id,
            'application_id' => $interview->application_id,
            'interview_date' => $interview->interview_date?->format('Y-m-d'),
            'interview_time' => $interview->interview_time,
            'interview_platform' => $interview->interview_platform,
            'meeting_link_or_location' => $interview->meeting_link_or_location,
            'interview_status' => $interview->interview_status,
            'interviewer_notes' => $interview->interviewer_notes,
            'candidate' => [
                'user_id' => $candidate?->user_id,
                'full_name' => $candidate?->full_name,
                'email' => $candidate?->email,
                'phone' => $candidate?->phone,
                'headline' => $candidate?->seekerProfile?->headline,
            ],
            'job' => [
                'job_id' => $job?->job_id,
                'job_title' => $job?->job_title,
            ],
        ], 'Interview retrieved successfully.');
    }

    /**
     * Update/reschedule interview
     */
    public function update(Request $request, $id): JsonResponse
    {
        $user = $request->user();

        $interview = $this->getOwnedInterview($user->user_id, $id);
        if (!$interview) {
            return $this->errorResponse('Interview not found or access denied.', null, 404);
        }

        $validated = $request->validate([
            'interview_date' => ['required', 'date_format:Y-m-d'],
            'interview_time' => ['required'],
            'interview_platform' => ['required', 'string', Rule::in(['online', 'in_person', 'phone', 'other'])],
            'meeting_link_or_location' => ['nullable', 'string', 'max:1000'],
            'interview_status' => ['nullable', 'string', Rule::in(['scheduled', 'completed', 'cancelled', 'rescheduled', 'no_show'])],
        ]);

        $interview->update([
            'interview_date' => $validated['interview_date'],
            'interview_time' => $validated['interview_time'],
            'interview_platform' => $validated['interview_platform'],
            'meeting_link_or_location' => $validated['meeting_link_or_location'] ?? $interview->meeting_link_or_location,
            'interview_status' => $validated['interview_status'] ?? 'rescheduled',
        ]);

        return $this->successResponse([
            'interview_id' => $interview->interview_id,
            'application_id' => $interview->application_id,
            'interview_date' => $interview->interview_date?->format('Y-m-d'),
            'interview_time' => $interview->interview_time,
            'interview_platform' => $interview->interview_platform,
            'meeting_link_or_location' => $interview->meeting_link_or_location,
            'interview_status' => $interview->interview_status,
        ], 'Interview updated successfully.');
    }

    /**
     * Mark interview completed
     */
    public function complete(Request $request, $id): JsonResponse
    {
        $user = $request->user();

        $interview = $this->getOwnedInterview($user->user_id, $id);
        if (!$interview) {
            return $this->errorResponse('Interview not found or access denied.', null, 404);
        }

        $validated = $request->validate([
            'interviewer_notes' => ['nullable', 'string'],
        ]);

        $interview->update([
            'interview_status' => 'completed',
            'interviewer_notes' => $validated['interviewer_notes'] ?? $interview->interviewer_notes,
        ]);

        return $this->successResponse([
            'interview_id' => $interview->interview_id,
            'interview_status' => 'completed',
        ], 'Interview marked as completed.');
    }

    /**
     * Cancel interview
     */
    public function cancel(Request $request, $id): JsonResponse
    {
        $user = $request->user();

        $interview = $this->getOwnedInterview($user->user_id, $id);
        if (!$interview) {
            return $this->errorResponse('Interview not found or access denied.', null, 404);
        }

        $validated = $request->validate([
            'reason' => ['nullable', 'string'],
        ]);

        $interview->update([
            'interview_status' => 'cancelled',
            'interviewer_notes' => $validated['reason'] ? ("Cancellation reason: " . $validated['reason']) : $interview->interviewer_notes,
        ]);

        return $this->successResponse([
            'interview_id' => $interview->interview_id,
            'interview_status' => 'cancelled',
        ], 'Interview cancelled successfully.');
    }
}
