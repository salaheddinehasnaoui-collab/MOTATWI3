<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Application extends Model
{
    protected $fillable = [
        'activity_id',
        'volunteer_id',
        'statut',
        'date_candidature',
        'message',
    ];

    protected function casts(): array
    {
        return [
            'date_candidature' => 'datetime',
        ];
    }

    public function activity()
    {
        return $this->belongsTo(Activity::class);
    }

    public function volunteer()
    {
        return $this->belongsTo(User::class, 'volunteer_id');
    }

    public function attendance()
    {
        return $this->hasOne(Attendance::class);
    }
}
