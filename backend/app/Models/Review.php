<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Review extends Model
{
    protected $fillable = [
        'activity_id',
        'volunteer_id',
        'note',
        'commentaire',
    ];

    public function activity()
    {
        return $this->belongsTo(Activity::class);
    }

    public function volunteer()
    {
        return $this->belongsTo(User::class, 'volunteer_id');
    }
}
