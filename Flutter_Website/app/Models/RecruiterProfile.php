<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class RecruiterProfile extends Model
{
    use HasFactory;

    protected $table = 'recruiter_profiles';
    protected $primaryKey = 'recruiter_profile_id';

    protected $fillable = [
        'user_id',
        'designation',
        'department',
    ];

    public function user()
    {
        return $this->belongsTo(User::class, 'user_id', 'user_id');
    }
}
