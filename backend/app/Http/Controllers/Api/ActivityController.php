<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Activity;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Carbon\Carbon;

class ActivityController extends Controller
{
    /**
     * Ajouter le nombre de places restantes aux activités.
     */
    private function addPlacesRestantes($activities)
    {
        $activities->getCollection()->transform(function ($activity) {
            $acceptedCount = (int) ($activity->accepted_applications_count ?? 0);

            $activity->places_restantes = max(
                0,
                (int) $activity->nombre_places - $acceptedCount
            );

            return $activity;
        });

        return $activities;
    }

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
            ->withCount([
                'applications as accepted_applications_count' => function ($query) {
                    $query->where('statut', 'accepted');
                }
            ])
            ->latest()
            ->paginate(10);

        $activities = $this->addPlacesRestantes($activities);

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
            (int) $activity->nombre_places -
            (int) $activity->accepted_applications_count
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

        $activity->load([
            'association',
            'category',
            'city'
        ]);

        $activity->accepted_applications_count = 0;
        $activity->places_restantes = (int) $activity->nombre_places;

        return response()->json([
            'message' => 'Activité créée avec succès.',
            'activity' => $activity,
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
            ->withCount([
                'applications as accepted_applications_count' => function ($query) {
                    $query->where('statut', 'accepted');
                }
            ])
            ->latest()
            ->paginate(10);

        $activities = $this->addPlacesRestantes($activities);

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
            (int) $activity->nombre_places -
            (int) $activity->accepted_applications_count
        );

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
            ->with('association')
            ->first();

        if (!$membership) {
            return response()->json([
                'message' => 'Aucune association trouvée.'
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

        return DB::transaction(function () use (
            $request,
            $membership,
            $id,
            $validated
        ) {
            $activity = Activity::where(
                'association_id',
                $membership->association_id
            )
                ->lockForUpdate()
                ->find($id);

            if (!$activity) {
                return response()->json([
                    'message' => 'Activité introuvable.'
                ], 404);
            }

            $dateDebut = isset($validated['date_debut'])
                ? Carbon::parse($validated['date_debut'])
                : $activity->date_debut;

            $dateFin = isset($validated['date_fin'])
                ? Carbon::parse($validated['date_fin'])
                : $activity->date_fin;

            $dateLimite = isset($validated['date_limite'])
                ? Carbon::parse($validated['date_limite'])
                : $activity->date_limite;

            if (
                !$dateDebut ||
                !$dateFin ||
                !$dateLimite ||
                $dateFin->lessThanOrEqualTo($dateDebut) ||
                $dateLimite->greaterThanOrEqualTo($dateDebut)
            ) {
                return response()->json([
                    'message' => 'Les dates de l’activité sont invalides.'
                ], 422);
            }

            $acceptedCount = $activity->applications()
                ->where('statut', 'accepted')
                ->count();

            $newPlaces = isset($validated['nombre_places'])
                ? (int) $validated['nombre_places']
                : (int) $activity->nombre_places;

            if ($newPlaces < $acceptedCount) {
                return response()->json([
                    'message' => "Le nombre de places ne peut pas être inférieur au nombre de candidatures acceptées ({$acceptedCount})."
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

            /*
             * Synchroniser le statut selon les places restantes.
             * On ne modifie pas les activités draft, cancelled ou completed.
             */
            if (in_array($activity->statut, ['published', 'full'])) {
                if ($acceptedCount >= $newPlaces) {
                    $activity->update([
                        'statut' => 'full',
                    ]);
                } elseif (
                    $activity->statut === 'full' &&
                    $membership->association?->statut_verification === 'verified' &&
                    $dateDebut->isFuture() &&
                    $dateLimite->isFuture()
                ) {
                    $activity->update([
                        'statut' => 'published',
                    ]);
                }
            }

            $activity = $activity->fresh()
                ->load(['category', 'city']);

            $activity->accepted_applications_count = $acceptedCount;
            $activity->places_restantes = max(
                0,
                (int) $activity->nombre_places - $acceptedCount
            );

            return response()->json([
                'message' => 'Activité mise à jour avec succès.',
                'activity' => $activity,
            ]);
        });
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
