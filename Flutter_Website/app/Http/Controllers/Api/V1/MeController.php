<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Traits\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Storage;
use Illuminate\Validation\Rule;

class MeController extends Controller
{
    use ApiResponse;

    /**
     * Get current user
     */
    public function show(Request $request): JsonResponse
    {
        $user = $request->user();

        return $this->successResponse([
            'user_id' => $user->user_id,
            'role' => $user->role,
            'first_name' => $user->first_name,
            'last_name' => $user->last_name,
            'full_name' => $user->full_name,
            'email' => $user->email,
            'phone' => $user->phone,
            'gender' => $user->gender,
            'profile_photo_url' => $user->profile_photo_url,
            'location' => $user->location,
            'account_status' => $user->account_status,
        ], 'User retrieved successfully.');
    }

    /**
     * Update own account basics
     */
    public function update(Request $request): JsonResponse
    {
        $user = $request->user();

        $validated = $request->validate([
            'first_name' => ['required', 'string', 'max:100'],
            'last_name' => ['required', 'string', 'max:100'],
            'phone' => ['nullable', 'string', 'max:25'],
            'gender' => ['nullable', 'string', Rule::in(['male', 'female', 'other', 'prefer_not_to_say'])],
            'location' => ['nullable', 'string', 'max:255'],
        ]);

        $user->update($validated);

        return $this->successResponse([
            'user_id' => $user->user_id,
            'role' => $user->role,
            'first_name' => $user->first_name,
            'last_name' => $user->last_name,
            'full_name' => $user->full_name,
            'email' => $user->email,
            'phone' => $user->phone,
            'gender' => $user->gender,
            'profile_photo_url' => $user->profile_photo_url,
            'location' => $user->location,
            'account_status' => $user->account_status,
        ], 'User retrieved successfully.');
    }

    /**
     * Upload/change own profile photo
     */
    public function uploadPhoto(Request $request): JsonResponse
    {
        $request->validate([
            'profile_photo' => ['required', 'image', 'max:5120'],
        ]);

        $user = $request->user();

        if ($user->profile_photo && Storage::disk('public')->exists($user->profile_photo)) {
            Storage::disk('public')->delete($user->profile_photo);
        }

        $path = $request->file('profile_photo')->store('profile-photos', 'public');
        $user->update(['profile_photo' => $path]);

        return $this->successResponse([
            'profile_photo_url' => $user->profile_photo_url,
        ], 'Profile photo updated successfully.');
    }

    /**
     * Delete own profile photo
     */
    public function deletePhoto(Request $request): JsonResponse
    {
        $user = $request->user();

        if ($user->profile_photo && Storage::disk('public')->exists($user->profile_photo)) {
            Storage::disk('public')->delete($user->profile_photo);
        }

        $user->update(['profile_photo' => null]);

        return $this->successResponse([
            'profile_photo_url' => null,
        ], 'Profile photo removed successfully.');
    }

    /**
     * Change user password securely
     */
    public function changePassword(Request $request): JsonResponse
    {
        $request->validate([
            'current_password' => ['required', 'string'],
            'new_password' => ['required', 'string', 'min:6'],
            'confirm_password' => ['sometimes', 'nullable', 'same:new_password'],
        ]);

        $user = $request->user();

        if (!Hash::check($request->current_password, $user->password_hash)) {
            return $this->errorResponse('The current password you provided is incorrect.', 422, [
                'current_password' => ['The current password you provided is incorrect.']
            ]);
        }

        $user->update([
            'password_hash' => Hash::make($request->new_password),
        ]);

        return $this->successResponse(null, 'Password changed successfully.');
    }
}
