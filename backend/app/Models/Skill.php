<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Skill extends Model
{
    protected $fillable = [
        'nom_ar',
        'nom_fr',
        'nom_en',
    ];

    public function volunteers()
    {
        return $this->belongsToMany(
            User::class,
            'volunteer_skills',
            'skill_id',
            'volunteer_id'
        )->withPivot('niveau')->withTimestamps();
    }
}
