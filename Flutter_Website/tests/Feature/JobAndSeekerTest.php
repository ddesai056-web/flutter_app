<?php

namespace Tests\Feature;

use App\Models\Company;
use App\Models\Job;
use App\Models\JobCategory;
use App\Models\User;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Storage;
use Tests\TestCase;

class JobAndSeekerTest extends TestCase
{
    private function createSeeker()
    {
        $user = User::create([
            'role' => 'job_seeker',
            'first_name' => 'Seeker',
            'last_name' => 'One',
            'email' => 'seeker_' . uniqid() . '@example.com',
            'password_hash' => Hash::make('Secret123!'),
            'account_status' => 'active',
        ]);

        $token = $user->createToken('test')->plainTextToken;
        return [$user, $token];
    }

    private function createRecruiterAndJob()
    {
        $recruiter = User::create([
            'role' => 'recruiter',
            'first_name' => 'Recruiter',
            'last_name' => 'One',
            'email' => 'recruiter_' . uniqid() . '@example.com',
            'password_hash' => Hash::make('Secret123!'),
            'account_status' => 'active',
        ]);

        $company = Company::create([
            'recruiter_user_id' => $recruiter->user_id,
            'company_name' => 'Acme Corp ' . uniqid(),
            'approval_status' => 'approved',
            'company_status' => 'active',
        ]);

        $category = JobCategory::firstOrCreate(['category_name' => 'Technology'], ['is_active' => true]);

        $job = Job::create([
            'company_id' => $company->company_id,
            'posted_by_user_id' => $recruiter->user_id,
            'category_id' => $category->category_id,
            'job_title' => 'Senior Flutter Engineer',
            'job_type' => 'full_time',
            'experience_required' => '3-5 years',
            'salary_min' => 800000,
            'salary_max' => 1200000,
            'location' => 'Ahmedabad, India',
            'vacancies' => 2,
            'description' => 'Build high-performance Flutter mobile applications.',
            'is_featured' => true,
            'job_status' => 'active',
        ]);

        $token = $recruiter->createToken('test')->plainTextToken;

        return [$recruiter, $company, $job, $token];
    }

    public function test_job_discovery_endpoints()
    {
        [$recruiter, $company, $job, $recToken] = $this->createRecruiterAndJob();

        // 1. Categories
        $catRes = $this->getJson('/api/v1/job-categories');
        $catRes->assertStatus(200)
            ->assertJsonStructure(['data', 'meta', 'links']);

        // 2. Jobs search
        $jobsRes = $this->getJson('/api/v1/jobs?search=Flutter');
        $jobsRes->assertStatus(200)
            ->assertJsonStructure(['data', 'meta', 'links']);

        // 3. Featured jobs
        $featRes = $this->getJson('/api/v1/jobs/featured');
        $featRes->assertStatus(200)
            ->assertJsonStructure(['data']);

        // 4. Recent jobs
        $recentRes = $this->getJson('/api/v1/jobs/recent');
        $recentRes->assertStatus(200)
            ->assertJsonStructure(['data']);

        // 5. Job details
        $detailRes = $this->getJson("/api/v1/jobs/{$job->job_id}");
        $detailRes->assertStatus(200)
            ->assertJson([
                'success' => true,
                'data' => [
                    'job_id' => $job->job_id,
                    'job_title' => 'Senior Flutter Engineer',
                ],
            ]);
    }

