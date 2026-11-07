<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Interview extends Model
{
    use HasFactory;

    protected $table = 'interviews';
    protected $primaryKey = 'interview_id';

    protected $fillable = [
        'application_id',
        'scheduled_by_user_id',
        'interview_date',
        'interview_time',
        'interview_platform',
        'meeting_link_or_location',
        'interview_status',
        'interviewer_notes',
    ];

    protected $casts = [
        'interview_date' => 'date:Y-m-d',
    ];

    public function application()
    {
        return $this->belongsTo(Application::class, 'application_id', 'application_id');
    }

    public function scheduledBy()
    {
        return $this->belongsTo(User::class, 'scheduled_by_user_id', 'user_id');
    }
}
