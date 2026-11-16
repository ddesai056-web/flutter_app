<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Traits\ApiResponse;
use App\Models\Interview;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class SeekerInterviewController extends Controller
{
    use ApiResponse;

    /**
     * List interviews for job seeker
     */
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();

        $query = Interview::with(['application.job.company'])
            ->whereHas('application', function ($q) use ($user) {
                $q->where('applicant_user_id', $user->user_id);
            });

        if ($request->filled('status')) {
            $query->where('interview_status', $request->status);
        }

        if ($request->filled('upcoming')) {
            $upcoming = filter_var($request->upcoming, FILTER_VALIDATE_BOOLEAN);
            if ($upcoming) {
                $query->where('interview_date', '>=', now()->toDateString())
                      ->where('interview_status', 'scheduled');
            }
        }

        $query->orderBy('interview_date', 'asc')->orderBy('interview_time', 'asc');

        $perPage = min((int) $request->input('per_page', 10), 50);
        $paginator = $query->paginate($perPage);

        return $this->paginatedResponse($paginator, 'Interviews retrieved successfully.', function ($interview) {
            $app = $interview->application;
            $job = $app?->job;

            return [
                'interview_id' => $interview->interview_id,
                'application_id' => $interview->application_id,
                'interview_date' => $interview->interview_date?->format('Y-m-d'),
                'interview_time' => $interview->interview_time,
                'interview_platform' => $interview->interview_platform,
                'meeting_link_or_location' => $interview->meeting_link_or_location,
                'interview_status' => $interview->interview_status,
                'job' => [
                    'job_id' => $job?->job_id,
                    'job_title' => $job?->job_title,
                    'company_name' => $job?->company?->company_name,
                ],
            ];
        });
    }
}
