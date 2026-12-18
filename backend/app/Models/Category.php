<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Category extends Model
{
    protected $fillable = [
        'nom_ar',
        'nom_fr',
        'nom_en',
        'description_ar',
        'description_fr',
        'description_en',
        'icon',
    ];

    public function activities()
    {
        return $this->hasMany(Activity::class);
    }
}
