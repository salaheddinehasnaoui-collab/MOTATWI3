<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Skill;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class VolunteerSkillController extends Controller
{
    /**
     * Afficher toutes les compétences
     * avec le niveau choisi par le volontaire.
     */
    public function index(Request $request)
    {
        $user = $request->user();

        if ($user->role !== 'volunteer') {
            return response()->json([
                'message' => 'Accès réservé aux volontaires.'
            ], 403);
        }

        // Récupérer les compétences déjà choisies
        $selectedSkills = $user->skills()
            ->get()
            ->keyBy('id');

        // Récupérer toutes les compétences disponibles
        $skills = Skill::all()->map(function ($skill) use ($selectedSkills) {

            $selectedSkill = $selectedSkills->get($skill->id);

            return [
                'id' => $skill->id,
                'nom_fr' => $skill->nom_fr,
                'nom_en' => $skill->nom_en,
                'nom_ar' => $skill->nom_ar,
                'selected' => $selectedSkill !== null,
                'niveau' => $selectedSkill?->pivot?->niveau,
            ];
        });

        return response()->json([
            'skills' => $skills
        ]);
    }

    /**
     * Ajouter, modifier ou supprimer les compétences.
     */
    public function update(Request $request)
    {
        $user = $request->user();

        if ($user->role !== 'volunteer') {
            return response()->json([
                'message' => 'Accès réservé aux volontaires.'
            ], 403);
        }

        $validated = $request->validate([
            'skills' => 'present|array',

            'skills.*.skill_id' => [
                'required',
                'integer',
                'distinct',
                'exists:skills,id'
            ],

            'skills.*.niveau' => [
                'required',
                Rule::in([
                    'beginner',
                    'intermediate',
                    'advanced'
                ])
            ],
        ]);

        $skillsToSync = [];

        foreach ($validated['skills'] as $skill) {
            $skillsToSync[$skill['skill_id']] = [
                'niveau' => $skill['niveau']
            ];
        }

        // Synchroniser les compétences
        // Les anciennes compétences non envoyées seront supprimées.
        $user->skills()->sync($skillsToSync);

        // Retourner les compétences mises à jour
        $selectedSkills = $user->skills()
            ->get()
            ->keyBy('id');

        $skills = Skill::all()->map(function ($skill) use ($selectedSkills) {

            $selectedSkill = $selectedSkills->get($skill->id);

            return [
                'id' => $skill->id,
                'nom_fr' => $skill->nom_fr,
                'nom_en' => $skill->nom_en,
                'nom_ar' => $skill->nom_ar,
                'selected' => $selectedSkill !== null,
                'niveau' => $selectedSkill?->pivot?->niveau,
            ];
        });

        return response()->json([
            'message' => 'Compétences mises à jour avec succès.',
            'skills' => $skills
        ]);
    }
}
