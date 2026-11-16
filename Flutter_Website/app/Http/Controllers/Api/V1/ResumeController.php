<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Traits\ApiResponse;
use App\Models\Resume;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Symfony\Component\HttpFoundation\BinaryFileResponse;

class ResumeController extends Controller
{
    use ApiResponse;

    /**
     * List own resumes
     */
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();

        $resumes = Resume::where('user_id', $user->user_id)
            ->orderByDesc('is_primary')
            ->orderByDesc('uploaded_at')
            ->get()
            ->map(function ($res) {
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

        return $this->successResponse($resumes, 'Resumes retrieved successfully.');
    }

    /**
     * Upload resume
     */
    public function store(Request $request): JsonResponse
    {
        $user = $request->user();

        $request->validate([
            'resume' => ['required', 'file', 'mimes:pdf,doc,docx', 'max:5120'],
            'is_primary' => ['nullable', 'boolean'],
        ]);

        $file = $request->file('resume');
        $fileName = $file->getClientOriginalName();
        $extension = strtolower($file->getClientOriginalExtension());
        $fileSize = $file->getSize();

        $path = $file->store('resumes', 'public');
        $isPrimary = filter_var($request->input('is_primary', false), FILTER_VALIDATE_BOOLEAN);

        $resume = DB::transaction(function () use ($user, $fileName, $path, $extension, $fileSize, $isPrimary) {
            if ($isPrimary) {
                Resume::where('user_id', $user->user_id)->update(['is_primary' => false]);
            } else {
                // If this is first resume, set as primary
                $hasResumes = Resume::where('user_id', $user->user_id)->exists();
                if (!$hasResumes) {
                    $isPrimary = true;
                }
            }

            return Resume::create([
                'user_id' => $user->user_id,
                'file_name' => $fileName,
                'file_path' => $path,
                'file_type' => in_array($extension, ['doc', 'docx']) ? $extension : 'pdf',
                'file_size_bytes' => $fileSize,
                'ats_score' => null,
                'is_primary' => $isPrimary,
                'uploaded_at' => now(),
            ]);
        });

        return $this->successResponse([
            'resume_id' => $resume->resume_id,
            'file_name' => $resume->file_name,
            'file_type' => $resume->file_type,
            'file_size_bytes' => $resume->file_size_bytes,
            'ats_score' => $resume->ats_score,
            'is_primary' => (bool) $resume->is_primary,
            'uploaded_at' => $resume->uploaded_at?->toIso8601String(),
        ], 'Resume uploaded successfully.', 201);
    }

    /**
     * Set primary resume
     */
    public function setPrimary(Request $request, $id): JsonResponse
    {
        $user = $request->user();

        $resume = Resume::where('user_id', $user->user_id)
            ->where('resume_id', $id)
            ->first();

        if (!$resume) {
            return $this->errorResponse('Resume not found.', null, 404);
        }

        DB::transaction(function () use ($user, $resume) {
            Resume::where('user_id', $user->user_id)->update(['is_primary' => false]);
            $resume->update(['is_primary' => true]);
        });

        return $this->successResponse([
            'resume_id' => $resume->resume_id,
            'is_primary' => true,
        ], 'Primary resume updated successfully.');
    }

    /**
     * Preview resume (inline)
     */
    public function preview(Request $request, $id)
    {
        $user = $request->user();

        $resume = Resume::where('user_id', $user->user_id)
            ->where('resume_id', $id)
            ->first();

        if (!$resume || !Storage::disk('public')->exists($resume->file_path)) {
            return $this->errorResponse('Resume file not found.', null, 404);
        }

        $fullPath = Storage::disk('public')->path($resume->file_path);
        return response()->file($fullPath, [
            'Content-Disposition' => 'inline; filename="' . $resume->file_name . '"',
        ]);
    }

    /**
     * Download resume (attachment)
     */
    public function download(Request $request, $id)
    {
        $user = $request->user();

        $resume = Resume::where('user_id', $user->user_id)
            ->where('resume_id', $id)
            ->first();

        if (!$resume || !Storage::disk('public')->exists($resume->file_path)) {
            return $this->errorResponse('Resume file not found.', null, 404);
        }

        return Storage::disk('public')->download($resume->file_path, $resume->file_name);
    }

    /**
     * Delete own resume
     */
    public function destroy(Request $request, $id): JsonResponse
    {
        $user = $request->user();

        $resume = Resume::where('user_id', $user->user_id)
            ->where('resume_id', $id)
            ->first();

        if (!$resume) {
            return $this->errorResponse('Resume not found.', null, 404);
        }

        DB::transaction(function () use ($resume) {
            // Nullify references in applications
            DB::table('applications')->where('resume_id', $resume->resume_id)->update(['resume_id' => null]);

            if (Storage::disk('public')->exists($resume->file_path)) {
                Storage::disk('public')->delete($resume->file_path);
            }

            $resume->delete();
        });

        return $this->successResponse(null, 'Resume deleted successfully.');
    }
}
