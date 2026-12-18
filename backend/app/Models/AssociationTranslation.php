<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class AssociationTranslation extends Model
{
    protected $fillable = [
        'association_id',
        'langue',
        'nom',
        'description',
    ];

    public function association()
    {
        return $this->belongsTo(Association::class);
    }
}
