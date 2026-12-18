<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Activity;
use App\Models\Favorite;
use Illuminate\Http\Request;

class FavoriteController extends Controller
{
    // Ajouter une activité aux favoris
    public function store(Request $request, $activityId)
    {
        $user = $request->user();

        if ($user->role !== 'volunteer') {
            return response()->json([
                'message' => 'Accès réservé aux bénévoles.'
            ], 403);
        }

        $activity = Activity::findOrFail($activityId);

        $favorite = Favorite::firstOrCreate([
            'volunteer_id' => $user->id,
            'activity_id' => $activity->id,
        ]);

        if (!$favorite->wasRecentlyCreated) {
            return response()->json([
                'message' => 'Cette activité est déjà dans vos favoris.'
            ], 409);
        }

        return response()->json([
            'message' => 'Activité ajoutée aux favoris avec succès.',
            'favorite' => $favorite->load('activity:id,titre,image')
        ], 201);
    }

    // Consulter ses favoris
    public function index(Request $request)
    {
        $user = $request->user();

        if ($user->role !== 'volunteer') {
            return response()->json([
                'message' => 'Accès réservé aux bénévoles.'
            ], 403);
        }

        $favorites = Favorite::where('volunteer_id', $user->id)
            ->with('activity:id,titre,image,description,date_debut,date_fin,adresse')
            ->latest()
            ->paginate(10);

        return response()->json([
            'message' => 'Favoris récupérés avec succès.',
            'favorites' => $favorites,
        ]);
    }

    // Supprimer une activité des favoris
    public function destroy(Request $request, $activityId)
    {
        $user = $request->user();

        if ($user->role !== 'volunteer') {
            return response()->json([
                'message' => 'Accès réservé aux bénévoles.'
            ], 403);
        }

        $favorite = Favorite::where('volunteer_id', $user->id)
            ->where('activity_id', $activityId)
            ->first();

        if (!$favorite) {
            return response()->json([
                'message' => 'Cette activité ne figure pas dans vos favoris.'
            ], 404);
        }

        $favorite->delete();

        return response()->json([
            'message' => 'Activité supprimée des favoris avec succès.'
        ]);
    }
}
