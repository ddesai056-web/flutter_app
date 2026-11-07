<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    use HasApiTokens, HasFactory, Notifiable;

    protected $table = 'users';
    protected $primaryKey = 'user_id';

    protected $fillable = [
        'role',
        'first_name',
        'last_name',
        'email',
        'phone',
        'password_hash',
        'gender',
        'profile_photo',
        'location',
        'terms_accepted_at',
        'email_verified_at',
        'account_status',
        'last_login_at',
    ];

    protected $hidden = [
        'password_hash',
        'remember_token',
    ];

    protected $casts = [
        'terms_accepted_at' => 'datetime',
        'email_verified_at' => 'datetime',
        'last_login_at' => 'datetime',
    ];

    public function getAuthPassword()
    {
        return $this->password_hash;
    }

    public function getFullNameAttribute(): string
    {
        return trim("{$this->first_name} {$this->last_name}");
    }

    public function getProfilePhotoUrlAttribute(): ?string
    {
        if (!$this->profile_photo) {
            return null;
        }

        if (filter_var($this->profile_photo, FILTER_VALIDATE_URL)) {
            return $this->profile_photo;
        }

        return url('storage/' . ltrim($this->profile_photo, '/'));
    }

    public function recruiterProfile()
    {
        return $this->hasOne(RecruiterProfile::class, 'user_id', 'user_id');
    }

    public function seekerProfile()
    {
        return $this->hasOne(JobSeekerProfile::class, 'user_id', 'user_id');
    }

    public function companies()
    {
        return $this->hasMany(Company::class, 'recruiter_user_id', 'user_id');
    }

    public function primaryCompany()
    {
        return $this->hasOne(Company::class, 'recruiter_user_id', 'user_id')->latest('company_id');
    }

    public function skills()
    {
        return $this->belongsToMany(Skill::class, 'user_skills', 'user_id', 'skill_id', 'user_id', 'skill_id')
            ->withPivot('proficiency_level', 'user_skill_id');
    }

    public function userSkills()
    {
        return $this->hasMany(UserSkill::class, 'user_id', 'user_id');
    }

    public function employmentPreferences()
    {
        return $this->hasMany(UserEmploymentPreference::class, 'user_id', 'user_id');
    }

    public function workExperiences()
    {
        return $this->hasMany(WorkExperience::class, 'user_id', 'user_id')->orderBy('display_order')->orderByDesc('start_date');
    }

    public function educations()
    {
        return $this->hasMany(Education::class, 'user_id', 'user_id')->orderBy('display_order')->orderByDesc('start_year');
    }

    public function projects()
    {
        return $this->hasMany(Project::class, 'user_id', 'user_id')->orderBy('display_order')->orderByDesc('start_year');
    }

    public function certifications()
    {
        return $this->hasMany(Certification::class, 'user_id', 'user_id')->orderByDesc('issue_date');
    }

    public function resumes()
    {
        return $this->hasMany(Resume::class, 'user_id', 'user_id')->orderByDesc('uploaded_at');
    }

    public function primaryResume()
    {
        return $this->hasOne(Resume::class, 'user_id', 'user_id')->where('is_primary', true);
    }

    public function savedJobs()
    {
        return $this->hasMany(SavedJob::class, 'user_id', 'user_id');
    }

    public function applications()
    {
        return $this->hasMany(Application::class, 'applicant_user_id', 'user_id');
    }

    public function isRecruiter(): bool
    {
        return $this->role === 'recruiter';
    }

    public function isJobSeeker(): bool
    {
        return $this->role === 'job_seeker';
    }

    public function isAdmin(): bool
    {
        return $this->role === 'admin';
    }
}
