<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Activity;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

class ActivityController extends Controller
{
    /**
     * Liste des activités publiées pour les bénévoles.
     */
    public function volunteerIndex(Request $request)
    {
        $activities = Activity::where('statut', 'published')
            ->with([
                'association',
                'category',
                'city',
            ])
            ->withCount('applications')
            ->latest()
            ->paginate(10);

        return response()->json([
            'message' => 'Liste des activités récupérée avec succès.',
            'activities' => $activities,
        ]);
    }

    /**
     * Afficher les détails d'une activité pour un bénévole.
     */
    public function volunteerShow(Request $request, $id)
    {
        $user = $request->user();

        if (!$user || $user->role !== 'volunteer') {
            return response()->json([
                'message' => 'Accès réservé aux bénévoles.'
            ], 403);
        }

        $activity = Activity::where('statut', 'published')
            ->with([
                'association',
                'category',
                'city',
            ])
            ->withCount([
                'applications as accepted_applications_count' => function ($query) {
                    $query->where('statut', 'accepted');
                }
            ])
            ->find($id);

        if (!$activity) {
            return response()->json([
                'message' => 'Activité introuvable.'
            ], 404);
        }

        $activity->places_restantes = max(
            0,
            $activity->nombre_places - $activity->accepted_applications_count
        );

        return response()->json([
            'message' => 'Détails de l’activité récupérés avec succès.',
            'activity' => $activity,
        ]);
    }

    /**
     * Créer une activité pour une association.
     */
    public function store(Request $request)
    {
        $user = $request->user();

        if ($user->role !== 'association') {
            return response()->json([
                'message' => 'Accès réservé aux associations.'
            ], 403);
        }

        $membership = $user->associationMembers()
            ->whereIn('role', ['owner', 'manager'])
            ->with('association')
            ->first();

        if (!$membership) {
            return response()->json([
                'message' => 'Aucune association trouvée.'
            ], 404);
        }

        $association = $membership->association;

        $validated = $request->validate([
            'category_id' => 'required|exists:categories,id',
            'city_id' => 'required|exists:cities,id',
            'titre' => 'required|string|max:255',
            'description' => 'required|string',
            'image' => 'nullable|image|mimes:jpg,jpeg,png,webp|max:2048',
            'adresse' => 'required|string|max:255',
            'latitude' => 'nullable|numeric|between:-90,90',
            'longitude' => 'nullable|numeric|between:-180,180',
            'date_debut' => 'required|date|after:now',
            'date_fin' => 'required|date|after:date_debut',
            'date_limite' => 'required|date|before:date_debut',
            'nombre_places' => 'required|integer|min:1',
        ]);

        $statut = $association->statut_verification === 'verified'
            ? 'published'
            : 'draft';

        $activity = new Activity($validated);

        $activity->association_id = $association->id;
        $activity->statut = $statut;

        if ($request->hasFile('image')) {
            $activity->image = $request->file('image')
                ->store('activities', 'public');
        }

        $activity->save();

        return response()->json([
            'message' => 'Activité créée avec succès.',
            'activity' => $activity->load([
                'association',
                'category',
                'city'
            ]),
        ], 201);
    }

    /**
     * Liste des activités de l'association connectée.
     */
    public function index(Request $request)
    {
        $user = $request->user();

        if ($user->role !== 'association') {
            return response()->json([
                'message' => 'Accès réservé aux associations.'
            ], 403);
        }

        $membership = $user->associationMembers()
            ->whereIn('role', ['owner', 'manager'])
            ->first();

        if (!$membership) {
            return response()->json([
                'message' => 'Aucune association trouvée.'
            ], 404);
        }

        $activities = Activity::where(
            'association_id',
            $membership->association_id
        )
            ->with(['category', 'city'])
            ->withCount('applications')
            ->latest()
            ->paginate(10);

        return response()->json([
            'message' => 'Liste des activités récupérée avec succès.',
            'activities' => $activities,
        ]);
    }

