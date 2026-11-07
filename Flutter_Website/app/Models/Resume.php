<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Resume extends Model
{
    use HasFactory;

    protected $table = 'resumes';
    protected $primaryKey = 'resume_id';
    public $timestamps = false;

    protected $fillable = [
        'user_id',
        'file_name',
        'file_path',
        'file_type',
        'file_size_bytes',
        'ats_score',
        'is_primary',
        'uploaded_at',
    ];

    protected $casts = [
        'file_size_bytes' => 'integer',
        'ats_score' => 'float',
        'is_primary' => 'boolean',
        'uploaded_at' => 'datetime',
    ];

    public function getPreviewUrlAttribute(): string
    {
        return url('api/v1/seeker/resumes/' . $this->resume_id . '/preview');
    }

    public function getDownloadUrlAttribute(): string
    {
        return url('api/v1/seeker/resumes/' . $this->resume_id . '/download');
    }

    public function user()
    {
        return $this->belongsTo(User::class, 'user_id', 'user_id');
    }

    public function applications()
    {
        return $this->hasMany(Application::class, 'resume_id', 'resume_id');
    }
}
