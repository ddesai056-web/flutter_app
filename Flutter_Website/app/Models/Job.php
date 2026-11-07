<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Job extends Model
{
    use HasFactory;

    protected $table = 'jobs';
    protected $primaryKey = 'job_id';

    const CREATED_AT = 'posted_at';
    const UPDATED_AT = 'updated_at';

    protected $fillable = [
        'company_id',
        'posted_by_user_id',
        'category_id',
        'job_title',
        'job_type',
        'experience_required',
        'salary_min',
        'salary_max',
        'salary_currency',
        'salary_period',
        'location',
        'vacancies',
        'description',
        'is_featured',
        'job_status',
        'posted_at',
        'expires_at',
    ];

    protected $casts = [
        'salary_min' => 'float',
        'salary_max' => 'float',
        'vacancies' => 'integer',
        'is_featured' => 'boolean',
        'posted_at' => 'datetime',
        'expires_at' => 'datetime',
    ];

    public function getDescriptionExcerptAttribute(): string
    {
        $plain = strip_tags($this->description);
        return mb_strimwidth($plain, 0, 120, '...');
    }

    public function company()
    {
        return $this->belongsTo(Company::class, 'company_id', 'company_id');
    }

    public function poster()
    {
        return $this->belongsTo(User::class, 'posted_by_user_id', 'user_id');
    }

    public function category()
    {
        return $this->belongsTo(JobCategory::class, 'category_id', 'category_id');
    }

    public function skills()
    {
        return $this->belongsToMany(Skill::class, 'job_skills', 'job_id', 'skill_id', 'job_id', 'skill_id');
    }

    public function jobSkills()
    {
        return $this->hasMany(JobSkill::class, 'job_id', 'job_id');
    }

    public function applications()
    {
        return $this->hasMany(Application::class, 'job_id', 'job_id');
    }

    public function savedJobs()
    {
        return $this->hasMany(SavedJob::class, 'job_id', 'job_id');
    }
}
