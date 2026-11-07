<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Project extends Model
{
    use HasFactory;

    protected $table = 'projects';
    protected $primaryKey = 'project_id';

    protected $fillable = [
        'user_id',
        'project_title',
        'category',
        'user_role',
        'is_ongoing',
        'start_month',
        'start_year',
        'end_month',
        'end_year',
        'description',
        'project_url',
        'display_order',
    ];

    protected $casts = [
        'is_ongoing' => 'boolean',
        'start_month' => 'integer',
        'start_year' => 'integer',
        'end_month' => 'integer',
        'end_year' => 'integer',
        'display_order' => 'integer',
    ];

    public function user()
    {
        return $this->belongsTo(User::class, 'user_id', 'user_id');
    }

    public function technologies()
    {
        return $this->hasMany(ProjectTechnology::class, 'project_id', 'project_id');
    }
}
