<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Report extends Model
{
    protected $fillable = [
        'reporter_id',
        'activity_id',
        'association_id',
        'motif',
        'description',
        'statut',
    ];

    public function reporter()
    {
        return $this->belongsTo(User::class, 'reporter_id');
    }

    public function activity()
    {
        return $this->belongsTo(Activity::class);
    }

    public function association()
    {
        return $this->belongsTo(Association::class);
    }
}