    /**
     * Afficher une activité de l'association.
     */
    public function show(Request $request, $id)
    {
        $user = $request->user();

        if ($user->role !== 'association') {
            return response()->json([
                'message' => 'Accès réservé aux associations.'
            ], 403);
        }

        $membership = $user->associationMembers()
            ->whereIn('role', ['owner', 'manager'])
            ->first();

        if (!$membership) {
            return response()->json([
                'message' => 'Aucune association trouvée.'
            ], 404);
        }

        $activity = Activity::where(
            'association_id',
            $membership->association_id
        )
            ->with(['association', 'category', 'city'])
            ->withCount('applications')
            ->find($id);

        if (!$activity) {
            return response()->json([
                'message' => 'Activité introuvable.'
            ], 404);
        }

        return response()->json([
            'message' => 'Détails de l’activité récupérés avec succès.',
            'activity' => $activity,
        ]);
    }

    /**
     * Modifier une activité.
     */
    public function update(Request $request, $id)
    {
        $user = $request->user();

        if ($user->role !== 'association') {
            return response()->json([
                'message' => 'Accès réservé aux associations.'
            ], 403);
        }

        $membership = $user->associationMembers()
            ->whereIn('role', ['owner', 'manager'])
            ->first();

        if (!$membership) {
            return response()->json([
                'message' => 'Aucune association trouvée.'
            ], 404);
        }

        $activity = Activity::where(
            'association_id',
            $membership->association_id
        )->find($id);

        if (!$activity) {
            return response()->json([
                'message' => 'Activité introuvable.'
            ], 404);
        }

        $validated = $request->validate([
            'category_id' => 'sometimes|required|exists:categories,id',
            'city_id' => 'sometimes|required|exists:cities,id',
            'titre' => 'sometimes|required|string|max:255',
            'description' => 'sometimes|required|string',
            'image' => 'sometimes|nullable|image|mimes:jpg,jpeg,png,webp|max:2048',
            'adresse' => 'sometimes|required|string|max:255',
            'latitude' => 'sometimes|nullable|numeric|between:-90,90',
            'longitude' => 'sometimes|nullable|numeric|between:-180,180',
            'date_debut' => 'sometimes|required|date',
            'date_fin' => 'sometimes|required|date',
            'date_limite' => 'sometimes|required|date',
            'nombre_places' => 'sometimes|required|integer|min:1',
        ]);

        $dateDebut = $validated['date_debut'] ?? $activity->date_debut;
        $dateFin = $validated['date_fin'] ?? $activity->date_fin;
        $dateLimite = $validated['date_limite'] ?? $activity->date_limite;

        if (
            strtotime($dateFin) <= strtotime($dateDebut) ||
            strtotime($dateLimite) >= strtotime($dateDebut)
        ) {
            return response()->json([
                'message' => 'Les dates de l’activité sont invalides.'
            ], 422);
        }

        if ($request->hasFile('image')) {
            if ($activity->image) {
                Storage::disk('public')->delete($activity->image);
            }

            $validated['image'] = $request->file('image')
                ->store('activities', 'public');
        }

        $activity->update($validated);

        return response()->json([
            'message' => 'Activité mise à jour avec succès.',
            'activity' => $activity->fresh()->load([
                'category',
                'city'
            ]),
        ]);
    }

    /**
     * Annuler une activité.
     */
    public function destroy(Request $request, $id)
    {
        $user = $request->user();

        if ($user->role !== 'association') {
            return response()->json([
                'message' => 'Accès réservé aux associations.'
            ], 403);
        }

        $membership = $user->associationMembers()
            ->whereIn('role', ['owner', 'manager'])
            ->first();

        if (!$membership) {
            return response()->json([
                'message' => 'Aucune association trouvée.'
            ], 404);
        }

        $activity = Activity::where(
            'association_id',
            $membership->association_id
        )->find($id);

        if (!$activity) {
            return response()->json([
                'message' => 'Activité introuvable.'
            ], 404);
        }

        if ($activity->statut === 'cancelled') {
            return response()->json([
                'message' => 'Cette activité est déjà annulée.'
            ], 422);
        }

        $activity->update([
            'statut' => 'cancelled',
        ]);

        return response()->json([
            'message' => 'Activité annulée avec succès.',
            'activity' => $activity->fresh(),
        ]);
    }
}
