<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Factories\HasFactory;

class City extends Model
{
    use HasFactory;

    protected $fillable = [
        'region_id',
        'nom_ar',
        'nom_fr',
        'nom_en',
        'latitude',
        'longitude',
    ];

    public function region()
    {
        return $this->belongsTo(Region::class);
    }

    public function volunteerProfiles()
    {
        return $this->hasMany(VolunteerProfile::class);
    }

    public function associations()
    {
        return $this->hasMany(Association::class);
    }

    public function activities()
    {
        return $this->hasMany(Activity::class);
    }
}
