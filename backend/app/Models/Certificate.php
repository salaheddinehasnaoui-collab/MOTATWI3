<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Certificate extends Model
{
    protected $fillable = [
        'attendance_id',
        'numero_certificat',
        'fichier_pdf',
        'date_emission',
        'verification_token',
    ];

    protected function casts(): array
    {
        return [
            'date_emission' => 'date',
        ];
    }

    public function attendance()
    {
        return $this->belongsTo(Attendance::class);
    }
}
