<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Company extends Model
{
    use HasFactory;

    protected $table = 'companies';
    protected $primaryKey = 'company_id';

    protected $fillable = [
        'recruiter_user_id',
        'company_name',
        'industry',
        'website',
        'company_email',
        'company_phone',
        'city',
        'full_address',
        'description',
        'logo_path',
        'company_size',
        'founded_year',
        'approval_status',
        'company_status',
    ];

    public function getLogoUrlAttribute(): ?string
    {
        if (!$this->logo_path) {
            return null;
        }

        if (filter_var($this->logo_path, FILTER_VALIDATE_URL)) {
            return $this->logo_path;
        }

        return url('storage/' . ltrim($this->logo_path, '/'));
    }

    public function recruiter()
    {
        return $this->belongsTo(User::class, 'recruiter_user_id', 'user_id');
    }

    public function jobs()
    {
        return $this->hasMany(Job::class, 'company_id', 'company_id');
    }
}
