<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Skill;
use Illuminate\Http\Request;

class AdminSkillController extends Controller
{
    private function checkAdmin(Request $request)
    {
        if (!$request->user() || $request->user()->role !== 'admin') {
            return response()->json([
                'message' => 'Accès réservé à l’administrateur.'
            ], 403);
        }

        return null;
    }

    // 1. Liste des compétences
    public function index(Request $request)
    {
        if ($response = $this->checkAdmin($request)) return $response;

        $skills = Skill::withCount('volunteers')
            ->orderBy('nom_fr')
            ->paginate(20);

        return response()->json([
            'message' => 'Compétences récupérées avec succès.',
            'skills' => $skills,
        ]);
    }

    // 2. Détails d'une compétence
    public function show(Request $request, $id)
    {
        if ($response = $this->checkAdmin($request)) return $response;

        $skill = Skill::withCount('volunteers')
            ->findOrFail($id);

        return response()->json([
            'message' => 'Détails de la compétence récupérés avec succès.',
            'skill' => $skill,
        ]);
    }

    // 3. Ajouter une compétence
    public function store(Request $request)
    {
        if ($response = $this->checkAdmin($request)) return $response;

        $validated = $request->validate([
            'nom_ar' => 'required|string|max:255',
            'nom_fr' => 'required|string|max:255',
            'nom_en' => 'required|string|max:255',
        ]);

        $skill = Skill::create($validated);

        return response()->json([
            'message' => 'Compétence ajoutée avec succès.',
            'skill' => $skill,
        ], 201);
    }

    // 4. Modifier une compétence
    public function update(Request $request, $id)
    {
        if ($response = $this->checkAdmin($request)) return $response;

        $skill = Skill::findOrFail($id);

        $validated = $request->validate([
            'nom_ar' => 'sometimes|required|string|max:255',
            'nom_fr' => 'sometimes|required|string|max:255',
            'nom_en' => 'sometimes|required|string|max:255',
        ]);

        $skill->update($validated);

        return response()->json([
            'message' => 'Compétence modifiée avec succès.',
            'skill' => $skill,
        ]);
    }

    // 5. Supprimer une compétence
    public function destroy(Request $request, $id)
    {
        if ($response = $this->checkAdmin($request)) return $response;

        $skill = Skill::findOrFail($id);

        if ($skill->volunteers()->exists()) {
            return response()->json([
                'message' => 'Impossible de supprimer cette compétence car elle est utilisée par des bénévoles.'
            ], 409);
        }

        $skill->delete();

        return response()->json([
            'message' => 'Compétence supprimée avec succès.'
        ]);
    }
}
