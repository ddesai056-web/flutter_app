<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Application extends Model
{
    use HasFactory;

    protected $table = 'applications';
    protected $primaryKey = 'application_id';

    const CREATED_AT = 'applied_at';
    const UPDATED_AT = 'updated_at';

    protected $fillable = [
        'job_id',
        'applicant_user_id',
        'resume_id',
        'cover_letter',
        'application_status',
        'applied_at',
        'recruiter_notes',
    ];

    protected $casts = [
        'applied_at' => 'datetime',
    ];

    public function job()
    {
        return $this->belongsTo(Job::class, 'job_id', 'job_id');
    }

    public function applicant()
    {
        return $this->belongsTo(User::class, 'applicant_user_id', 'user_id');
    }

    public function resume()
    {
        return $this->belongsTo(Resume::class, 'resume_id', 'resume_id');
    }

    public function statusHistory()
    {
        return $this->hasMany(ApplicationStatusHistory::class, 'application_id', 'application_id')->orderBy('changed_at', 'asc')->orderBy('history_id', 'asc');
    }

    public function interviews()
    {
        return $this->hasMany(Interview::class, 'application_id', 'application_id')->orderByDesc('interview_date')->orderByDesc('interview_time');
    }

    public function latestInterview()
    {
        return $this->hasOne(Interview::class, 'application_id', 'application_id')->latestOfMany('interview_id');
    }
}
