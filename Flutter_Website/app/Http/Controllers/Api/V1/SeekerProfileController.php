<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Traits\ApiResponse;
use App\Models\JobSeekerProfile;
use App\Models\Skill;
use App\Models\UserEmploymentPreference;
use App\Models\UserSkill;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;

class SeekerProfileController extends Controller
{
    use ApiResponse;

    /**
     * Get complete seeker profile
     */
    public function show(Request $request): JsonResponse
    {
        $user = $request->user();

        $profile = JobSeekerProfile::firstOrCreate(['user_id' => $user->user_id]);

        $userSkills = UserSkill::with('skill')
            ->where('user_id', $user->user_id)
            ->get()
            ->map(function ($us) {
                return [
                    'skill_id' => $us->skill?->skill_id,
                    'skill_name' => $us->skill?->skill_name,
                    'proficiency_level' => $us->proficiency_level,
                ];
            })->all();

        $employmentPreferences = UserEmploymentPreference::where('user_id', $user->user_id)
            ->pluck('employment_type')
            ->all();

        $experiences = $user->workExperiences->map(function ($exp) {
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

        $educations = $user->educations->map(function ($edu) {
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

        $projects = $user->projects()->with('technologies')->get()->map(function ($proj) {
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
                'technologies' => $proj->technologies->pluck('technology_name')->all(),
            ];
        })->all();

        $certifications = $user->certifications->map(function ($cert) {
            return [
                'certification_id' => $cert->certification_id,
                'certification_name' => $cert->certification_name,
                'issuing_organization' => $cert->issuing_organization,
                'issue_date' => $cert->issue_date?->format('Y-m-d'),
                'expiry_date' => $cert->expiry_date?->format('Y-m-d'),
                'credential_id' => $cert->credential_id,
                'credential_url' => $cert->credential_url,
                'certificate_file_url' => $cert->certificate_file_url,
            ];
        })->all();

        $resumes = $user->resumes->map(function ($res) {
            return [
                'resume_id' => $res->resume_id,
                'file_name' => $res->file_name,
                'file_type' => $res->file_type,
                'file_size_bytes' => $res->file_size_bytes,
                'ats_score' => $res->ats_score,
                'is_primary' => (bool) $res->is_primary,
                'uploaded_at' => $res->uploaded_at?->toIso8601String(),
                'preview_url' => $res->preview_url,
                'download_url' => $res->download_url,
            ];
        })->all();

        return $this->successResponse([
            'user' => [
                'user_id' => $user->user_id,
                'first_name' => $user->first_name,
                'last_name' => $user->last_name,
                'email' => $user->email,
                'phone' => $user->phone,
                'location' => $user->location,
                'profile_photo_url' => $user->profile_photo_url,
            ],
            'profile' => [
                'headline' => $profile->headline,
                'about_me' => $profile->about_me,
                'current_job_title' => $profile->current_job_title,
                'desired_job_title' => $profile->desired_job_title,
                'experience_level' => $profile->experience_level,
                'total_experience_years' => $profile->total_experience_years !== null ? (float) $profile->total_experience_years : null,
                'preferred_location' => $profile->preferred_location,
            ],
            'skills' => $userSkills,
            'employment_preferences' => $employmentPreferences,
            'work_experiences' => $experiences,
            'educations' => $educations,
            'projects' => $projects,
            'certifications' => $certifications,
            'resumes' => $resumes,
        ], 'Profile retrieved successfully.');
    }

    /**
     * Update seeker professional profile
     */
    public function update(Request $request): JsonResponse
    {
        $user = $request->user();

        $validated = $request->validate([
            'headline' => ['nullable', 'string', 'max:200'],
            'about_me' => ['nullable', 'string'],
            'current_job_title' => ['nullable', 'string', 'max:150'],
            'desired_job_title' => ['nullable', 'string', 'max:150'],
            'experience_level' => ['nullable', 'string', 'max:100'],
            'total_experience_years' => ['nullable', 'numeric', 'min:0', 'max:99.9'],
            'preferred_location' => ['nullable', 'string', 'max:255'],
        ]);

        $profile = JobSeekerProfile::updateOrCreate(
            ['user_id' => $user->user_id],
            $validated
        );

        return $this->successResponse([
            'headline' => $profile->headline,
            'about_me' => $profile->about_me,
            'current_job_title' => $profile->current_job_title,
            'desired_job_title' => $profile->desired_job_title,
            'experience_level' => $profile->experience_level,
            'total_experience_years' => $profile->total_experience_years !== null ? (float) $profile->total_experience_years : null,
            'preferred_location' => $profile->preferred_location,
        ], 'Profile updated successfully.');
    }

    /**
     * Replace employment preferences
     */
    public function updatePreferences(Request $request): JsonResponse
    {
        $user = $request->user();

        $validated = $request->validate([
            'employment_types' => ['required', 'array'],
            'employment_types.*' => ['string', Rule::in(['full_time', 'part_time', 'contract', 'freelance', 'internship', 'remote'])],
        ]);

        DB::transaction(function () use ($user, $validated) {
            UserEmploymentPreference::where('user_id', $user->user_id)->delete();

            foreach ($validated['employment_types'] as $type) {
                UserEmploymentPreference::create([
                    'user_id' => $user->user_id,
                    'employment_type' => $type,
                ]);
            }
        });

        return $this->successResponse([
            'employment_types' => $validated['employment_types'],
        ], 'Employment preferences updated successfully.');
    }

    /**
     * Replace seeker's skills
     */
    public function updateSkills(Request $request): JsonResponse
    {
        $user = $request->user();

        $validated = $request->validate([
            'skills' => ['required', 'array'],
            'skills.*.skill_name' => ['required', 'string', 'max:100'],
            'skills.*.proficiency_level' => ['nullable', 'string', Rule::in(['beginner', 'intermediate', 'advanced', 'expert'])],
        ]);

        $resultSkills = DB::transaction(function () use ($user, $validated) {
            UserSkill::where('user_id', $user->user_id)->delete();

            $saved = [];
            foreach ($validated['skills'] as $item) {
                $skill = Skill::firstOrCreate([
                    'skill_name' => trim($item['skill_name']),
                ]);

                UserSkill::create([
                    'user_id' => $user->user_id,
                    'skill_id' => $skill->skill_id,
                    'proficiency_level' => $item['proficiency_level'] ?? null,
                ]);

                $saved[] = [
                    'skill_id' => $skill->skill_id,
                    'skill_name' => $skill->skill_name,
                    'proficiency_level' => $item['proficiency_level'] ?? null,
                ];
            }

            return $saved;
        });

        return $this->successResponse([
            'skills' => $resultSkills,
        ], 'Skills updated successfully.');
    }
}
