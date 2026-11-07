<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Certification extends Model
{
    use HasFactory;

    protected $table = 'certifications';
    protected $primaryKey = 'certification_id';

    protected $fillable = [
        'user_id',
        'certification_name',
        'issuing_organization',
        'issue_date',
        'expiry_date',
        'credential_id',
        'credential_url',
        'certificate_file_path',
    ];

    protected $casts = [
        'issue_date' => 'date:Y-m-d',
        'expiry_date' => 'date:Y-m-d',
    ];

    public function getCertificateFileUrlAttribute(): ?string
    {
        if (!$this->certificate_file_path) {
            return null;
        }

        if (filter_var($this->certificate_file_path, FILTER_VALIDATE_URL)) {
            return $this->certificate_file_path;
        }

        return url('api/v1/seeker/certifications/' . $this->certification_id . '/file');
    }

    public function user()
    {
        return $this->belongsTo(User::class, 'user_id', 'user_id');
    }
}
