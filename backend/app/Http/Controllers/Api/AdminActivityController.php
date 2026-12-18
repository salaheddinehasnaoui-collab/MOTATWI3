<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Activity;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class AdminActivityController extends Controller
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

    // 1. Liste de toutes les activités
    public function index(Request $request)
    {
        if ($response = $this->checkAdmin($request)) return $response;

        $activities = Activity::with([
            'association:id,nom',
            'city:id,nom_fr',
            'category:id,nom_fr'
        ])->latest()->paginate(15);

        return response()->json([
            'message' => 'Activités récupérées avec succès.',
            'activities' => $activities,
        ]);
    }

    // 2. Détails d'une activité
    public function show(Request $request, $id)
    {
        if ($response = $this->checkAdmin($request)) return $response;

        $activity = Activity::with([
            'association:id,nom,email',
            'city:id,nom_fr',
            'category:id,nom_fr',
            'applications'
        ])->findOrFail($id);

        return response()->json([
            'message' => 'Détails de l’activité récupérés avec succès.',
            'activity' => $activity,
        ]);
    }

    // 3. Modifier le statut d'une activité
    public function updateStatus(Request $request, $id)
    {
        if ($response = $this->checkAdmin($request)) return $response;

        $request->validate([
            'statut' => [
                'required',
                Rule::in([
                    'draft',
                    'published',
                    'full',
                    'completed',
                    'cancelled'
                ]),
            ],
        ]);

        $activity = Activity::findOrFail($id);

        $activity->statut = $request->statut;
        $activity->save();

        return response()->json([
            'message' => 'Statut de l’activité modifié avec succès.',
            'activity' => [
                'id' => $activity->id,
                'titre' => $activity->titre,
                'statut' => $activity->statut,
            ],
        ]);
    }
}
