<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class JobSeekerProfile extends Model
{
    use HasFactory;

    protected $table = 'job_seeker_profiles';
    protected $primaryKey = 'user_id';
    public $incrementing = false;

    protected $fillable = [
        'user_id',
        'headline',
        'about_me',
        'current_job_title',
        'desired_job_title',
        'experience_level',
        'total_experience_years',
        'preferred_location',
    ];

    protected $casts = [
        'total_experience_years' => 'float',
    ];

    public function user()
    {
        return $this->belongsTo(User::class, 'user_id', 'user_id');
    }
}
