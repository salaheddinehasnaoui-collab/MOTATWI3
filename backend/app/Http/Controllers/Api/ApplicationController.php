<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Application;
use App\Models\Activity;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use App\Models\Notification;

class ApplicationController extends Controller
{
    /**
     * Synchroniser le statut de l'activité selon les places restantes.
     */
    private function synchronizeActivityStatus(Activity $activity): void
    {
        if (!in_array($activity->statut, ['published', 'full'])) {
            return;
        }

        $acceptedCount = $activity->applications()
            ->where('statut', 'accepted')
            ->count();

        if ($acceptedCount >= (int) $activity->nombre_places) {
            $activity->update([
                'statut' => 'full',
            ]);

            return;
        }

        if (
            $activity->statut === 'full' &&
            $activity->association?->statut_verification === 'verified' &&
            $activity->date_debut > now() &&
            $activity->date_limite > now()
        ) {
            $activity->update([
                'statut' => 'published',
            ]);
        }
    }

    /**
     * 1. Le volontaire postule à une activité.
     */
    public function store(Request $request, $activityId)
    {
        $user = $request->user();

        if ($user->role !== 'volunteer') {
            return response()->json([
                'message' => 'Accès réservé aux bénévoles.'
            ], 403);
        }

        $validated = $request->validate([
            'message' => 'nullable|string|max:2000',
        ]);

        return DB::transaction(function () use ($user, $activityId, $validated) {

            $activity = Activity::whereKey($activityId)
                ->lockForUpdate()
                ->firstOrFail();

            if ($activity->statut !== 'published') {
                return response()->json([
                    'message' => 'Cette activité n’accepte pas de candidatures.'
                ], 422);
            }

            if ($activity->date_limite && now()->gt($activity->date_limite)) {
                return response()->json([
                    'message' => 'La date limite de candidature est dépassée.'
                ], 422);
            }

            if (now()->gte($activity->date_debut)) {
                return response()->json([
                    'message' => 'Cette activité a déjà commencé.'
                ], 422);
            }

            $existing = Application::where('activity_id', $activity->id)
                ->where('volunteer_id', $user->id)
                ->lockForUpdate()
                ->first();

            if ($existing && $existing->statut !== 'cancelled') {
                return response()->json([
                    'message' => 'Vous avez déjà postulé à cette activité.'
                ], 409);
            }

            $acceptedCount = $activity->applications()
                ->where('statut', 'accepted')
                ->count();

            if ($acceptedCount >= (int) $activity->nombre_places) {
                $activity->update([
                    'statut' => 'full',
                ]);

                return response()->json([
                    'message' => 'Toutes les places sont réservées.'
                ], 422);
            }

            $data = [
                'activity_id' => $activity->id,
                'volunteer_id' => $user->id,
                'statut' => 'pending',
                'date_candidature' => now(),
                'message' => $validated['message'] ?? null,
            ];

            if ($existing) {
                $existing->update($data);
                $application = $existing->fresh();
            } else {
                $application = Application::create($data);
            }

            return response()->json([
                'message' => 'Candidature envoyée avec succès.',
                'application' => $application->load(
                    'activity.category',
                    'activity.city',
                    'activity.association'
                )
            ], 201);
        });
    }

    /**
     * 2. Liste des candidatures du volontaire.
     */
    public function myApplications(Request $request)
    {
        if ($request->user()->role !== 'volunteer') {
            return response()->json([
                'message' => 'Accès réservé aux bénévoles.'
            ], 403);
        }

        $applications = Application::where(
            'volunteer_id',
            $request->user()->id
        )
            ->with(
                'activity.category',
                'activity.city',
                'activity.association'
            )
            ->latest()
            ->paginate(10);

        return response()->json([
            'message' => 'Liste de vos candidatures.',
            'applications' => $applications
        ]);
    }

    /**
     * 3. Détails d'une candidature du volontaire.
     */
    public function myApplication(Request $request, $id)
    {
        if ($request->user()->role !== 'volunteer') {
            return response()->json([
                'message' => 'Accès réservé aux bénévoles.'
            ], 403);
        }

        $application = Application::where(
            'volunteer_id',
            $request->user()->id
        )
            ->with(
                'activity.category',
                'activity.city',
                'activity.association'
            )
            ->findOrFail($id);

        return response()->json([
            'message' => 'Détails de la candidature.',
            'application' => $application
        ]);
    }

    /**
     * 4. Le volontaire annule sa candidature.
     */
    public function cancel(Request $request, $id)
    {
        $user = $request->user();

        if ($user->role !== 'volunteer') {
            return response()->json([
                'message' => 'Accès réservé aux bénévoles.'
            ], 403);
        }

        return DB::transaction(function () use ($user, $id) {

            $application = Application::where(
                'volunteer_id',
                $user->id
            )
                ->lockForUpdate()
                ->findOrFail($id);

            if (!in_array($application->statut, ['pending', 'accepted'])) {
                return response()->json([
                    'message' => 'Cette candidature ne peut pas être annulée.'
                ], 422);
            }

            $activity = Activity::whereKey($application->activity_id)
                ->lockForUpdate()
                ->firstOrFail();

            if ($activity->date_debut <= now()) {
                return response()->json([
                    'message' => 'Impossible d’annuler après le début de l’activité.'
                ], 422);
            }

            $application->update([
                'statut' => 'cancelled',
            ]);

            $this->synchronizeActivityStatus($activity);

            return response()->json([
                'message' => 'Candidature annulée avec succès.',
                'places_restantes' => max(
                    0,
                    (int) $activity->nombre_places -
                    $activity->applications()
                        ->where('statut', 'accepted')
                        ->count()
                ),
                'activity_statut' => $activity->fresh()->statut,
            ]);
        });
    }

