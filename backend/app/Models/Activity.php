<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Activity extends Model
{
    protected $fillable = [
        'association_id',
        'category_id',
        'city_id',
        'titre',
        'description',
        'image',
        'adresse',
        'latitude',
        'longitude',
        'date_debut',
        'date_fin',
        'date_limite',
        'nombre_places',
        'statut',
    ];

    protected function casts(): array
    {
        return [
            'date_debut' => 'datetime',
            'date_fin' => 'datetime',
            'date_limite' => 'datetime',
        ];
    }

    public function association()
    {
        return $this->belongsTo(Association::class);
    }

    public function category()
    {
        return $this->belongsTo(Category::class);
    }

    public function city()
    {
        return $this->belongsTo(City::class);
    }

    public function applications()
    {
        return $this->hasMany(Application::class);
    }

    public function translations()
    {
        return $this->hasMany(ActivityTranslation::class);
    }

    public function favorites()
    {
        return $this->hasMany(Favorite::class);
    }

    public function reviews()
    {
        return $this->hasMany(Review::class);
    }
}
