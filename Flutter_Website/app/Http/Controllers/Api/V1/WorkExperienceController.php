<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Traits\ApiResponse;
use App\Models\WorkExperience;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class WorkExperienceController extends Controller
{
    use ApiResponse;

    /**
     * List work experiences
     */
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();

        $experiences = WorkExperience::where('user_id', $user->user_id)
            ->orderBy('display_order')
            ->orderByDesc('start_date')
            ->get()
            ->map(function ($exp) {
                return [
                    'experience_id' => $exp->experience_id,
                    'job_title' => $exp->job_title,
                    'company_name' => $exp->company_name,
                    'location' => $exp->location,
                    'start_date' => $exp->start_date?->format('Y-m-d'),
                    'end_date' => $exp->end_date?->format('Y-m-d'),
                    'currently_working' => (bool) $exp->currently_working,
                    'description' => $exp->description,
                ];
            })->all();

        return $this->successResponse($experiences, 'Work experience list retrieved successfully.');
    }

    /**
     * Add work experience
     */
    public function store(Request $request): JsonResponse
    {
        $user = $request->user();

        $validated = $request->validate([
            'job_title' => ['required', 'string', 'max:150'],
            'company_name' => ['required', 'string', 'max:200'],
            'location' => ['nullable', 'string', 'max:255'],
            'start_date' => ['nullable', 'date_format:Y-m-d'],
            'end_date' => ['nullable', 'date_format:Y-m-d'],
            'currently_working' => ['nullable', 'boolean'],
            'description' => ['nullable', 'string'],
        ]);

        $experience = WorkExperience::create(array_merge($validated, [
            'user_id' => $user->user_id,
            'currently_working' => $validated['currently_working'] ?? false,
        ]));

        return $this->successResponse([
            'experience_id' => $experience->experience_id,
            'job_title' => $experience->job_title,
            'company_name' => $experience->company_name,
            'location' => $experience->location,
            'start_date' => $experience->start_date?->format('Y-m-d'),
            'end_date' => $experience->end_date?->format('Y-m-d'),
            'currently_working' => (bool) $experience->currently_working,
            'description' => $experience->description,
        ], 'Work experience added successfully.', 201);
    }

    /**
     * Update work experience
     */
    public function update(Request $request, $id): JsonResponse
    {
        $user = $request->user();

        $experience = WorkExperience::where('user_id', $user->user_id)
            ->where('experience_id', $id)
            ->first();

        if (!$experience) {
            return $this->errorResponse('Work experience record not found.', null, 404);
        }

        $validated = $request->validate([
            'job_title' => ['required', 'string', 'max:150'],
            'company_name' => ['required', 'string', 'max:200'],
            'location' => ['nullable', 'string', 'max:255'],
            'start_date' => ['nullable', 'date_format:Y-m-d'],
            'end_date' => ['nullable', 'date_format:Y-m-d'],
            'currently_working' => ['nullable', 'boolean'],
            'description' => ['nullable', 'string'],
        ]);

        $experience->update($validated);

        return $this->successResponse([
            'experience_id' => $experience->experience_id,
            'job_title' => $experience->job_title,
            'company_name' => $experience->company_name,
            'location' => $experience->location,
            'start_date' => $experience->start_date?->format('Y-m-d'),
            'end_date' => $experience->end_date?->format('Y-m-d'),
            'currently_working' => (bool) $experience->currently_working,
            'description' => $experience->description,
        ], 'Work experience updated successfully.');
    }

    /**
     * Delete work experience
     */
    public function destroy(Request $request, $id): JsonResponse
    {
        $user = $request->user();

        $deleted = WorkExperience::where('user_id', $user->user_id)
            ->where('experience_id', $id)
            ->delete();

        if (!$deleted) {
            return $this->errorResponse('Work experience record not found.', null, 404);
        }

        return $this->successResponse(null, 'Work experience deleted successfully.');
    }
}
