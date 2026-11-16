<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Traits\ApiResponse;
use App\Models\Company;
use App\Models\JobSeekerProfile;
use App\Models\RecruiterProfile;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\Rule;

class AuthController extends Controller
{
    use ApiResponse;

    /**
     * Register Job Seeker
     */
    public function registerJobSeeker(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'first_name' => ['required', 'string', 'max:100'],
            'last_name' => ['required', 'string', 'max:100'],
            'email' => ['required', 'string', 'email', 'max:191', 'unique:users,email'],
            'phone' => ['nullable', 'string', 'max:25'],
            'password' => ['required', 'string', 'min:6', 'confirmed'],
            'terms_accepted' => ['required', 'boolean', 'accepted'],
        ]);

        $user = DB::transaction(function () use ($validated) {
            $user = User::create([
                'role' => 'job_seeker',
                'first_name' => $validated['first_name'],
                'last_name' => $validated['last_name'],
                'email' => $validated['email'],
                'phone' => $validated['phone'] ?? null,
                'password_hash' => Hash::make($validated['password']),
                'terms_accepted_at' => now(),
                'account_status' => 'active',
            ]);

            JobSeekerProfile::create([
                'user_id' => $user->user_id,
            ]);

            return $user;
        });

        // Set session for simple cookie authentication
        Auth::login($user);

        $token = $user->createToken('auth-token')->plainTextToken;

        return $this->successResponse([
            'token' => $token,
            'token_type' => 'Bearer',
            'user' => [
                'user_id' => $user->user_id,
                'role' => $user->role,
                'first_name' => $user->first_name,
                'last_name' => $user->last_name,
                'full_name' => $user->full_name,
                'email' => $user->email,
                'phone' => $user->phone,
                'profile_photo_url' => $user->profile_photo_url,
                'location' => $user->location,
            ],
        ], 'Job seeker account created successfully.', 201);
    }

    /**
     * Register Recruiter + Company
     */
    public function registerRecruiter(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'recruiter_name' => ['required', 'string', 'max:200'],
            'recruiter_email' => ['required', 'string', 'email', 'max:191', 'unique:users,email'],
            'recruiter_phone' => ['nullable', 'string', 'max:25'],
            'gender' => ['nullable', 'string', Rule::in(['male', 'female', 'other', 'prefer_not_to_say'])],
            'password' => ['required', 'string', 'min:6', 'confirmed'],
            'terms_accepted' => ['required', 'boolean', 'accepted'],
            'company_name' => ['required', 'string', 'max:200'],
            'industry' => ['nullable', 'string', 'max:150'],
            'website' => ['nullable', 'string', 'max:255'],
            'company_description' => ['nullable', 'string'],
            'company_email' => ['nullable', 'string', 'email', 'max:191'],
            'company_phone' => ['nullable', 'string', 'max:25'],
            'city' => ['nullable', 'string', 'max:100'],
            'full_address' => ['nullable', 'string'],
            'company_logo' => ['nullable', 'image', 'max:5120'],
        ]);

        $nameParts = explode(' ', trim($validated['recruiter_name']), 2);
        $firstName = $nameParts[0];
        $lastName = $nameParts[1] ?? '';

        $logoPath = null;
        if ($request->hasFile('company_logo')) {
            $logoPath = $request->file('company_logo')->store('company-logos', 'public');
        }

        $result = DB::transaction(function () use ($validated, $firstName, $lastName, $logoPath) {
            $user = User::create([
                'role' => 'recruiter',
                'first_name' => $firstName,
                'last_name' => $lastName,
                'email' => $validated['recruiter_email'],
                'phone' => $validated['recruiter_phone'] ?? null,
                'gender' => $validated['gender'] ?? null,
                'password_hash' => Hash::make($validated['password']),
                'terms_accepted_at' => now(),
                'account_status' => 'active',
            ]);

            $recruiterProfile = RecruiterProfile::create([
                'user_id' => $user->user_id,
                'designation' => null,
                'department' => null,
            ]);

            $company = Company::create([
                'recruiter_user_id' => $user->user_id,
                'company_name' => $validated['company_name'],
                'industry' => $validated['industry'] ?? null,
                'website' => $validated['website'] ?? null,
                'description' => $validated['company_description'] ?? null,
                'company_email' => $validated['company_email'] ?? null,
                'company_phone' => $validated['company_phone'] ?? null,
                'city' => $validated['city'] ?? null,
                'full_address' => $validated['full_address'] ?? null,
                'logo_path' => $logoPath,
                'approval_status' => 'pending',
                'company_status' => 'active',
            ]);

            return [
                'user' => $user,
                'recruiter_profile' => $recruiterProfile,
                'company' => $company,
            ];
        });

        $user = $result['user'];
        $recruiterProfile = $result['recruiter_profile'];
        $company = $result['company'];

        // Session login
        Auth::login($user);

        $token = $user->createToken('auth-token')->plainTextToken;

        return $this->successResponse([
            'token' => $token,
            'token_type' => 'Bearer',
            'user' => [
                'user_id' => $user->user_id,
                'role' => $user->role,
                'first_name' => $user->first_name,
                'last_name' => $user->last_name,
                'email' => $user->email,
                'phone' => $user->phone,
                'gender' => $user->gender,
            ],
            'recruiter_profile' => [
                'designation' => $recruiterProfile->designation,
                'department' => $recruiterProfile->department,
            ],
            'company' => [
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
                'approval_status' => $company->approval_status,
                'company_status' => $company->company_status,
            ],
        ], 'Recruiter account and company created successfully.', 201);
    }

    /**
     * Login
     */
    public function login(Request $request): JsonResponse
    {
        $request->validate([
            'email' => ['required', 'string', 'email'],
            'password' => ['required', 'string'],
            'device_name' => ['nullable', 'string'],
        ]);

        $user = User::where('email', $request->email)->first();

        if (!$user || !Hash::check($request->password, $user->password_hash)) {
            return $this->errorResponse('Invalid credentials.', null, 401);
        }

        if ($user->account_status !== 'active') {
            return $this->errorResponse('Your account is inactive or blocked.', null, 401);
        }

        $user->update(['last_login_at' => now()]);

        // Simple Session authentication
        Auth::login($user);

        $deviceName = $request->device_name ?: 'auth-token';
        $token = $user->createToken($deviceName)->plainTextToken;

        return $this->successResponse([
            'token' => $token,
            'token_type' => 'Bearer',
            'user' => [
                'user_id' => $user->user_id,
                'role' => $user->role,
                'first_name' => $user->first_name,
                'last_name' => $user->last_name,
                'full_name' => $user->full_name,
                'email' => $user->email,
                'phone' => $user->phone,
                'profile_photo_url' => $user->profile_photo_url,
                'location' => $user->location,
            ],
        ], 'Login successful.');
    }

    /**
     * Logout current device
     */
    public function logout(Request $request): JsonResponse
    {
        $user = $request->user();

        if ($user) {
            $user->currentAccessToken()?->delete();
            Auth::guard('web')->logout();
            if ($request->hasSession()) {
                $request->session()->invalidate();
                $request->session()->regenerateToken();
            }
        }

        return $this->successResponse(null, 'Logged out successfully.');
    }

    /**
     * Logout all devices
     */
    public function logoutAll(Request $request): JsonResponse
    {
        $user = $request->user();

        if ($user) {
            $user->tokens()->delete();
            Auth::guard('web')->logout();
            if ($request->hasSession()) {
                $request->session()->invalidate();
                $request->session()->regenerateToken();
            }
        }

        return $this->successResponse(null, 'All sessions have been logged out.');
    }
}
