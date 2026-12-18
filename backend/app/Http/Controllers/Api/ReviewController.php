<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Activity;
use App\Models\Attendance;
use App\Models\Review;
use Illuminate\Http\Request;

class ReviewController extends Controller
{
    // Ajouter une évaluation
    public function store(Request $request, $activityId)
    {
        $user = $request->user();

        if ($user->role !== 'volunteer') {
            return response()->json([
                'message' => 'Seuls les bénévoles peuvent évaluer une activité.'
            ], 403);
        }

        $request->validate([
            'note' => 'required|integer|min:1|max:5',
            'commentaire' => 'nullable|string|max:2000',
        ]);

        $activity = Activity::findOrFail($activityId);

        // Vérifier que le bénévole a participé et que ses heures sont validées
        $hasValidatedAttendance = Attendance::where('statut', 'validated')
            ->whereHas('application', function ($query) use ($activityId, $user) {
                $query->where('activity_id', $activityId)
                    ->where('volunteer_id', $user->id);
            })
            ->exists();

        if (!$hasValidatedAttendance) {
            return response()->json([
                'message' => 'Vous devez avoir participé à cette activité et avoir vos heures validées.'
            ], 403);
        }

        // Empêcher les évaluations en double
        $existingReview = Review::where('activity_id', $activityId)
            ->where('volunteer_id', $user->id)
            ->first();

        if ($existingReview) {
            return response()->json([
                'message' => 'Vous avez déjà évalué cette activité.'
            ], 409);
        }

        $review = Review::create([
            'activity_id' => $activity->id,
            'volunteer_id' => $user->id,
            'note' => $request->note,
            'commentaire' => $request->commentaire,
        ]);

        return response()->json([
            'message' => 'Évaluation ajoutée avec succès.',
            'review' => $review->load('volunteer:id,nom,prenom'),
        ], 201);
    }

    // Consulter les évaluations d'une activité
    public function activityReviews($activityId)
    {
        $activity = Activity::findOrFail($activityId);

        $reviews = $activity->reviews()
            ->with('volunteer:id,nom,prenom')
            ->latest()
            ->paginate(10);

        return response()->json([
            'message' => 'Évaluations récupérées avec succès.',
            'moyenne' => round($activity->reviews()->avg('note') ?? 0, 2),
            'nombre_evaluations' => $activity->reviews()->count(),
            'reviews' => $reviews,
        ]);
    }

    // Consulter les évaluations du bénévole connecté
    public function myReviews(Request $request)
    {
        $user = $request->user();

        if ($user->role !== 'volunteer') {
            return response()->json([
                'message' => 'Accès réservé aux bénévoles.'
            ], 403);
        }

        $reviews = Review::where('volunteer_id', $user->id)
            ->with('activity:id,titre,image')
            ->latest()
            ->paginate(10);

        return response()->json([
            'message' => 'Vos évaluations récupérées avec succès.',
            'reviews' => $reviews,
        ]);
    }

    // Modifier sa propre évaluation
    public function update(Request $request, $id)
    {
        $user = $request->user();

        if ($user->role !== 'volunteer') {
            return response()->json([
                'message' => 'Accès réservé aux bénévoles.'
            ], 403);
        }

        $review = Review::where('volunteer_id', $user->id)
            ->findOrFail($id);

        $data = $request->validate([
            'note' => 'sometimes|required|integer|min:1|max:5',
            'commentaire' => 'sometimes|nullable|string|max:2000',
        ]);

        $review->update($data);

        return response()->json([
            'message' => 'Évaluation modifiée avec succès.',
            'review' => $review,
        ]);
    }

    // Supprimer sa propre évaluation
    public function destroy(Request $request, $id)
    {
        $user = $request->user();

        if ($user->role !== 'volunteer') {
            return response()->json([
                'message' => 'Accès réservé aux bénévoles.'
            ], 403);
        }

        $review = Review::where('volunteer_id', $user->id)
            ->findOrFail($id);

        $review->delete();

        return response()->json([
            'message' => 'Évaluation supprimée avec succès.'
        ]);
    }

    // Consulter les évaluations des activités de l'association
    public function associationReviews(Request $request)
    {
        $user = $request->user();

        if ($user->role !== 'association') {
            return response()->json([
                'message' => 'Accès réservé aux associations.'
            ], 403);
        }

        $associationIds = $user->associationMembers()
            ->whereIn('role', ['owner', 'manager'])
            ->pluck('association_id');

        if ($associationIds->isEmpty()) {
            return response()->json([
                'message' => 'Aucune association associée à ce compte.'
            ], 403);
        }

        $reviews = Review::whereHas('activity', function ($query) use ($associationIds) {
                $query->whereIn('association_id', $associationIds);
            })
            ->with([
                'volunteer:id,nom,prenom',
                'activity:id,titre,association_id',
            ])
            ->latest()
            ->paginate(10);

        return response()->json([
            'message' => 'Évaluations de vos activités récupérées avec succès.',
            'reviews' => $reviews,
        ]);
    }
}