<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Factories\HasFactory;

class Region extends Model
{
    use HasFactory;

    protected $fillable = [
        'nom_ar',
        'nom_fr',
        'nom_en',
    ];

    public function cities()
    {
        return $this->hasMany(City::class);
    }
}
