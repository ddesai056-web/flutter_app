<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Traits\ApiResponse;
use App\Models\Certification;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

class CertificationController extends Controller
{
    use ApiResponse;

    /**
     * List certifications
     */
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();

        $certifications = Certification::where('user_id', $user->user_id)
            ->orderByDesc('issue_date')
            ->get()
            ->map(function ($cert) {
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

        return $this->successResponse($certifications, 'Certifications retrieved successfully.');
    }

    /**
     * Add certification
     */
    public function store(Request $request): JsonResponse
    {
        $user = $request->user();

        $validated = $request->validate([
            'certification_name' => ['required', 'string', 'max:200'],
            'issuing_organization' => ['nullable', 'string', 'max:200'],
            'issue_date' => ['nullable', 'date_format:Y-m-d'],
            'expiry_date' => ['nullable', 'date_format:Y-m-d'],
            'credential_id' => ['nullable', 'string', 'max:150'],
            'credential_url' => ['nullable', 'string', 'max:500'],
        ]);

        $certification = Certification::create(array_merge($validated, [
            'user_id' => $user->user_id,
        ]));

        return $this->successResponse([
            'certification_id' => $certification->certification_id,
            'certification_name' => $certification->certification_name,
            'issuing_organization' => $certification->issuing_organization,
            'issue_date' => $certification->issue_date?->format('Y-m-d'),
            'expiry_date' => $certification->expiry_date?->format('Y-m-d'),
            'credential_id' => $certification->credential_id,
            'credential_url' => $certification->credential_url,
            'certificate_file_url' => $certification->certificate_file_url,
        ], 'Certification created successfully.', 201);
    }

    /**
     * Update certification
     */
    public function update(Request $request, $id): JsonResponse
    {
        $user = $request->user();

        $certification = Certification::where('user_id', $user->user_id)
            ->where('certification_id', $id)
            ->first();

        if (!$certification) {
            return $this->errorResponse('Certification not found.', null, 404);
        }

        $validated = $request->validate([
            'certification_name' => ['required', 'string', 'max:200'],
            'issuing_organization' => ['nullable', 'string', 'max:200'],
            'issue_date' => ['nullable', 'date_format:Y-m-d'],
            'expiry_date' => ['nullable', 'date_format:Y-m-d'],
            'credential_id' => ['nullable', 'string', 'max:150'],
            'credential_url' => ['nullable', 'string', 'max:500'],
        ]);

        $certification->update($validated);

        return $this->successResponse([
            'certification_id' => $certification->certification_id,
            'certification_name' => $certification->certification_name,
            'issuing_organization' => $certification->issuing_organization,
            'issue_date' => $certification->issue_date?->format('Y-m-d'),
            'expiry_date' => $certification->expiry_date?->format('Y-m-d'),
            'credential_id' => $certification->credential_id,
            'credential_url' => $certification->credential_url,
            'certificate_file_url' => $certification->certificate_file_url,
        ], 'Certification updated successfully.');
    }

    /**
     * Upload/replace certificate file
     */
    public function uploadFile(Request $request, $id): JsonResponse
    {
        $user = $request->user();

        $certification = Certification::where('user_id', $user->user_id)
            ->where('certification_id', $id)
            ->first();

        if (!$certification) {
            return $this->errorResponse('Certification not found.', null, 404);
        }

        $request->validate([
            'certificate_file' => ['required', 'file', 'mimes:pdf,jpg,jpeg,png', 'max:5120'],
        ]);

        if ($certification->certificate_file_path && Storage::disk('public')->exists($certification->certificate_file_path)) {
            Storage::disk('public')->delete($certification->certificate_file_path);
        }

        $path = $request->file('certificate_file')->store('certificates', 'public');
        $certification->update(['certificate_file_path' => $path]);

        return $this->successResponse([
            'certification_id' => $certification->certification_id,
            'certificate_file_url' => $certification->certificate_file_url,
        ], 'Certificate file uploaded successfully.');
    }

    /**
     * Download or view certificate file
     */
    public function getFile(Request $request, $id)
    {
        $user = $request->user();

        $certification = Certification::where('user_id', $user->user_id)
            ->where('certification_id', $id)
            ->first();

        if (!$certification || !Storage::disk('public')->exists($certification->certificate_file_path)) {
            return $this->errorResponse('Certificate file not found.', null, 404);
        }

        return Storage::disk('public')->response($certification->certificate_file_path);
    }

    /**
     * Delete certification
     */
    public function destroy(Request $request, $id): JsonResponse
    {
        $user = $request->user();

        $certification = Certification::where('user_id', $user->user_id)
            ->where('certification_id', $id)
            ->first();

        if (!$certification) {
            return $this->errorResponse('Certification not found.', null, 404);
        }

        if ($certification->certificate_file_path && Storage::disk('public')->exists($certification->certificate_file_path)) {
            Storage::disk('public')->delete($certification->certificate_file_path);
        }

        $certification->delete();

        return $this->successResponse(null, 'Certification deleted successfully.');
    }
}
