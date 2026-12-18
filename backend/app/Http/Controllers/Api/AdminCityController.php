<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\City;
use Illuminate\Http\Request;

class AdminCityController extends Controller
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

    // Liste publique des villes pour les formulaires d'inscription
    public function publicIndex()
    {
        $cities = City::select(
            'id',
            'nom_ar',
            'nom_fr',
            'nom_en',
            'region_id'
        )
            ->orderBy('nom_fr')
            ->get();

        return response()->json([
            'message' => 'Villes récupérées avec succès.',
            'cities' => $cities,
        ]);
    }

    // 1. Liste des villes - Admin
    public function index(Request $request)
    {
        if ($response = $this->checkAdmin($request)) {
            return $response;
        }

        $cities = City::with('region:id,nom_fr')
            ->withCount([
                'volunteerProfiles',
                'associations',
                'activities'
            ])
            ->orderBy('nom_fr')
            ->paginate(20);

        return response()->json([
            'message' => 'Villes récupérées avec succès.',
            'cities' => $cities,
        ]);
    }

    // 2. Détails d'une ville
    public function show(Request $request, $id)
    {
        if ($response = $this->checkAdmin($request)) {
            return $response;
        }

        $city = City::with('region:id,nom_fr')
            ->withCount([
                'volunteerProfiles',
                'associations',
                'activities'
            ])
            ->findOrFail($id);

        return response()->json([
            'message' => 'Détails de la ville récupérés avec succès.',
            'city' => $city,
        ]);
    }

    // 3. Ajouter une ville
    public function store(Request $request)
    {
        if ($response = $this->checkAdmin($request)) {
            return $response;
        }

        $validated = $request->validate([
            'region_id' => 'required|exists:regions,id',
            'nom_ar' => 'required|string|max:255',
            'nom_fr' => 'required|string|max:255',
            'nom_en' => 'required|string|max:255',
            'latitude' => 'nullable|numeric|between:-90,90',
            'longitude' => 'nullable|numeric|between:-180,180',
        ]);

        $city = City::create($validated);

        return response()->json([
            'message' => 'Ville ajoutée avec succès.',
            'city' => $city,
        ], 201);
    }

    // 4. Modifier une ville
    public function update(Request $request, $id)
    {
        if ($response = $this->checkAdmin($request)) {
            return $response;
        }

        $city = City::findOrFail($id);

        $validated = $request->validate([
            'region_id' => 'sometimes|required|exists:regions,id',
            'nom_ar' => 'sometimes|required|string|max:255',
            'nom_fr' => 'sometimes|required|string|max:255',
            'nom_en' => 'sometimes|required|string|max:255',
            'latitude' => 'nullable|numeric|between:-90,90',
            'longitude' => 'nullable|numeric|between:-180,180',
        ]);

        $city->update($validated);

        return response()->json([
            'message' => 'Ville modifiée avec succès.',
            'city' => $city,
        ]);
    }

    // 5. Supprimer une ville
    public function destroy(Request $request, $id)
    {
        if ($response = $this->checkAdmin($request)) {
            return $response;
        }

        $city = City::findOrFail($id);

        if (
            $city->volunteerProfiles()->exists() ||
            $city->associations()->exists() ||
            $city->activities()->exists()
        ) {
            return response()->json([
                'message' => 'Impossible de supprimer cette ville car elle est utilisée.'
            ], 409);
        }

        $city->delete();

        return response()->json([
            'message' => 'Ville supprimée avec succès.'
        ]);
    }
}
