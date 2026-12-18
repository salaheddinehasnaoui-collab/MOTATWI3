<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ActivityTranslation extends Model
{
    protected $fillable = [
        'activity_id',
        'langue',
        'titre',
        'description',
    ];

    public function activity()
    {
        return $this->belongsTo(Activity::class);
    }
}
