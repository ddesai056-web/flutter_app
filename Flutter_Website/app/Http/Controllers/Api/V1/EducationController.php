<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Traits\ApiResponse;
use App\Models\Education;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class EducationController extends Controller
{
    use ApiResponse;

    /**
     * List education
     */
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();

        $educations = Education::where('user_id', $user->user_id)
            ->orderBy('display_order')
            ->orderByDesc('start_year')
            ->get()
            ->map(function ($edu) {
                return [
                    'education_id' => $edu->education_id,
                    'education_level' => $edu->education_level,
                    'degree_major' => $edu->degree_major,
                    'school_university' => $edu->school_university,
                    'start_year' => $edu->start_year,
                    'end_year' => $edu->end_year,
                    'grade' => $edu->grade,
                ];
            })->all();

        return $this->successResponse($educations, 'Education list retrieved successfully.');
    }

    /**
     * Add education
     */
    public function store(Request $request): JsonResponse
    {
        $user = $request->user();

        $validated = $request->validate([
            'education_level' => ['nullable', 'string', 'max:100'],
            'degree_major' => ['required', 'string', 'max:200'],
            'school_university' => ['required', 'string', 'max:200'],
            'start_year' => ['nullable', 'integer', 'digits:4'],
            'end_year' => ['nullable', 'integer', 'digits:4'],
            'grade' => ['nullable', 'string', 'max:50'],
        ]);

        $education = Education::create(array_merge($validated, [
            'user_id' => $user->user_id,
        ]));

        return $this->successResponse([
            'education_id' => $education->education_id,
            'education_level' => $education->education_level,
            'degree_major' => $education->degree_major,
            'school_university' => $education->school_university,
            'start_year' => $education->start_year,
            'end_year' => $education->end_year,
            'grade' => $education->grade,
        ], 'Education added successfully.', 201);
    }

    /**
     * Update education
     */
    public function update(Request $request, $id): JsonResponse
    {
        $user = $request->user();

        $education = Education::where('user_id', $user->user_id)
            ->where('education_id', $id)
            ->first();

        if (!$education) {
            return $this->errorResponse('Education record not found.', null, 404);
        }

        $validated = $request->validate([
            'education_level' => ['nullable', 'string', 'max:100'],
            'degree_major' => ['required', 'string', 'max:200'],
            'school_university' => ['required', 'string', 'max:200'],
            'start_year' => ['nullable', 'integer', 'digits:4'],
            'end_year' => ['nullable', 'integer', 'digits:4'],
            'grade' => ['nullable', 'string', 'max:50'],
        ]);

        $education->update($validated);

        return $this->successResponse([
            'education_id' => $education->education_id,
            'education_level' => $education->education_level,
            'degree_major' => $education->degree_major,
            'school_university' => $education->school_university,
            'start_year' => $education->start_year,
            'end_year' => $education->end_year,
            'grade' => $education->grade,
        ], 'Education updated successfully.');
    }

    /**
     * Delete education
     */
    public function destroy(Request $request, $id): JsonResponse
    {
        $user = $request->user();

        $deleted = Education::where('user_id', $user->user_id)
            ->where('education_id', $id)
            ->delete();

        if (!$deleted) {
            return $this->errorResponse('Education record not found.', null, 404);
        }

        return $this->successResponse(null, 'Education deleted successfully.');
    }
}
