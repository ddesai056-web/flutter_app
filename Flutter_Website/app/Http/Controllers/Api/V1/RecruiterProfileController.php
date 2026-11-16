<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Traits\ApiResponse;
use App\Models\Company;
use App\Models\RecruiterProfile;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;

class RecruiterProfileController extends Controller
{
    use ApiResponse;

    /**
     * Get recruiter profile and company
     */
    public function show(Request $request): JsonResponse
    {
        $user = $request->user();

        $recruiterProfile = RecruiterProfile::firstOrCreate(['user_id' => $user->user_id]);
        $company = Company::where('recruiter_user_id', $user->user_id)->latest('company_id')->first();

        return $this->successResponse([
            'recruiter' => [
                'user_id' => $user->user_id,
                'first_name' => $user->first_name,
                'last_name' => $user->last_name,
                'full_name' => $user->full_name,
                'email' => $user->email,
                'phone' => $user->phone,
                'gender' => $user->gender,
                'profile_photo_url' => $user->profile_photo_url,
                'designation' => $recruiterProfile->designation,
                'department' => $recruiterProfile->department,
            ],
            'company' => $company ? [
                'company_id' => $company->company_id,
                'company_name' => $company->company_name,
                'industry' => $company->industry,
                'website' => $company->website,
                'company_email' => $company->company_email,
                'company_phone' => $company->company_phone,
                'city' => $company->city,
                'full_address' => $company->full_address,
                'description' => $company->description,
                'logo_url' => $company->logo_url,
                'company_size' => $company->company_size,
                'founded_year' => $company->founded_year,
                'approval_status' => $company->approval_status,
                'company_status' => $company->company_status,
            ] : null,
        ], 'Recruiter profile retrieved successfully.');
    }

    /**
     * Update recruiter personal information
     */
    public function update(Request $request): JsonResponse
    {
        $user = $request->user();

        if ($request->filled('full_name') && (!$request->filled('first_name') || !$request->filled('last_name'))) {
            $parts = explode(' ', trim($request->input('full_name')), 2);
            $request->merge([
                'first_name' => $parts[0] ?? $user->first_name ?? 'Recruiter',
                'last_name' => $parts[1] ?? $user->last_name ?? '',
            ]);
        }

        if ($request->filled('gender')) {
            $request->merge(['gender' => strtolower(trim((string)$request->input('gender')))]);
        }

        $validated = $request->validate([
            'first_name' => ['sometimes', 'nullable', 'string', 'max:100'],
            'last_name' => ['sometimes', 'nullable', 'string', 'max:100'],
            'phone' => ['nullable', 'string', 'max:25'],
            'gender' => ['nullable', 'string', Rule::in(['male', 'female', 'other', 'prefer_not_to_say'])],
            'designation' => ['nullable', 'string', 'max:150'],
            'department' => ['nullable', 'string', 'max:150'],
        ]);

        $recruiterProfile = DB::transaction(function () use ($user, $validated) {
            $userData = [];
            if (isset($validated['first_name']) && $validated['first_name'] !== null) {
                $userData['first_name'] = $validated['first_name'];
            }
            if (isset($validated['last_name']) && $validated['last_name'] !== null) {
                $userData['last_name'] = $validated['last_name'];
            }
            if (array_key_exists('phone', $validated)) {
                $userData['phone'] = $validated['phone'];
            }
            if (array_key_exists('gender', $validated)) {
                $userData['gender'] = $validated['gender'];
            }

            if (!empty($userData)) {
                $user->update($userData);
            }

            return RecruiterProfile::updateOrCreate(
                ['user_id' => $user->user_id],
                [
                    'designation' => $validated['designation'] ?? null,
                    'department' => $validated['department'] ?? null,
                ]
            );
        });

        return $this->successResponse([
            'user_id' => $user->user_id,
            'first_name' => $user->first_name,
            'last_name' => $user->last_name,
            'full_name' => $user->full_name,
            'email' => $user->email,
            'phone' => $user->phone,
            'gender' => $user->gender,
            'profile_photo_url' => $user->profile_photo_url,
            'designation' => $recruiterProfile->designation,
            'department' => $recruiterProfile->department,
        ], 'Recruiter profile updated successfully.');
    }
}
