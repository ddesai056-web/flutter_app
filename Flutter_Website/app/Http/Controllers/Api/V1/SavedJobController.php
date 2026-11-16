<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Traits\ApiResponse;
use App\Models\Job;
use App\Models\SavedJob;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class SavedJobController extends Controller
{
    use ApiResponse;

    /**
     * List saved jobs
     */
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();

        $query = SavedJob::with(['job.company', 'job.category', 'job.skills'])
            ->where('user_id', $user->user_id)
            ->orderByDesc('saved_at');

        $perPage = min((int) $request->input('per_page', 10), 50);
        $paginator = $query->paginate($perPage);

        return $this->paginatedResponse($paginator, 'Saved jobs retrieved successfully.', function ($saved) use ($user) {
            $card = JobController::formatJobCard($saved->job, $user, [$saved->job_id]);
            $card['is_saved'] = true;

            return array_merge([
                'saved_job_id' => $saved->saved_job_id,
                'saved_at' => $saved->saved_at?->toIso8601String(),
            ], $card);
        });
    }

    /**
     * Save a job
     */
    public function store(Request $request, $jobId): JsonResponse
    {
        $user = $request->user();

        $job = Job::find($jobId);
        if (!$job) {
            return $this->errorResponse('Job not found.', null, 404);
        }

        $saved = SavedJob::firstOrCreate(
            ['user_id' => $user->user_id, 'job_id' => $job->job_id],
            ['saved_at' => now()]
        );

        $status = $saved->wasRecentlyCreated ? 201 : 200;

        return $this->successResponse([
            'saved_job_id' => $saved->saved_job_id,
            'job_id' => $job->job_id,
            'is_saved' => true,
            'saved_at' => $saved->saved_at?->toIso8601String(),
        ], 'Job saved successfully.', $status);
    }

    /**
     * Unsave a job
     */
    public function destroy(Request $request, $jobId): JsonResponse
    {
        $user = $request->user();

        SavedJob::where('user_id', $user->user_id)->where('job_id', $jobId)->delete();

        return $this->successResponse([
            'job_id' => (int) $jobId,
            'is_saved' => false,
        ], 'Job removed from saved jobs.');
    }
}
