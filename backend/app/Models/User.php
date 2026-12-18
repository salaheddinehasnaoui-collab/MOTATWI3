<?php
namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Laravel\Sanctum\HasApiTokens;
use App\Models\Skill;
class User extends Authenticatable
{
    use HasApiTokens, HasFactory;

    protected $fillable = [
        'nom',
        'prenom',
        'email',
        'telephone',
        'password',
        'role',
        'langue',
        'photo',
        'is_active',
    ];

    protected $hidden = [
        'password',
        'remember_token',
    ];

    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'password' => 'hashed',
            'is_active' => 'boolean',
        ];
    }

    // Un utilisateur possède un profil volontaire
    public function volunteerProfile()
    {
        return $this->hasOne(VolunteerProfile::class);
    }

    // Un utilisateur peut appartenir à plusieurs associations
    public function associationMembers()
    {
        return $this->hasMany(AssociationMember::class);
    }

    // Les candidatures du volontaire
    public function applications()
    {
        return $this->hasMany(Application::class, 'volunteer_id');
    }

    // Les compétences du volontaire
    public function skills()
    {
        return $this->belongsToMany(
            Skill::class,
            'volunteer_skills',
            'volunteer_id',
            'skill_id'
        )->withPivot('niveau')->withTimestamps();
    }

    // Les activités favorites
    public function favorites()
    {
        return $this->hasMany(Favorite::class, 'volunteer_id');
    }
}
