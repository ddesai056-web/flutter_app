<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Traits\ApiResponse;
use App\Models\Skill;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class SkillController extends Controller
{
    use ApiResponse;

    /**
     * List skill catalogue
     */
    public function index(Request $request): JsonResponse
    {
        $query = Skill::query();

        if ($request->filled('search')) {
            $query->where('skill_name', 'like', "%{$request->search}%");
        }

        $query->orderBy('skill_name', 'asc');

        if ($request->filled('page') || $request->filled('per_page')) {
            $perPage = min((int) $request->input('per_page', 20), 100);
            $paginator = $query->paginate($perPage);

            return $this->paginatedResponse($paginator, 'Skills retrieved successfully.', function ($skill) {
                return [
                    'skill_id' => $skill->skill_id,
                    'skill_name' => $skill->skill_name,
                ];
            });
        }

        $skills = $query->limit(50)->get()->map(function ($skill) {
            return [
                'skill_id' => $skill->skill_id,
                'skill_name' => $skill->skill_name,
            ];
        })->all();

        return $this->successResponse($skills, 'Skills retrieved successfully.');
    }
}
