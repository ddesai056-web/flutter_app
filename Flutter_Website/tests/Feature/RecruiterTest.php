<?php

namespace Tests\Feature;

use App\Models\Application;
use App\Models\Company;
use App\Models\Job;
use App\Models\Resume;
use App\Models\User;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Storage;
use Tests\TestCase;

class RecruiterTest extends TestCase
{
    private function setupRecruiterAndApplicant()
    {
        $recruiter = User::create([
            'role' => 'recruiter',
            'first_name' => 'John',
            'last_name' => 'Recruiter',
            'email' => 'recruiter_' . uniqid() . '@example.com',
            'password_hash' => Hash::make('Secret123!'),
            'account_status' => 'active',
        ]);

        $company = Company::create([
            'recruiter_user_id' => $recruiter->user_id,
            'company_name' => 'Tech Corp ' . uniqid(),
            'approval_status' => 'approved',
            'company_status' => 'active',
        ]);

        $job = Job::create([
            'company_id' => $company->company_id,
            'posted_by_user_id' => $recruiter->user_id,
            'job_title' => 'Mobile Engineer',
            'job_type' => 'full_time',
            'location' => 'Surat, India',
            'description' => 'Flutter mobile developer needed.',
            'job_status' => 'active',
        ]);

        $applicant = User::create([
            'role' => 'job_seeker',
            'first_name' => 'Alice',
            'last_name' => 'Candidate',
            'email' => 'alice_' . uniqid() . '@example.com',
            'password_hash' => Hash::make('Secret123!'),
            'account_status' => 'active',
        ]);

        Storage::fake('public');
        $resumeFile = UploadedFile::fake()->create('alice_cv.pdf', 300, 'application/pdf');
        $storedPath = $resumeFile->store('resumes', 'public');

        $resume = Resume::create([
            'user_id' => $applicant->user_id,
            'file_name' => 'alice_cv.pdf',
            'file_path' => $storedPath,
            'file_type' => 'pdf',
            'file_size_bytes' => 300 * 1024,
            'is_primary' => true,
        ]);

        $application = Application::create([
            'job_id' => $job->job_id,
            'applicant_user_id' => $applicant->user_id,
            'resume_id' => $resume->resume_id,
            'cover_letter' => 'Hello from Alice.',
            'application_status' => 'new',
            'applied_at' => now(),
        ]);

        $recruiterToken = $recruiter->createToken('test')->plainTextToken;
        $applicantToken = $applicant->createToken('test')->plainTextToken;

        return [$recruiter, $company, $job, $applicant, $application, $recruiterToken, $applicantToken];
    }

    public function test_recruiter_workflow()
    {
        [$recruiter, $company, $job, $applicant, $application, $recToken, $appToken] = $this->setupRecruiterAndApplicant();

        $recHeaders = ['Authorization' => "Bearer {$recToken}"];

        // 1. Recruiter Dashboard
        $dashRes = $this->withHeaders($recHeaders)->getJson('/api/v1/recruiter/dashboard');
        $dashRes->assertStatus(200)
            ->assertJson([
                'success' => true,
                'data' => [
                    'total_jobs' => 1,
                    'active_jobs' => 1,
                ],
            ]);

        // 2. Recruiter Profile & Company update
        $profRes = $this->withHeaders($recHeaders)->getJson('/api/v1/recruiter/profile');
        $profRes->assertStatus(200);

        $upCompRes = $this->withHeaders($recHeaders)->putJson('/api/v1/recruiter/company', [
            'company_name' => 'Updated Tech Corp',
            'city' => 'Surat',
        ]);
        $upCompRes->assertStatus(200)
            ->assertJson(['data' => ['company_name' => 'Updated Tech Corp']]);

        // 3. Post a new Job
        $newJobRes = $this->withHeaders($recHeaders)->postJson('/api/v1/recruiter/jobs', [
            'job_title' => 'Backend Laravel Developer',
            'job_type' => 'full_time',
            'experience_required' => '2-4 years',
            'salary_min' => 600000,
            'salary_max' => 900000,
            'location' => 'Surat',
            'vacancies' => 1,
            'description' => 'Build robust backend APIs in Laravel.',
            'skills' => ['PHP', 'Laravel', 'MySQL'],
        ]);
        $newJobRes->assertStatus(201)
            ->assertJson(['data' => ['job_title' => 'Backend Laravel Developer']]);
        $newJobId = $newJobRes->json('data.job_id');

        // Update Job Status
        $this->withHeaders($recHeaders)->patchJson("/api/v1/recruiter/jobs/{$newJobId}/status", [
            'job_status' => 'paused',
        ])->assertStatus(200);

        // Delete Job
        $this->withHeaders($recHeaders)->deleteJson("/api/v1/recruiter/jobs/{$newJobId}")->assertStatus(200);

        // 4. View applications for own jobs
        $appsRes = $this->withHeaders($recHeaders)->getJson('/api/v1/recruiter/applications');
        $appsRes->assertStatus(200)
            ->assertJsonCount(1, 'data');

        // 5. View candidate application details
        $appDetailRes = $this->withHeaders($recHeaders)->getJson("/api/v1/recruiter/applications/{$application->application_id}");
        $appDetailRes->assertStatus(200)
            ->assertJson([
                'data' => [
                    'application_id' => $application->application_id,
                    'application_status' => 'new',
                ],
            ]);

        // 6. Shortlist applicant
        $shortRes = $this->withHeaders($recHeaders)->postJson("/api/v1/recruiter/applications/{$application->application_id}/shortlist", [
            'remarks' => 'Great experience.',
        ]);
        $shortRes->assertStatus(200)
            ->assertJson(['data' => ['application_status' => 'shortlisted']]);

        // 7. Schedule interview
        $interviewRes = $this->withHeaders($recHeaders)->postJson("/api/v1/recruiter/applications/{$application->application_id}/interviews", [
            'interview_date' => '2026-12-15',
            'interview_time' => '14:30:00',
            'interview_platform' => 'online',
            'meeting_link_or_location' => 'https://meet.google.com/xyz',
        ]);
        $interviewRes->assertStatus(201)
            ->assertJson([
                'data' => [
                    'interview_status' => 'scheduled',
                ],
            ]);
        $interviewId = $interviewRes->json('data.interview_id');

        // 8. List recruiter interviews
        $recIntRes = $this->withHeaders($recHeaders)->getJson('/api/v1/recruiter/interviews');
        $recIntRes->assertStatus(200)
            ->assertJsonCount(1, 'data');

        // 9. Complete interview
        $compRes = $this->withHeaders($recHeaders)->patchJson("/api/v1/recruiter/interviews/{$interviewId}/complete", [
            'interviewer_notes' => 'Candidate passed technical round.',
        ]);
        $compRes->assertStatus(200)
            ->assertJson(['data' => ['interview_status' => 'completed']]);

        // 10. Role protection: Seeker cannot access recruiter endpoints
        $seekerHeaders = ['Authorization' => "Bearer {$appToken}"];
        $forbiddenRes = $this->withHeaders($seekerHeaders)->getJson('/api/v1/recruiter/dashboard');
        $forbiddenRes->assertStatus(403);

        // Recruiter cannot access seeker endpoints
        $seekerEndForbidden = $this->withHeaders($recHeaders)->getJson('/api/v1/seeker/dashboard');
        $seekerEndForbidden->assertStatus(403);
    }
}
