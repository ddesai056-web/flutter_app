<?php

namespace Database\Seeders;

use App\Models\Application;
use App\Models\ApplicationStatusHistory;
use App\Models\Certification;
use App\Models\Company;
use App\Models\Education;
use App\Models\Interview;
use App\Models\Job;
use App\Models\JobCategory;
use App\Models\JobSeekerProfile;
use App\Models\JobSkill;
use App\Models\PasswordResetOtp;
use App\Models\Project;
use App\Models\ProjectTechnology;
use App\Models\RecruiterProfile;
use App\Models\Resume;
use App\Models\SavedJob;
use App\Models\Skill;
use App\Models\User;
use App\Models\UserEmploymentPreference;
use App\Models\UserSkill;
use App\Models\WorkExperience;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Storage;

class DatabaseSeeder extends Seeder
{
    /**
     * Seed the application's database with comprehensive dummy data.
     */
    public function run(): void
    {
        // Disable foreign key checks for clean truncation / seeding
        DB::statement('SET FOREIGN_KEY_CHECKS=0;');

        $tables = [
            'application_status_history',
            'interviews',
            'applications',
            'saved_jobs',
            'job_skills',
            'jobs',
            'job_categories',
            'resumes',
            'certifications',
            'project_technologies',
            'projects',
            'educations',
            'work_experiences',
            'user_employment_preferences',
            'user_skills',
            'skills',
            'job_seeker_profiles',
            'companies',
            'recruiter_profiles',
            'password_reset_otps',
            'personal_access_tokens',
            'users',
        ];

        foreach ($tables as $table) {
            DB::table($table)->truncate();
        }

        DB::statement('SET FOREIGN_KEY_CHECKS=1;');

        $this->command?->info('Truncated existing tables.');

        // Ensure storage directory exists
        Storage::disk('public')->makeDirectory('resumes');
        Storage::disk('public')->makeDirectory('profile-photos');
        Storage::disk('public')->makeDirectory('company-logos');
        Storage::disk('public')->makeDirectory('certificates');

        // Create sample placeholder files
        Storage::disk('public')->put('resumes/dhara_resume.pdf', "%PDF-1.4 Sample Resume for Dhara Desai - Flutter Developer");
        Storage::disk('public')->put('resumes/dhara_cv_2026.docx', "Sample CV document content");
        Storage::disk('public')->put('resumes/rohit_portfolio.pdf', "%PDF-1.4 Sample Resume for Rohit Sharma - UI/UX Designer");
        Storage::disk('public')->put('resumes/neha_resume.pdf', "%PDF-1.4 Sample Resume for Neha Patel - Backend Developer");

        // ------------------------------------------------------------
        // 1. Job Categories
        // ------------------------------------------------------------
        $categories = [
            ['category_name' => 'Technology', 'description' => 'Software, IT and technology jobs', 'icon_name' => 'code'],
            ['category_name' => 'Design', 'description' => 'UI, UX and graphic design jobs', 'icon_name' => 'palette'],
            ['category_name' => 'Marketing', 'description' => 'Marketing, branding and advertising jobs', 'icon_name' => 'campaign'],
            ['category_name' => 'Finance', 'description' => 'Accounting, banking and finance jobs', 'icon_name' => 'payments'],
            ['category_name' => 'Sales', 'description' => 'Sales and business development jobs', 'icon_name' => 'trending_up'],
            ['category_name' => 'Human Resources', 'description' => 'Recruitment and HR jobs', 'icon_name' => 'people'],
            ['category_name' => 'Healthcare', 'description' => 'Healthcare and medical jobs', 'icon_name' => 'health'],
            ['category_name' => 'Education', 'description' => 'Teaching and education jobs', 'icon_name' => 'school'],
        ];

        $categoryMap = [];
        foreach ($categories as $cat) {
            $created = JobCategory::create(array_merge($cat, ['is_active' => true]));
            $categoryMap[$created->category_name] = $created->category_id;
        }

        // ------------------------------------------------------------
        // 2. Skills Catalogue
        // ------------------------------------------------------------
        $skillNames = [
            'Flutter', 'Dart', 'REST API', 'Firebase', 'Kotlin', 'Swift',
            'React', 'Node.js', 'Laravel', 'PHP', 'MySQL', 'Docker',
            'Figma', 'UI/UX Design', 'Git', 'Python', 'AWS', 'GraphQL',
            'Riverpod', 'Vue.js', 'TypeScript', 'MongoDB', 'Tailwind CSS',
        ];

        $skillMap = [];
        foreach ($skillNames as $name) {
            $skill = Skill::create(['skill_name' => $name]);
            $skillMap[$name] = $skill->skill_id;
        }

        // ------------------------------------------------------------
        // 3. Admin User
        // ------------------------------------------------------------
        User::create([
            'role' => 'admin',
            'first_name' => 'Admin',
            'last_name' => 'JobNest',
            'email' => 'admin@jobnest.com',
            'phone' => '+919000000001',
            'password_hash' => Hash::make('admin123'),
            'account_status' => 'active',
            'terms_accepted_at' => now(),
            'email_verified_at' => now(),
        ]);

        // ------------------------------------------------------------
        // 4. Recruiters & Companies
        // ------------------------------------------------------------
        // Recruiter 1: Rahul Patel - TechNova Solutions (From PRD)
        $recruiter1 = User::create([
            'role' => 'recruiter',
            'first_name' => 'Rahul',
            'last_name' => 'Patel',
            'email' => 'rahul@technova.com',
            'phone' => '+919876543210',
            'gender' => 'male',
            'password_hash' => Hash::make('Strong@123'),
            'location' => 'Rajkot, Gujarat, India',
            'account_status' => 'active',
            'terms_accepted_at' => now(),
            'email_verified_at' => now(),
            'last_login_at' => now(),
        ]);

        RecruiterProfile::create([
            'user_id' => $recruiter1->user_id,
            'designation' => 'Talent Acquisition Lead',
            'department' => 'Human Resources',
        ]);

        $company1 = Company::create([
            'recruiter_user_id' => $recruiter1->user_id,
            'company_name' => 'TechNova Solutions',
            'industry' => 'Information Technology',
            'website' => 'https://technova.example.com',
            'company_email' => 'contact@technova.example.com',
            'company_phone' => '+919876543211',
            'city' => 'Rajkot',
            'full_address' => 'Business Park, Kalawad Road, Rajkot, Gujarat',
            'description' => 'Software and technology services specializing in mobile and cloud software.',
            'company_size' => '51-200',
            'founded_year' => 2018,
            'approval_status' => 'approved',
            'company_status' => 'active',
        ]);

        // Recruiter 2: Ananya Joshi - CloudSphere Technologies
        $recruiter2 = User::create([
            'role' => 'recruiter',
            'first_name' => 'Ananya',
            'last_name' => 'Joshi',
            'email' => 'ananya@cloudsphere.example.com',
            'phone' => '+919876543220',
            'gender' => 'female',
            'password_hash' => Hash::make('password123'),
            'location' => 'Ahmedabad, Gujarat, India',
            'account_status' => 'active',
            'terms_accepted_at' => now(),
            'email_verified_at' => now(),
        ]);

        RecruiterProfile::create([
            'user_id' => $recruiter2->user_id,
            'designation' => 'Technical Hiring Manager',
            'department' => 'Engineering',
        ]);

        $company2 = Company::create([
            'recruiter_user_id' => $recruiter2->user_id,
            'company_name' => 'CloudSphere Technologies',
            'industry' => 'Cloud & DevOps Solutions',
            'website' => 'https://cloudsphere.example.com',
            'company_email' => 'hr@cloudsphere.example.com',
            'company_phone' => '+919876543221',
            'city' => 'Ahmedabad',
            'full_address' => 'SG Highway, Bodakdev, Ahmedabad, Gujarat',
            'description' => 'Next-gen cloud-native application engineering and DevOps consulting.',
            'company_size' => '201-500',
            'founded_year' => 2016,
            'approval_status' => 'approved',
            'company_status' => 'active',
        ]);

        // Recruiter 3: Vikram Rathore - PixelCraft Studio
        $recruiter3 = User::create([
            'role' => 'recruiter',
            'first_name' => 'Vikram',
            'last_name' => 'Rathore',
            'email' => 'vikram@pixelcraft.example.com',
            'phone' => '+919876543230',
            'gender' => 'male',
            'password_hash' => Hash::make('password123'),
            'location' => 'Surat, Gujarat, India',
            'account_status' => 'active',
            'terms_accepted_at' => now(),
            'email_verified_at' => now(),
        ]);

        RecruiterProfile::create([
            'user_id' => $recruiter3->user_id,
            'designation' => 'Head of Design Operations',
            'department' => 'Design',
        ]);

        $company3 = Company::create([
            'recruiter_user_id' => $recruiter3->user_id,
            'company_name' => 'PixelCraft Studio',
            'industry' => 'UI/UX & Product Design',
            'website' => 'https://pixelcraft.example.com',
            'company_email' => 'hello@pixelcraft.example.com',
            'company_phone' => '+919876543231',
            'city' => 'Surat',
            'full_address' => 'Vesu Main Road, Surat, Gujarat',
            'description' => 'Award-winning digital experience and interface design studio.',
            'company_size' => '11-50',
            'founded_year' => 2020,
            'approval_status' => 'approved',
            'company_status' => 'active',
        ]);

        // ------------------------------------------------------------
        // 5. Job Seekers
        // ------------------------------------------------------------
        // Seeker 1: Dhara Desai (From PRD)
        $dhara = User::create([
            'role' => 'job_seeker',
            'first_name' => 'Dhara',
            'last_name' => 'Desai',
            'email' => 'dhara@example.com',
            'phone' => '+919876543210',
            'gender' => 'female',
            'password_hash' => Hash::make('Strong@123'),
            'location' => 'Rajkot, Gujarat, India',
            'account_status' => 'active',
            'terms_accepted_at' => now(),
            'email_verified_at' => now(),
            'last_login_at' => now(),
        ]);

        JobSeekerProfile::create([
            'user_id' => $dhara->user_id,
            'headline' => 'Flutter Developer | Dart, REST API & Mobile Apps',
            'about_me' => 'Passionate Flutter Developer with 2+ years of experience building cross-platform iOS and Android apps with beautiful UI and clean architecture.',
            'current_job_title' => 'Flutter Developer',
            'desired_job_title' => 'Senior Flutter Developer',
            'experience_level' => 'intermediate',
            'total_experience_years' => 2.5,
            'preferred_location' => 'Rajkot, Gujarat',
        ]);

        $dharaSkills = [
            ['name' => 'Flutter', 'level' => 'expert'],
            ['name' => 'Dart', 'level' => 'advanced'],
            ['name' => 'REST API', 'level' => 'advanced'],
            ['name' => 'Firebase', 'level' => 'intermediate'],
            ['name' => 'Riverpod', 'level' => 'advanced'],
            ['name' => 'Git', 'level' => 'intermediate'],
        ];
        foreach ($dharaSkills as $s) {
            UserSkill::create([
                'user_id' => $dhara->user_id,
                'skill_id' => $skillMap[$s['name']],
                'proficiency_level' => $s['level'],
            ]);
        }

        foreach (['full_time', 'remote'] as $pref) {
            UserEmploymentPreference::create([
                'user_id' => $dhara->user_id,
                'employment_type' => $pref,
            ]);
        }

        WorkExperience::create([
            'user_id' => $dhara->user_id,
            'job_title' => 'Flutter Developer',
            'company_name' => 'AppCraft Innovations',
            'location' => 'Rajkot',
            'start_date' => '2024-01-01',
            'end_date' => null,
            'currently_working' => true,
            'description' => 'Leading mobile development for client apps using Flutter and Riverpod with offline-first architecture.',
            'display_order' => 1,
        ]);

        WorkExperience::create([
            'user_id' => $dhara->user_id,
            'job_title' => 'Junior Mobile Developer',
            'company_name' => 'SoftDev Solutions',
            'location' => 'Rajkot',
            'start_date' => '2022-07-01',
            'end_date' => '2023-12-31',
            'currently_working' => false,
            'description' => 'Developed user interfaces and integrated REST APIs in Flutter for iOS and Android.',
            'display_order' => 2,
        ]);

        Education::create([
            'user_id' => $dhara->user_id,
            'education_level' => "Bachelor's Degree",
            'degree_major' => 'B.Tech in Computer Engineering',
            'school_university' => 'RK University',
            'start_year' => 2018,
            'end_year' => 2022,
            'grade' => '8.72 CGPA',
            'display_order' => 1,
        ]);

        Education::create([
            'user_id' => $dhara->user_id,
            'education_level' => 'Higher Secondary',
            'degree_major' => 'HSC Science',
            'school_university' => 'St. Mary High School',
            'start_year' => 2016,
            'end_year' => 2018,
            'grade' => '88%',
            'display_order' => 2,
        ]);

        $project1 = Project::create([
            'user_id' => $dhara->user_id,
            'project_title' => 'JobNest Mobile Application',
            'category' => 'Mobile App',
            'user_role' => 'Lead Mobile Developer',
            'is_ongoing' => false,
            'start_month' => 1,
            'start_year' => 2023,
            'end_month' => 11,
            'end_year' => 2024,
            'description' => 'Cross-platform job portal application with clean architecture, state management and smooth micro-animations.',
            'project_url' => 'https://github.com/dhara/jobnest',
            'display_order' => 1,
        ]);
        foreach (['Flutter', 'Dart', 'Riverpod', 'Firebase', 'REST API'] as $t) {
            ProjectTechnology::create(['project_id' => $project1->project_id, 'technology_name' => $t]);
        }

        Certification::create([
            'user_id' => $dhara->user_id,
            'certification_name' => 'Flutter Certified Application Developer',
            'issuing_organization' => 'Google Developers & Android ATC',
            'issue_date' => '2023-09-15',
            'expiry_date' => '2026-09-15',
            'credential_id' => 'CERT-FL-98214',
            'credential_url' => 'https://verify.certiport.com/CERT-FL-98214',
        ]);

        $dharaResume = Resume::create([
            'user_id' => $dhara->user_id,
            'file_name' => 'Dhara_Desai_Resume.pdf',
            'file_path' => 'resumes/dhara_resume.pdf',
            'file_type' => 'pdf',
            'file_size_bytes' => 1258291,
            'ats_score' => 88.5,
            'is_primary' => true,
            'uploaded_at' => now()->subDays(10),
        ]);

        Resume::create([
            'user_id' => $dhara->user_id,
            'file_name' => 'Dhara_Desai_CV_2026.docx',
            'file_path' => 'resumes/dhara_cv_2026.docx',
            'file_type' => 'docx',
            'file_size_bytes' => 524288,
            'ats_score' => 82.0,
            'is_primary' => false,
            'uploaded_at' => now()->subDays(2),
        ]);

        // Seeker 2: Rohit Sharma (UI/UX Designer)
        $rohit = User::create([
            'role' => 'job_seeker',
            'first_name' => 'Rohit',
            'last_name' => 'Sharma',
            'email' => 'rohit@example.com',
            'phone' => '+919876543212',
            'gender' => 'male',
            'password_hash' => Hash::make('password123'),
            'location' => 'Ahmedabad, Gujarat, India',
            'account_status' => 'active',
            'terms_accepted_at' => now(),
            'email_verified_at' => now(),
        ]);

        JobSeekerProfile::create([
            'user_id' => $rohit->user_id,
            'headline' => 'Senior Product & UI/UX Designer',
            'about_me' => 'Crafting intuitive digital experiences and user-centric designs for web and mobile.',
            'current_job_title' => 'UI/UX Designer',
            'desired_job_title' => 'Lead Product Designer',
            'experience_level' => 'advanced',
            'total_experience_years' => 4.0,
            'preferred_location' => 'Ahmedabad / Remote',
        ]);

        foreach ([['Figma', 'expert'], ['UI/UX Design', 'expert'], ['React', 'intermediate']] as $s) {
            UserSkill::create([
                'user_id' => $rohit->user_id,
                'skill_id' => $skillMap[$s[0]],
                'proficiency_level' => $s[1],
            ]);
        }

        foreach (['full_time', 'contract'] as $pref) {
            UserEmploymentPreference::create([
                'user_id' => $rohit->user_id,
                'employment_type' => $pref,
            ]);
        }

        Education::create([
            'user_id' => $rohit->user_id,
            'education_level' => "Bachelor's Degree",
            'degree_major' => 'Bachelor of Design (B.Des)',
            'school_university' => 'National Institute of Design (NID), Ahmedabad',
            'start_year' => 2017,
            'end_year' => 2021,
            'grade' => 'Distinction',
            'display_order' => 1,
        ]);

        WorkExperience::create([
            'user_id' => $rohit->user_id,
            'job_title' => 'Senior UI/UX Designer',
            'company_name' => 'DesignWave Studio',
            'location' => 'Ahmedabad',
            'start_date' => '2021-08-01',
            'end_date' => null,
            'currently_working' => true,
            'description' => 'Designing end-to-end user journeys, wireframes, and design systems for enterprise SaaS applications.',
            'display_order' => 1,
        ]);

        $projectRohit = Project::create([
            'user_id' => $rohit->user_id,
            'project_title' => 'FinTech Banking App Redesign',
            'category' => 'Mobile App UI/UX',
            'user_role' => 'Lead Product Designer',
            'is_ongoing' => false,
            'start_month' => 3,
            'start_year' => 2023,
            'end_month' => 9,
            'end_year' => 2023,
            'description' => 'Comprehensive mobile wallet UX revamp resulting in 35% higher user retention and faster onboarding.',
            'project_url' => 'https://behance.net/rohit_sharma_fintech',
            'display_order' => 1,
        ]);
        foreach (['Figma', 'UI/UX Design'] as $t) {
            ProjectTechnology::create(['project_id' => $projectRohit->project_id, 'technology_name' => $t]);
        }

        Certification::create([
            'user_id' => $rohit->user_id,
            'certification_name' => 'Certified User Experience Specialist (CXS)',
            'issuing_organization' => 'Nielsen Norman Group',
            'issue_date' => '2022-11-20',
            'expiry_date' => null,
            'credential_id' => 'NNG-UX-84192',
            'credential_url' => 'https://nngroup.com/verify/NNG-UX-84192',
        ]);

        $rohitResume = Resume::create([
            'user_id' => $rohit->user_id,
            'file_name' => 'Rohit_Sharma_Portfolio.pdf',
            'file_path' => 'resumes/rohit_portfolio.pdf',
            'file_type' => 'pdf',
            'file_size_bytes' => 2097152,
            'is_primary' => true,
            'uploaded_at' => now()->subDays(5),
        ]);

        // Seeker 3: Neha Patel (Backend Developer)
        $neha = User::create([
            'role' => 'job_seeker',
            'first_name' => 'Neha',
            'last_name' => 'Patel',
            'email' => 'neha@example.com',
            'phone' => '+919876543213',
            'gender' => 'female',
            'password_hash' => Hash::make('password123'),
            'location' => 'Surat, Gujarat, India',
            'account_status' => 'active',
            'terms_accepted_at' => now(),
            'email_verified_at' => now(),
        ]);

        JobSeekerProfile::create([
            'user_id' => $neha->user_id,
            'headline' => 'Backend Engineer | Laravel, PHP & Microservices',
            'about_me' => 'Passionate backend specialist building resilient REST APIs and database architectures.',
            'current_job_title' => 'Backend Developer',
            'desired_job_title' => 'Senior Backend Engineer',
            'experience_level' => 'advanced',
            'total_experience_years' => 3.5,
            'preferred_location' => 'Surat / Hybrid',
        ]);

        foreach ([['Laravel', 'expert'], ['PHP', 'expert'], ['MySQL', 'advanced'], ['Docker', 'intermediate']] as $s) {
            UserSkill::create([
                'user_id' => $neha->user_id,
                'skill_id' => $skillMap[$s[0]],
                'proficiency_level' => $s[1],
            ]);
        }

        foreach (['full_time', 'remote'] as $pref) {
            UserEmploymentPreference::create([
                'user_id' => $neha->user_id,
                'employment_type' => $pref,
            ]);
        }

        Education::create([
            'user_id' => $neha->user_id,
            'education_level' => "Bachelor's Degree",
            'degree_major' => 'B.E. in Information Technology',
            'school_university' => 'Gujarat Technological University (GTU)',
            'start_year' => 2018,
            'end_year' => 2022,
            'grade' => '8.50 CGPA',
            'display_order' => 1,
        ]);

        WorkExperience::create([
            'user_id' => $neha->user_id,
            'job_title' => 'Backend Developer',
            'company_name' => 'WebPulse Infotech',
            'location' => 'Surat',
            'start_date' => '2022-03-01',
            'end_date' => null,
            'currently_working' => true,
            'description' => 'Architecting microservices and database schemas in Laravel & MySQL.',
            'display_order' => 1,
        ]);

        $projectNeha = Project::create([
            'user_id' => $neha->user_id,
            'project_title' => 'Microservices Payment Gateway API',
            'category' => 'Web Backend',
            'user_role' => 'Backend Lead',
            'is_ongoing' => false,
            'start_month' => 4,
            'start_year' => 2023,
            'end_month' => 11,
            'end_year' => 2023,
            'description' => 'High-throughput payment processing engine with webhook triggers and automated reconciliation.',
            'project_url' => 'https://github.com/neha/payment-gateway',
            'display_order' => 1,
        ]);
        foreach (['Laravel', 'PHP', 'MySQL', 'Docker', 'REST API'] as $t) {
            ProjectTechnology::create(['project_id' => $projectNeha->project_id, 'technology_name' => $t]);
        }

        Certification::create([
            'user_id' => $neha->user_id,
            'certification_name' => 'Laravel Certified Developer',
            'issuing_organization' => 'Laravel LLC',
            'issue_date' => '2023-10-01',
            'expiry_date' => null,
            'credential_id' => 'LARAVEL-DEV-2023-8831',
            'credential_url' => 'https://certification.laravel.com/verify/8831',
        ]);

        $nehaResume = Resume::create([
            'user_id' => $neha->user_id,
            'file_name' => 'Neha_Patel_Backend_Resume.pdf',
            'file_path' => 'resumes/neha_resume.pdf',
            'file_type' => 'pdf',
            'file_size_bytes' => 1572864,
            'is_primary' => true,
            'uploaded_at' => now()->subDays(7),
        ]);

        // ------------------------------------------------------------
        // 6. Jobs
        // ------------------------------------------------------------
        // Job 1: Flutter Developer at TechNova (From PRD)
        $job1 = Job::create([
            'company_id' => $company1->company_id,
            'posted_by_user_id' => $recruiter1->user_id,
            'category_id' => $categoryMap['Technology'],
            'job_title' => 'Flutter Developer',
            'job_type' => 'full_time',
            'experience_required' => '1-3 years',
            'salary_min' => 500000,
            'salary_max' => 800000,
            'salary_currency' => 'INR',
            'salary_period' => 'yearly',
            'location' => 'Rajkot, Gujarat, India',
            'vacancies' => 2,
            'description' => "We are looking for a skilled Flutter Developer to build and maintain cross-platform mobile applications for iOS and Android. Responsibilities include designing UI components, integrating RESTful APIs, and optimizing app performance.\n\nRequirements:\n- Proficiency in Flutter & Dart.\n- Familiarity with state management (Riverpod/Bloc/Provider).\n- Experience with REST APIs and offline caching.",
            'is_featured' => true,
            'job_status' => 'active',
            'posted_at' => now()->subDays(5),
            'expires_at' => now()->addDays(60),
        ]);
        foreach (['Flutter', 'Dart', 'REST API', 'Firebase'] as $sk) {
            JobSkill::create(['job_id' => $job1->job_id, 'skill_id' => $skillMap[$sk]]);
        }

        // Job 2: Senior Mobile Architect at TechNova
        $job2 = Job::create([
            'company_id' => $company1->company_id,
            'posted_by_user_id' => $recruiter1->user_id,
            'category_id' => $categoryMap['Technology'],
            'job_title' => 'Senior Mobile Architect',
            'job_type' => 'full_time',
            'experience_required' => '4-7 years',
            'salary_min' => 1200000,
            'salary_max' => 1800000,
            'salary_currency' => 'INR',
            'salary_period' => 'yearly',
            'location' => 'Rajkot, Gujarat, India',
            'vacancies' => 1,
            'description' => "Lead our mobile engineering team in designing scalable mobile architectures across enterprise mobile products.\n\nKey skills: Flutter, Kotlin, Swift, Clean Architecture.",
            'is_featured' => true,
            'job_status' => 'active',
            'posted_at' => now()->subDays(3),
            'expires_at' => now()->addDays(45),
        ]);
        foreach (['Flutter', 'Dart', 'Kotlin', 'Swift'] as $sk) {
            JobSkill::create(['job_id' => $job2->job_id, 'skill_id' => $skillMap[$sk]]);
        }

        // Job 3: Backend Laravel Developer at TechNova
        $job3 = Job::create([
            'company_id' => $company1->company_id,
            'posted_by_user_id' => $recruiter1->user_id,
            'category_id' => $categoryMap['Technology'],
            'job_title' => 'Backend Laravel Developer',
            'job_type' => 'full_time',
            'experience_required' => '2-4 years',
            'salary_min' => 600000,
            'salary_max' => 950000,
            'salary_currency' => 'INR',
            'salary_period' => 'yearly',
            'location' => 'Rajkot, Gujarat, India',
            'vacancies' => 3,
            'description' => "Develop high-scale REST APIs using Laravel, MySQL, Redis, and Docker. Write clean, test-driven PHP code and coordinate with Flutter mobile teams.",
            'is_featured' => false,
            'job_status' => 'active',
            'posted_at' => now()->subDays(2),
            'expires_at' => now()->addDays(90),
        ]);
        foreach (['Laravel', 'PHP', 'MySQL', 'Docker', 'REST API'] as $sk) {
            JobSkill::create(['job_id' => $job3->job_id, 'skill_id' => $skillMap[$sk]]);
        }

        // Job 4: Senior UI/UX Designer at PixelCraft Studio
        $job4 = Job::create([
            'company_id' => $company3->company_id,
            'posted_by_user_id' => $recruiter3->user_id,
            'category_id' => $categoryMap['Design'],
            'job_title' => 'Senior UI/UX Designer',
            'job_type' => 'full_time',
            'experience_required' => '3-5 years',
            'salary_min' => 700000,
            'salary_max' => 1100000,
            'salary_currency' => 'INR',
            'salary_period' => 'yearly',
            'location' => 'Surat, Gujarat, India',
            'vacancies' => 2,
            'description' => "Create wireframes, high-fidelity prototypes, design systems, and delightful interactions for SaaS and mobile products using Figma.",
            'is_featured' => true,
            'job_status' => 'active',
            'posted_at' => now()->subDays(4),
            'expires_at' => now()->addDays(30),
        ]);
        foreach (['Figma', 'UI/UX Design'] as $sk) {
            JobSkill::create(['job_id' => $job4->job_id, 'skill_id' => $skillMap[$sk]]);
        }

        // Job 5: Full Stack Engineer at CloudSphere Technologies
        $job5 = Job::create([
            'company_id' => $company2->company_id,
            'posted_by_user_id' => $recruiter2->user_id,
            'category_id' => $categoryMap['Technology'],
            'job_title' => 'Full Stack Engineer',
            'job_type' => 'remote',
            'experience_required' => '3-6 years',
            'salary_min' => 1000000,
            'salary_max' => 1600000,
            'salary_currency' => 'INR',
            'salary_period' => 'yearly',
            'location' => 'Ahmedabad, Gujarat / Remote',
            'vacancies' => 2,
            'description' => "Build resilient full-stack web platforms using Node.js, React, Docker, and AWS microservices.",
            'is_featured' => true,
            'job_status' => 'active',
            'posted_at' => now()->subDay(),
            'expires_at' => now()->addDays(40),
        ]);
        foreach (['React', 'Node.js', 'Docker', 'AWS', 'TypeScript'] as $sk) {
            JobSkill::create(['job_id' => $job5->job_id, 'skill_id' => $skillMap[$sk]]);
        }

        // Job 6: Closed Job for historical testing
        $job6 = Job::create([
            'company_id' => $company1->company_id,
            'posted_by_user_id' => $recruiter1->user_id,
            'category_id' => $categoryMap['Technology'],
            'job_title' => 'Junior QA Automation Engineer',
            'job_type' => 'full_time',
            'experience_required' => '1-2 years',
            'salary_min' => 350000,
            'salary_max' => 500000,
            'salary_currency' => 'INR',
            'salary_period' => 'yearly',
            'location' => 'Rajkot, Gujarat',
            'vacancies' => 1,
            'description' => "Manual and automated testing for web and mobile applications.",
            'is_featured' => false,
            'job_status' => 'closed',
            'posted_at' => now()->subDays(40),
            'expires_at' => now()->subDays(5),
        ]);

        // ------------------------------------------------------------
        // 7. Saved Jobs
        // ------------------------------------------------------------
        SavedJob::create(['user_id' => $dhara->user_id, 'job_id' => $job1->job_id, 'saved_at' => now()->subDays(4)]);
        SavedJob::create(['user_id' => $dhara->user_id, 'job_id' => $job2->job_id, 'saved_at' => now()->subDays(3)]);
        SavedJob::create(['user_id' => $dhara->user_id, 'job_id' => $job5->job_id, 'saved_at' => now()->subDay()]);
        SavedJob::create(['user_id' => $rohit->user_id, 'job_id' => $job4->job_id, 'saved_at' => now()->subDays(2)]);
        SavedJob::create(['user_id' => $neha->user_id, 'job_id' => $job3->job_id, 'saved_at' => now()->subDay()]);

        // ------------------------------------------------------------
        // 8. Applications & Status History & Interviews
        // ------------------------------------------------------------
        // Application 1: Dhara -> Job 1 (Flutter Developer) -> Status: interview
        $app1 = Application::create([
            'job_id' => $job1->job_id,
            'applicant_user_id' => $dhara->user_id,
            'resume_id' => $dharaResume->resume_id,
            'cover_letter' => 'I am very excited to apply for the Flutter Developer position at TechNova. With over 2 years of hands-on experience building production Flutter applications, I can add immediate value to your team.',
            'application_status' => 'interview',
            'applied_at' => now()->subDays(4),
            'recruiter_notes' => 'Candidate has strong Flutter portfolio and good communication.',
        ]);

        ApplicationStatusHistory::create([
            'application_id' => $app1->application_id,
            'old_status' => null,
            'new_status' => 'new',
            'changed_by_user_id' => $dhara->user_id,
            'remarks' => 'Application submitted',
            'changed_at' => now()->subDays(4),
        ]);

        ApplicationStatusHistory::create([
            'application_id' => $app1->application_id,
            'old_status' => 'new',
            'new_status' => 'shortlisted',
            'changed_by_user_id' => $recruiter1->user_id,
            'remarks' => 'Profile matches Flutter experience requirements.',
            'changed_at' => now()->subDays(3),
        ]);

        ApplicationStatusHistory::create([
            'application_id' => $app1->application_id,
            'old_status' => 'shortlisted',
            'new_status' => 'interview',
            'changed_by_user_id' => $recruiter1->user_id,
            'remarks' => 'Interview scheduled for 2026-12-05 at 11:30 AM.',
            'changed_at' => now()->subDays(2),
        ]);

        // Interview 1 for Application 1
        Interview::create([
            'application_id' => $app1->application_id,
            'scheduled_by_user_id' => $recruiter1->user_id,
            'interview_date' => now()->addDays(7)->toDateString(),
            'interview_time' => '11:30:00',
            'interview_platform' => 'online',
            'meeting_link_or_location' => 'https://meet.google.com/room/technova-flutter-dhara',
            'interview_status' => 'scheduled',
            'interviewer_notes' => 'Technical assessment on State management and API integration.',
        ]);

        // Application 2: Neha -> Job 3 (Backend Laravel Developer) -> Status: selected
        $app2 = Application::create([
            'job_id' => $job3->job_id,
            'applicant_user_id' => $neha->user_id,
            'resume_id' => $nehaResume->resume_id,
            'cover_letter' => 'I have 3+ years of experience with Laravel and PHP microservices. Excited to join TechNova.',
            'application_status' => 'selected',
            'applied_at' => now()->subDays(3),
        ]);

        ApplicationStatusHistory::create([
            'application_id' => $app2->application_id,
            'old_status' => null,
            'new_status' => 'new',
            'changed_by_user_id' => $neha->user_id,
            'remarks' => 'Application submitted',
            'changed_at' => now()->subDays(3),
        ]);

        ApplicationStatusHistory::create([
            'application_id' => $app2->application_id,
            'old_status' => 'new',
            'new_status' => 'interview',
            'changed_by_user_id' => $recruiter1->user_id,
            'remarks' => 'Interview conducted on technical round.',
            'changed_at' => now()->subDays(2),
        ]);

        ApplicationStatusHistory::create([
            'application_id' => $app2->application_id,
            'old_status' => 'interview',
            'new_status' => 'selected',
            'changed_by_user_id' => $recruiter1->user_id,
            'remarks' => 'Selected based on strong backend portfolio and great performance in interview.',
            'changed_at' => now()->subDay(),
        ]);

        // Interview 2 for Application 2
        Interview::create([
            'application_id' => $app2->application_id,
            'scheduled_by_user_id' => $recruiter1->user_id,
            'interview_date' => now()->subDays(2)->toDateString(),
            'interview_time' => '15:00:00',
            'interview_platform' => 'online',
            'meeting_link_or_location' => 'https://meet.google.com/room/technova-laravel-neha',
            'interview_status' => 'completed',
            'interviewer_notes' => 'Candidate exhibited high proficiency in Laravel ORM, database optimization and API architecture.',
        ]);

        // Application 3: Rohit -> Job 4 (Senior UI/UX Designer) -> Status: interview
        $app3 = Application::create([
            'job_id' => $job4->job_id,
            'applicant_user_id' => $rohit->user_id,
            'resume_id' => $rohitResume->resume_id,
            'cover_letter' => 'Please find attached my portfolio showcasing design systems and mobile prototypes.',
            'application_status' => 'interview',
            'applied_at' => now()->subDays(2),
        ]);

        ApplicationStatusHistory::create([
            'application_id' => $app3->application_id,
            'old_status' => null,
            'new_status' => 'new',
            'changed_by_user_id' => $rohit->user_id,
            'remarks' => 'Application submitted',
            'changed_at' => now()->subDays(2),
        ]);

        ApplicationStatusHistory::create([
            'application_id' => $app3->application_id,
            'old_status' => 'new',
            'new_status' => 'interview',
            'changed_by_user_id' => $recruiter3->user_id,
            'remarks' => 'Scheduled portfolio walkthrough interview.',
            'changed_at' => now()->subDay(),
        ]);

        // Interview 3 for Application 3
        Interview::create([
            'application_id' => $app3->application_id,
            'scheduled_by_user_id' => $recruiter3->user_id,
            'interview_date' => now()->addDays(5)->toDateString(),
            'interview_time' => '14:00:00',
            'interview_platform' => 'online',
            'meeting_link_or_location' => 'https://meet.google.com/room/pixelcraft-rohit',
            'interview_status' => 'scheduled',
            'interviewer_notes' => 'Portfolio walkthrough and design system challenge.',
        ]);

        // ------------------------------------------------------------
        // 9. Password Reset OTPs (Dummy records)
        // ------------------------------------------------------------
        PasswordResetOtp::create([
            'user_id' => $dhara->user_id,
            'otp_hash' => Hash::make('123456'),
            'expires_at' => now()->addMinutes(10),
            'verified_at' => null,
            'used_at' => null,
            'attempts' => 0,
            'created_at' => now(),
        ]);

        $this->command?->info('Comprehensive dummy data successfully seeded for all tables!');
    }
}
