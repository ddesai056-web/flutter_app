<?php

namespace Tests\Feature;

use App\Models\PasswordResetOtp;
use App\Models\User;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Storage;
use Tests\TestCase;

class AuthTest extends TestCase
{
    public function test_job_seeker_registration_and_login()
    {
        $uniqueEmail = 'seeker_' . uniqid() . '@example.com';

        // 1. Register job seeker
        $response = $this->postJson('/api/v1/auth/register/job-seeker', [
            'first_name' => 'Dhara',
            'last_name' => 'Desai',
            'email' => $uniqueEmail,
            'phone' => '+919876543210',
            'password' => 'Strong@123',
            'password_confirmation' => 'Strong@123',
            'terms_accepted' => true,
        ]);

        $response->assertStatus(201)
            ->assertJson([
                'success' => true,
                'message' => 'Job seeker account created successfully.',
            ])
            ->assertJsonStructure([
                'data' => [
                    'token',
                    'token_type',
                    'user' => [
                        'user_id',
                        'role',
                        'first_name',
                        'last_name',
                        'full_name',
                        'email',
                    ],
                ],
            ]);

        $token = $response->json('data.token');

        // 2. Login
        $loginRes = $this->postJson('/api/v1/auth/login', [
            'email' => $uniqueEmail,
            'password' => 'Strong@123',
        ]);

        $loginRes->assertStatus(200)
            ->assertJson([
                'success' => true,
                'message' => 'Login successful.',
            ]);

        // 3. Login with wrong password
        $failRes = $this->postJson('/api/v1/auth/login', [
            'email' => $uniqueEmail,
            'password' => 'WrongPassword',
        ]);

        $failRes->assertStatus(401)
            ->assertJson([
                'success' => false,
                'message' => 'Invalid credentials.',
            ]);

        // 4. Get /me
        $meRes = $this->withHeader('Authorization', "Bearer {$token}")
            ->getJson('/api/v1/me');

        $meRes->assertStatus(200)
            ->assertJson([
                'success' => true,
                'data' => [
                    'email' => $uniqueEmail,
                    'role' => 'job_seeker',
                ],
            ]);

        // 5. Update /me
        $updateRes = $this->withHeader('Authorization', "Bearer {$token}")
            ->putJson('/api/v1/me', [
                'first_name' => 'Dhara',
                'last_name' => 'Patel',
                'phone' => '+919999999999',
                'gender' => 'female',
                'location' => 'Rajkot, Gujarat',
            ]);

        $updateRes->assertStatus(200)
            ->assertJson([
                'success' => true,
                'data' => [
                    'last_name' => 'Patel',
                    'gender' => 'female',
                ],
            ]);

        // 6. Upload profile photo
        Storage::fake('public');
        $photo = UploadedFile::fake()->image('avatar.jpg');
        $photoRes = $this->withHeader('Authorization', "Bearer {$token}")
            ->postJson('/api/v1/me/profile-photo', [
                'profile_photo' => $photo,
            ]);

        $photoRes->assertStatus(200)
            ->assertJsonStructure([
                'data' => ['profile_photo_url'],
            ]);

        // 7. Delete profile photo
        $delPhotoRes = $this->withHeader('Authorization', "Bearer {$token}")
            ->deleteJson('/api/v1/me/profile-photo');

        $delPhotoRes->assertStatus(200)
            ->assertJson([
                'data' => ['profile_photo_url' => null],
            ]);

        // 8. Logout
        $logoutRes = $this->withHeader('Authorization', "Bearer {$token}")
            ->postJson('/api/v1/auth/logout');

        $logoutRes->assertStatus(200)
            ->assertJson(['success' => true]);
    }

    public function test_recruiter_registration()
    {
        $uniqueEmail = 'recruiter_' . uniqid() . '@technova.com';

        $response = $this->postJson('/api/v1/auth/register/recruiter', [
            'recruiter_name' => 'Rahul Patel',
            'recruiter_email' => $uniqueEmail,
            'recruiter_phone' => '+919876543210',
            'gender' => 'male',
            'password' => 'Strong@123',
            'password_confirmation' => 'Strong@123',
            'terms_accepted' => true,
            'company_name' => 'TechNova Solutions',
            'industry' => 'Information Technology',
            'website' => 'https://technova.example',
            'company_description' => 'Software services',
            'company_email' => 'contact@technova.example',
            'company_phone' => '+919876543211',
            'city' => 'Rajkot',
            'full_address' => 'Business Park, Rajkot',
        ]);

        $response->assertStatus(201)
            ->assertJson([
                'success' => true,
                'message' => 'Recruiter account and company created successfully.',
            ])
            ->assertJsonStructure([
                'data' => [
                    'token',
                    'user' => ['user_id', 'role', 'first_name', 'last_name', 'email'],
                    'company' => ['company_id', 'company_name', 'approval_status'],
                ],
            ]);
    }

    public function test_password_reset_flow()
    {
        $email = 'reset_' . uniqid() . '@example.com';
        $user = User::create([
            'role' => 'job_seeker',
            'first_name' => 'Test',
            'last_name' => 'User',
            'email' => $email,
            'password_hash' => Hash::make('OldPass@123'),
            'account_status' => 'active',
        ]);

        // Send OTP
        $sendRes = $this->postJson('/api/v1/auth/forgot-password/send-otp', [
            'email' => $email,
        ]);
        $sendRes->assertStatus(200);

        // Get the generated OTP
        $otpRecord = PasswordResetOtp::where('user_id', $user->user_id)->latest('otp_id')->first();
        $this->assertNotNull($otpRecord);

        // Set a known OTP
        $otpRecord->update(['otp_hash' => Hash::make('123456')]);

        // Verify OTP
        $verifyRes = $this->postJson('/api/v1/auth/forgot-password/verify-otp', [
            'email' => $email,
            'otp' => '123456',
        ]);

        $verifyRes->assertStatus(200)
            ->assertJsonStructure(['data' => ['reset_token', 'expires_in_seconds']]);

        $resetToken = $verifyRes->json('data.reset_token');

        // Reset password
        $resetRes = $this->postJson('/api/v1/auth/forgot-password/reset', [
            'email' => $email,
            'reset_token' => $resetToken,
            'password' => 'NewStrong@123',
            'password_confirmation' => 'NewStrong@123',
        ]);

        $resetRes->assertStatus(200)
            ->assertJson(['success' => true]);

        // Login with new password
        $loginRes = $this->postJson('/api/v1/auth/login', [
            'email' => $email,
            'password' => 'NewStrong@123',
        ]);
        $loginRes->assertStatus(200);
    }
}
