<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class UserEmploymentPreference extends Model
{
    use HasFactory;

    protected $table = 'user_employment_preferences';
    protected $primaryKey = 'preference_id';
    public $timestamps = false;

    protected $fillable = [
        'user_id',
        'employment_type',
    ];

    public function user()
    {
        return $this->belongsTo(User::class, 'user_id', 'user_id');
    }
}
