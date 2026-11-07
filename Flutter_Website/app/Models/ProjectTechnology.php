<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class ProjectTechnology extends Model
{
    use HasFactory;

    protected $table = 'project_technologies';
    protected $primaryKey = 'project_technology_id';
    public $timestamps = false;

    protected $fillable = [
        'project_id',
        'technology_name',
    ];

    public function project()
    {
        return $this->belongsTo(Project::class, 'project_id', 'project_id');
    }
}
