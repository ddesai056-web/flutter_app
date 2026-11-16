<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Traits\ApiResponse;
use App\Models\Project;
use App\Models\ProjectTechnology;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class ProjectController extends Controller
{
    use ApiResponse;

    /**
     * Format project response
     */
    private function formatProject(Project $proj): array
    {
        return [
            'project_id' => $proj->project_id,
            'project_title' => $proj->project_title,
            'category' => $proj->category,
            'user_role' => $proj->user_role,
            'is_ongoing' => (bool) $proj->is_ongoing,
            'start_month' => $proj->start_month,
            'start_year' => $proj->start_year,
            'end_month' => $proj->end_month,
            'end_year' => $proj->end_year,
            'description' => $proj->description,
            'project_url' => $proj->project_url,
            'technologies' => $proj->technologies->pluck('technology_name')->values()->all(),
        ];
    }

    /**
     * List projects
     */
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();

        $projects = Project::with('technologies')
            ->where('user_id', $user->user_id)
            ->orderBy('display_order')
            ->orderByDesc('start_year')
            ->get()
            ->map(fn($proj) => $this->formatProject($proj))
            ->all();

        return $this->successResponse($projects, 'Projects retrieved successfully.');
    }

    /**
     * Add project
     */
    public function store(Request $request): JsonResponse
    {
        $user = $request->user();

        $validated = $request->validate([
            'project_title' => ['required', 'string', 'max:200'],
            'category' => ['nullable', 'string', 'max:100'],
            'user_role' => ['required', 'string', 'max:150'],
            'is_ongoing' => ['nullable', 'boolean'],
            'start_month' => ['nullable', 'integer', 'between:1,12'],
            'start_year' => ['nullable', 'integer', 'digits:4'],
            'end_month' => ['nullable', 'integer', 'between:1,12'],
            'end_year' => ['nullable', 'integer', 'digits:4'],
            'description' => ['required', 'string'],
            'project_url' => ['nullable', 'string', 'max:500'],
            'technologies' => ['nullable', 'array'],
            'technologies.*' => ['string', 'max:100'],
        ]);

        $project = DB::transaction(function () use ($user, $validated) {
            $proj = Project::create([
                'user_id' => $user->user_id,
                'project_title' => $validated['project_title'],
                'category' => $validated['category'] ?? null,
                'user_role' => $validated['user_role'],
                'is_ongoing' => $validated['is_ongoing'] ?? false,
                'start_month' => $validated['start_month'] ?? null,
                'start_year' => $validated['start_year'] ?? null,
                'end_month' => $validated['end_month'] ?? null,
                'end_year' => $validated['end_year'] ?? null,
                'description' => $validated['description'],
                'project_url' => $validated['project_url'] ?? null,
            ]);

            if (!empty($validated['technologies'])) {
                foreach ($validated['technologies'] as $tech) {
                    ProjectTechnology::create([
                        'project_id' => $proj->project_id,
                        'technology_name' => trim($tech),
                    ]);
                }
            }

            return $proj->load('technologies');
        });

        return $this->successResponse($this->formatProject($project), 'Project created successfully.', 201);
    }

    /**
     * View project
     */
    public function show(Request $request, $id): JsonResponse
    {
        $user = $request->user();

        $project = Project::with('technologies')
            ->where('user_id', $user->user_id)
            ->where('project_id', $id)
            ->first();

        if (!$project) {
            return $this->errorResponse('Project not found.', null, 404);
        }

        return $this->successResponse($this->formatProject($project), 'Project retrieved successfully.');
    }

    /**
     * Update project
     */
    public function update(Request $request, $id): JsonResponse
    {
        $user = $request->user();

        $project = Project::where('user_id', $user->user_id)
            ->where('project_id', $id)
            ->first();

        if (!$project) {
            return $this->errorResponse('Project not found.', null, 404);
        }

        $validated = $request->validate([
            'project_title' => ['required', 'string', 'max:200'],
            'category' => ['nullable', 'string', 'max:100'],
            'user_role' => ['required', 'string', 'max:150'],
            'is_ongoing' => ['nullable', 'boolean'],
            'start_month' => ['nullable', 'integer', 'between:1,12'],
            'start_year' => ['nullable', 'integer', 'digits:4'],
            'end_month' => ['nullable', 'integer', 'between:1,12'],
            'end_year' => ['nullable', 'integer', 'digits:4'],
            'description' => ['required', 'string'],
            'project_url' => ['nullable', 'string', 'max:500'],
            'technologies' => ['nullable', 'array'],
            'technologies.*' => ['string', 'max:100'],
        ]);

        $project = DB::transaction(function () use ($project, $validated) {
            $project->update([
                'project_title' => $validated['project_title'],
                'category' => $validated['category'] ?? null,
                'user_role' => $validated['user_role'],
                'is_ongoing' => $validated['is_ongoing'] ?? false,
                'start_month' => $validated['start_month'] ?? null,
                'start_year' => $validated['start_year'] ?? null,
                'end_month' => $validated['end_month'] ?? null,
                'end_year' => $validated['end_year'] ?? null,
                'description' => $validated['description'],
                'project_url' => $validated['project_url'] ?? null,
            ]);

            if (isset($validated['technologies'])) {
                ProjectTechnology::where('project_id', $project->project_id)->delete();
                foreach ($validated['technologies'] as $tech) {
                    ProjectTechnology::create([
                        'project_id' => $project->project_id,
                        'technology_name' => trim($tech),
                    ]);
                }
            }

            return $project->load('technologies');
        });

        return $this->successResponse($this->formatProject($project), 'Project updated successfully.');
    }

    /**
     * Delete project
     */
    public function destroy(Request $request, $id): JsonResponse
    {
        $user = $request->user();

        $deleted = Project::where('user_id', $user->user_id)
            ->where('project_id', $id)
            ->delete();

        if (!$deleted) {
            return $this->errorResponse('Project not found.', null, 404);
        }

        return $this->successResponse(null, 'Project deleted successfully.');
    }
}