    public function test_seeker_features_and_applications()
    {
        [$seeker, $seekerToken] = $this->createSeeker();
        [$recruiter, $company, $job, $recToken] = $this->createRecruiterAndJob();

        $headers = ['Authorization' => "Bearer {$seekerToken}"];

        // 1. Seeker dashboard
        $dashRes = $this->withHeaders($headers)->getJson('/api/v1/seeker/dashboard');
        $dashRes->assertStatus(200)
            ->assertJsonStructure(['data' => ['application_count', 'saved_job_count', 'categories']]);

        // 2. Save job
        $saveRes = $this->withHeaders($headers)->postJson("/api/v1/jobs/{$job->job_id}/save");
        $saveRes->assertStatus(201)
            ->assertJson(['data' => ['is_saved' => true]]);

        // 3. List saved jobs
        $savedListRes = $this->withHeaders($headers)->getJson('/api/v1/saved-jobs');
        $savedListRes->assertStatus(200)
            ->assertJsonCount(1, 'data');

        // 4. Resume upload
        Storage::fake('public');
        $file = UploadedFile::fake()->create('my_resume.pdf', 500, 'application/pdf');
        $resumeRes = $this->withHeaders($headers)->postJson('/api/v1/seeker/resumes', [
            'resume' => $file,
            'is_primary' => true,
        ]);
        $resumeRes->assertStatus(201)
            ->assertJson(['data' => ['file_name' => 'my_resume.pdf', 'is_primary' => true]]);
        $resumeId = $resumeRes->json('data.resume_id');

        // 5. Apply to job
        $applyRes = $this->withHeaders($headers)->postJson("/api/v1/jobs/{$job->job_id}/apply", [
            'resume_id' => $resumeId,
            'cover_letter' => 'I am an expert in Flutter.',
        ]);
        $applyRes->assertStatus(201)
            ->assertJson([
                'success' => true,
                'data' => [
                    'application_status' => 'new',
                ],
            ]);
        $appId = $applyRes->json('data.application_id');

        // Duplicate apply fails with 409
        $dupRes = $this->withHeaders($headers)->postJson("/api/v1/jobs/{$job->job_id}/apply", [
            'resume_id' => $resumeId,
        ]);
        $dupRes->assertStatus(409);

        // 6. List my applications
        $myAppsRes = $this->withHeaders($headers)->getJson('/api/v1/my-applications');
        $myAppsRes->assertStatus(200)
            ->assertJsonCount(1, 'data');

        // 7. View my application details
        $appDetailRes = $this->withHeaders($headers)->getJson("/api/v1/my-applications/{$appId}");
        $appDetailRes->assertStatus(200)
            ->assertJson([
                'data' => [
                    'application_id' => $appId,
                    'application_status' => 'new',
                ],
            ]);

        // 8. Seeker Profile CRUD
        $profRes = $this->withHeaders($headers)->getJson('/api/v1/seeker/profile');
        $profRes->assertStatus(200);

        $upProfRes = $this->withHeaders($headers)->putJson('/api/v1/seeker/profile', [
            'headline' => 'Lead Flutter Architect',
            'current_job_title' => 'Senior Developer',
            'desired_job_title' => 'Tech Lead',
            'experience_level' => 'expert',
            'total_experience_years' => 5.5,
            'preferred_location' => 'Ahmedabad',
        ]);
        $upProfRes->assertStatus(200)
            ->assertJson(['data' => ['headline' => 'Lead Flutter Architect']]);

        // 9. Employment preferences
        $prefRes = $this->withHeaders($headers)->putJson('/api/v1/seeker/employment-preferences', [
            'employment_types' => ['full_time', 'remote'],
        ]);
        $prefRes->assertStatus(200)
            ->assertJson(['data' => ['employment_types' => ['full_time', 'remote']]]);

        // 10. Seeker skills
        $skillsRes = $this->withHeaders($headers)->putJson('/api/v1/seeker/skills', [
            'skills' => [
                ['skill_name' => 'Flutter', 'proficiency_level' => 'expert'],
                ['skill_name' => 'Dart', 'proficiency_level' => 'advanced'],
            ],
        ]);
        $skillsRes->assertStatus(200)
            ->assertJsonCount(2, 'data.skills');

        // 11. Education CRUD
        $eduRes = $this->withHeaders($headers)->postJson('/api/v1/seeker/educations', [
            'degree_major' => 'B.Tech IT',
            'school_university' => 'Gujarat University',
            'start_year' => 2018,
            'end_year' => 2022,
        ]);
        $eduRes->assertStatus(201);
        $eduId = $eduRes->json('data.education_id');

        $this->withHeaders($headers)->deleteJson("/api/v1/seeker/educations/{$eduId}")->assertStatus(200);

        // 12. Experience CRUD
        $expRes = $this->withHeaders($headers)->postJson('/api/v1/seeker/experiences', [
            'job_title' => 'Flutter Dev',
            'company_name' => 'App Studio',
            'start_date' => '2022-01-01',
            'currently_working' => true,
        ]);
        $expRes->assertStatus(201);
        $expId = $expRes->json('data.experience_id');

        $this->withHeaders($headers)->deleteJson("/api/v1/seeker/experiences/{$expId}")->assertStatus(200);

        // 13. Project CRUD
        $projRes = $this->withHeaders($headers)->postJson('/api/v1/seeker/projects', [
            'project_title' => 'E-Commerce App',
            'user_role' => 'Lead Developer',
            'description' => 'Built an online shop with Flutter.',
            'technologies' => ['Flutter', 'Stripe'],
        ]);
        $projRes->assertStatus(201);
        $projId = $projRes->json('data.project_id');

        $this->withHeaders($headers)->deleteJson("/api/v1/seeker/projects/{$projId}")->assertStatus(200);

        // 14. Certification CRUD
        $certRes = $this->withHeaders($headers)->postJson('/api/v1/seeker/certifications', [
            'certification_name' => 'Google Flutter Certified',
        ]);
        $certRes->assertStatus(201);
        $certId = $certRes->json('data.certification_id');

        $this->withHeaders($headers)->deleteJson("/api/v1/seeker/certifications/{$certId}")->assertStatus(200);

        // 15. Unsave job
        $unsaveRes = $this->withHeaders($headers)->deleteJson("/api/v1/jobs/{$job->job_id}/save");
        $unsaveRes->assertStatus(200)
            ->assertJson(['data' => ['is_saved' => false]]);
    }
}
