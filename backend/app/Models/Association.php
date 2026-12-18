<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Factories\HasFactory;

class Association extends Model
{
    use HasFactory;

    protected $fillable = [
        'nom',
        'description',
        'email',
        'telephone',
        'adresse',
        'city_id',
        'logo',
        'document_verification',
        'statut_verification',
    ];

    public function city()
    {
        return $this->belongsTo(City::class);
    }

    public function members()
    {
        return $this->hasMany(AssociationMember::class);
    }

    public function activities()
    {
        return $this->hasMany(Activity::class);
    }

    public function translations()
    {
        return $this->hasMany(AssociationTranslation::class);
    }
}
