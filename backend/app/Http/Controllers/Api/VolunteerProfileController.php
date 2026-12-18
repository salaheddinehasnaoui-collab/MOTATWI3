<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;

class VolunteerProfileController extends Controller
{
    // Afficher le profil du volontaire
    public function show(Request $request)
    {
        $user = $request->user();

        if ($user->role !== 'volunteer') {
            return response()->json([
                'message' => 'Accès réservé aux volontaires.'
            ], 403);
        }

        $profile = $user->volunteerProfile()->with('city')->first();

        return response()->json([
            'user' => $user,
            'profile' => $profile
        ]);
    }

    // Créer ou modifier le profil
    public function update(Request $request)
    {
        $user = $request->user();

        if ($user->role !== 'volunteer') {
            return response()->json([
                'message' => 'Accès réservé aux volontaires.'
            ], 403);
        }

        $validated = $request->validate([
            'city_id' => 'nullable|exists:cities,id',
            'date_naissance' => 'nullable|date|before:today',
            'bio' => 'nullable|string|max:1000',
            'disponibilite' => 'nullable|string|max:255',
        ]);

        $profile = $user->volunteerProfile()->updateOrCreate(
            ['user_id' => $user->id],
            $validated
        );

        return response()->json([
            'message' => 'Profil mis à jour avec succès.',
            'profile' => $profile
        ]);
    }
}
