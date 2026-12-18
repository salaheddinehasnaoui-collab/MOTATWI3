<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Category;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class AdminCategoryController extends Controller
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

    // 1. Liste des catégories
    // Liste publique des catégories pour les formulaires
public function publicIndex()
{
    $categories = Category::select(
        'id',
        'nom_ar',
        'nom_fr',
        'nom_en'
    )->orderBy('id')->get();

    return response()->json([
        'message' => 'Catégories récupérées avec succès.',
        'categories' => $categories,
    ]);
}
    public function index(Request $request)
    {
        if ($response = $this->checkAdmin($request)) return $response;

        $categories = Category::withCount('activities')
            ->latest()
            ->get();

        return response()->json([
            'message' => 'Catégories récupérées avec succès.',
            'categories' => $categories,
        ]);
        
    }

    // 2. Détails d'une catégorie
    public function show(Request $request, $id)
    {
        if ($response = $this->checkAdmin($request)) return $response;

        $category = Category::withCount('activities')
            ->findOrFail($id);

        return response()->json([
            'message' => 'Détails de la catégorie récupérés avec succès.',
            'category' => $category,
        ]);
    }

    // 3. Ajouter une catégorie
    public function store(Request $request)
    {
        if ($response = $this->checkAdmin($request)) return $response;

        $validated = $request->validate([
            'nom_ar' => 'required|string|max:255',
            'nom_fr' => 'required|string|max:255',
            'nom_en' => 'required|string|max:255',
            'description_ar' => 'nullable|string',
            'description_fr' => 'nullable|string',
            'description_en' => 'nullable|string',
            'icon' => 'nullable|string|max:255',
        ]);

        $category = Category::create($validated);

        return response()->json([
            'message' => 'Catégorie ajoutée avec succès.',
            'category' => $category,
        ], 201);
    }

    // 4. Modifier une catégorie
    public function update(Request $request, $id)
    {
        if ($response = $this->checkAdmin($request)) return $response;

        $category = Category::findOrFail($id);

        $validated = $request->validate([
            'nom_ar' => 'sometimes|required|string|max:255',
            'nom_fr' => 'sometimes|required|string|max:255',
            'nom_en' => 'sometimes|required|string|max:255',
            'description_ar' => 'nullable|string',
            'description_fr' => 'nullable|string',
            'description_en' => 'nullable|string',
            'icon' => 'nullable|string|max:255',
        ]);

        $category->update($validated);

        return response()->json([
            'message' => 'Catégorie modifiée avec succès.',
            'category' => $category,
        ]);
    }

    // 5. Supprimer une catégorie
    public function destroy(Request $request, $id)
    {
        if ($response = $this->checkAdmin($request)) return $response;

        $category = Category::findOrFail($id);

        if ($category->activities()->exists()) {
            return response()->json([
                'message' => 'Impossible de supprimer cette catégorie car elle est utilisée par des activités.'
            ], 409);
        }

        $category->delete();

        return response()->json([
            'message' => 'Catégorie supprimée avec succès.'
        ]);
    }
}
