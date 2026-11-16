<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Traits\ApiResponse;
use App\Models\Company;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

class RecruiterCompanyController extends Controller
{
    use ApiResponse;

    /**
     * Update company information
     */
    public function update(Request $request): JsonResponse
    {
        $user = $request->user();

        $company = Company::where('recruiter_user_id', $user->user_id)->latest('company_id')->first();

        $validated = $request->validate([
            'company_name' => ['required', 'string', 'max:200'],
            'industry' => ['nullable', 'string', 'max:150'],
            'website' => ['nullable', 'string', 'max:255'],
            'company_email' => ['nullable', 'string', 'email', 'max:191'],
            'company_phone' => ['nullable', 'string', 'max:25'],
            'city' => ['nullable', 'string', 'max:100'],
            'full_address' => ['nullable', 'string'],
            'description' => ['nullable', 'string'],
            'company_size' => ['nullable', 'string', 'max:80'],
            'founded_year' => ['nullable', 'integer', 'digits:4'],
        ]);

        if ($company) {
            $company->update($validated);
        } else {
            $company = Company::create(array_merge($validated, [
                'recruiter_user_id' => $user->user_id,
                'approval_status' => 'pending',
                'company_status' => 'active',
            ]));
        }

        return $this->successResponse([
            'company_id' => $company->company_id,
            'company_name' => $company->company_name,
            'industry' => $company->industry,
            'website' => $company->website,
            'company_email' => $company->company_email,
            'company_phone' => $company->company_phone,
            'city' => $company->city,
            'full_address' => $company->full_address,
            'description' => $company->description,
            'company_size' => $company->company_size,
            'founded_year' => $company->founded_year,
            'logo_url' => $company->logo_url,
            'approval_status' => $company->approval_status,
            'company_status' => $company->company_status,
        ], 'Company updated successfully.');
    }

    /**
     * Upload company logo
     */
    public function uploadLogo(Request $request): JsonResponse
    {
        $user = $request->user();

        $company = Company::where('recruiter_user_id', $user->user_id)->latest('company_id')->first();

        if (!$company) {
            return $this->errorResponse('Company record not found.', null, 404);
        }

        $request->validate([
            'company_logo' => ['required', 'image', 'max:5120'],
        ]);

        if ($company->logo_path && Storage::disk('public')->exists($company->logo_path)) {
            Storage::disk('public')->delete($company->logo_path);
        }

        $path = $request->file('company_logo')->store('company-logos', 'public');
        $company->update(['logo_path' => $path]);

        return $this->successResponse([
            'logo_url' => $company->logo_url,
        ], 'Company logo updated successfully.');
    }

    /**
     * Delete company logo
     */
    public function deleteLogo(Request $request): JsonResponse
    {
        $user = $request->user();

        $company = Company::where('recruiter_user_id', $user->user_id)->latest('company_id')->first();

        if (!$company) {
            return $this->errorResponse('Company record not found.', null, 404);
        }

        if ($company->logo_path && Storage::disk('public')->exists($company->logo_path)) {
            Storage::disk('public')->delete($company->logo_path);
        }

        $company->update(['logo_path' => null]);

        return $this->successResponse([
            'logo_url' => null,
        ], 'Company logo removed successfully.');
    }
}