    /**
     * 5. L'association consulte les candidatures de ses activités.
     */
    public function associationApplications(Request $request)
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
                'message' => 'Aucune association autorisée.'
            ], 403);
        }

        $applications = Application::whereHas(
            'activity',
            function ($query) use ($membership) {
                $query->where(
                    'association_id',
                    $membership->association_id
                );
            }
        )
            ->with('volunteer', 'activity')
            ->latest()
            ->paginate(10);

        return response()->json([
            'message' => 'Liste des candidatures reçues.',
            'applications' => $applications
        ]);
    }

    /**
     * 6. L'association consulte une candidature.
     */
    public function associationApplication(Request $request, $id)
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
                'message' => 'Aucune association autorisée.'
            ], 403);
        }

        $application = Application::whereKey($id)
            ->whereHas('activity', function ($query) use ($membership) {
                $query->where(
                    'association_id',
                    $membership->association_id
                );
            })
            ->with('volunteer', 'activity')
            ->firstOrFail();

        return response()->json([
            'message' => 'Détails de la candidature.',
            'application' => $application
        ]);
    }

    /**
     * 7. L'association accepte une candidature.
     */
    public function accept(Request $request, $id)
    {
        return $this->changeStatus($request, $id, 'accepted');
    }

    /**
     * 8. L'association refuse une candidature.
     */
    public function reject(Request $request, $id)
    {
        return $this->changeStatus($request, $id, 'rejected');
    }

    /**
     * Méthode commune pour accepter ou refuser.
     */
    private function changeStatus(Request $request, $id, $status)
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
                'message' => 'Aucune association autorisée.'
            ], 403);
        }

        return DB::transaction(function () use (
            $membership,
            $id,
            $status
        ) {

            $application = Application::whereKey($id)
                ->whereHas('activity', function ($query) use ($membership) {
                    $query->where(
                        'association_id',
                        $membership->association_id
                    );
                })
                ->lockForUpdate()
                ->firstOrFail();

            $activity = Activity::whereKey($application->activity_id)
                ->lockForUpdate()
                ->firstOrFail();

            if ($application->statut !== 'pending') {
                return response()->json([
                    'message' => 'Cette candidature a déjà été traitée.'
                ], 422);
            }

            if ($status === 'accepted') {

                if (!in_array($activity->statut, ['published', 'full'])) {
                    return response()->json([
                        'message' => 'Cette activité ne peut plus recevoir de candidatures acceptées.'
                    ], 422);
                }

                if ($activity->date_debut <= now()) {
                    return response()->json([
                        'message' => 'Cette activité a déjà commencé.'
                    ], 422);
                }

                if (
                    $activity->date_limite &&
                    now()->gt($activity->date_limite)
                ) {
                    return response()->json([
                        'message' => 'La date limite de candidature est dépassée.'
                    ], 422);
                }

                $acceptedCount = $activity->applications()
                    ->where('statut', 'accepted')
                    ->count();

                if ($acceptedCount >= (int) $activity->nombre_places) {
                    $activity->update([
                        'statut' => 'full',
                    ]);

                    return response()->json([
                        'message' => 'Toutes les places sont déjà réservées.'
                    ], 422);
                }

                $application->update([
                    'statut' => 'accepted',
                ]);

                $this->synchronizeActivityStatus($activity);

            } else {
                $application->update([
                    'statut' => 'rejected',
                ]);
            }

            Notification::create([
                'user_id' => $application->volunteer_id,
                'titre' => $status === 'accepted'
                    ? 'Candidature acceptée'
                    : 'Candidature refusée',
                'contenu' => $status === 'accepted'
                    ? "Votre candidature pour l'activité « {$activity->titre} » a été acceptée."
                    : "Votre candidature pour l'activité « {$activity->titre} » a été refusée.",
                'type' => $status === 'accepted'
                    ? 'application_accepted'
                    : 'application_rejected',
                'lu' => false,
            ]);

            $acceptedCount = $activity->applications()
                ->where('statut', 'accepted')
                ->count();

            return response()->json([
                'message' => $status === 'accepted'
                    ? 'Candidature acceptée avec succès.'
                    : 'Candidature refusée avec succès.',
                'application' => $application->fresh(),
                'accepted_applications_count' => $acceptedCount,
                'places_restantes' => max(
                    0,
                    (int) $activity->nombre_places - $acceptedCount
                ),
                'activity_statut' => $activity->fresh()->statut,
            ]);
        });
    }
}
