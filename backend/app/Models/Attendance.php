<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Attendance extends Model
{
    protected $fillable = [
        'application_id',
        'qr_token',
        'heure_arrivee',
        'heure_depart',
        'heures_validees',
        'statut',
        'validated_by',
    ];

    protected function casts(): array
    {
        return [
            'heure_arrivee' => 'datetime',
            'heure_depart' => 'datetime',
            'heures_validees' => 'decimal:2',
        ];
    }

    public function application()
    {
        return $this->belongsTo(Application::class);
    }

    public function validator()
    {
        return $this->belongsTo(User::class, 'validated_by');
    }

    public function certificate()
    {
        return $this->hasOne(Certificate::class);
    }
}
