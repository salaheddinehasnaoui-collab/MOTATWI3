<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Application;
use App\Models\Attendance;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class AttendanceController extends Controller
{
    // 1. Le volontaire génère son QR Code
    public function generateQr(Request $request, $applicationId)
    {
        $user = $request->user();

        if ($user->role !== 'volunteer') {
            return response()->json([
                'message' => 'Accès réservé aux bénévoles.'
            ], 403);
        }

        $application = Application::where('volunteer_id', $user->id)
            ->with('activity')
            ->findOrFail($applicationId);

        if ($application->statut !== 'accepted') {
            return response()->json([
                'message' => 'Votre candidature doit être acceptée.'
            ], 422);
        }

        $attendance = Attendance::firstOrCreate(
            ['application_id' => $application->id],
            [
                'qr_token' => Str::random(64),
                'statut' => 'pending_validation',
                'heures_validees' => 0,
            ]
        );

        return response()->json([
            'message' => 'QR Code généré avec succès.',
            'attendance' => [
                'id' => $attendance->id,
                'qr_token' => $attendance->qr_token,
                'statut' => $attendance->statut,
                'activity' => $application->activity->titre,
            ]
        ], 201);
    }

    // 2. Le volontaire consulte son QR Code
    public function showQr(Request $request, $applicationId)
    {
        $user = $request->user();

        if ($user->role !== 'volunteer') {
            return response()->json([
                'message' => 'Accès réservé aux bénévoles.'
            ], 403);
        }

        $application = Application::where('volunteer_id', $user->id)
            ->findOrFail($applicationId);

        $attendance = Attendance::where(
            'application_id',
            $application->id
        )->firstOrFail();

        return response()->json([
            'message' => 'QR Code récupéré avec succès.',
            'attendance' => [
                'id' => $attendance->id,
                'qr_token' => $attendance->qr_token,
                'statut' => $attendance->statut,
            ]
        ]);
    }

    // 3. L'association scanne le QR Code et enregistre l'arrivée
    public function scanQr(Request $request)
    {
        $user = $request->user();

        if ($user->role !== 'association') {
            return response()->json([
                'message' => 'Accès réservé aux associations.'
            ], 403);
        }

        $validated = $request->validate([
            'qr_token' => 'required|string',
        ]);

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
            $validated,
            $user
        ) {
            $attendance = Attendance::where(
                'qr_token',
                $validated['qr_token']
            )
                ->whereHas('application.activity', function ($query) use ($membership) {
                    $query->where(
                        'association_id',
                        $membership->association_id
                    );
                })
                ->lockForUpdate()
                ->first();

            if (!$attendance) {
                return response()->json([
                    'message' => 'QR Code invalide ou non autorisé.'
                ], 404);
            }

            $attendance = Attendance::with('application.activity')
                ->findOrFail($attendance->id);

            $activity = $attendance->application->activity;

            if ($activity->statut === 'cancelled') {
                return response()->json([
                    'message' => 'Cette activité est annulée.'
                ], 422);
            }

            if (now()->lt($activity->date_debut)) {
                return response()->json([
                    'message' => 'L’activité n’a pas encore commencé.'
                ], 422);
            }

            if (now()->gt($activity->date_fin)) {
                return response()->json([
                    'message' => 'L’activité est déjà terminée.'
                ], 422);
            }

            if ($attendance->heure_arrivee !== null) {
                return response()->json([
                    'message' => 'L’arrivée a déjà été enregistrée.'
                ], 409);
            }

            $attendance->update([
                'heure_arrivee' => now(),
                'statut' => 'present',
            ]);

            return response()->json([
                'message' => 'Présence enregistrée avec succès.',
                'attendance' => $attendance->fresh()
            ]);
        });
    }

    // 4. L'association enregistre le départ
    public function departure(Request $request, $id)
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

        return DB::transaction(function () use ($membership, $id) {

            $attendance = Attendance::whereKey($id)
                ->whereHas('application.activity', function ($query) use ($membership) {
                    $query->where(
                        'association_id',
                        $membership->association_id
                    );
                })
                ->lockForUpdate()
                ->firstOrFail();

            if (!$attendance->heure_arrivee) {
                return response()->json([
                    'message' => 'L’arrivée doit être enregistrée avant le départ.'
                ], 422);
            }

            if ($attendance->heure_depart) {
                return response()->json([
                    'message' => 'Le départ a déjà été enregistré.'
                ], 409);
            }

            if ($attendance->statut !== 'present') {
                return response()->json([
                    'message' => 'Le statut de présence est invalide.'
                ], 422);
            }

            $attendance->update([
                'heure_depart' => now(),
                'statut' => 'pending_validation',
            ]);

            return response()->json([
                'message' => 'Départ enregistré. En attente de validation.',
                'attendance' => $attendance->fresh()
            ]);
        });
    }

    // 5. L'association valide les heures
    public function validateHours(Request $request, $id)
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

        $validated = $request->validate([
            'heures_validees' => 'required|numeric|min:0.01|max:999.99',
        ]);

        return DB::transaction(function () use (
            $membership,
            $id,
            $validated,
            $user
        ) {
            $attendance = Attendance::whereKey($id)
                ->whereHas('application.activity', function ($query) use ($membership) {
                    $query->where(
                        'association_id',
                        $membership->association_id
                    );
                })
                ->lockForUpdate()
                ->firstOrFail();

            if (
                !$attendance->heure_arrivee ||
                !$attendance->heure_depart
            ) {
                return response()->json([
                    'message' => 'L’arrivée et le départ doivent être enregistrés.'
                ], 422);
            }

            if ($attendance->statut !== 'pending_validation') {
                return response()->json([
                    'message' => 'Cette présence ne peut pas être validée.'
                ], 422);
            }

            $minutes = $attendance->heure_arrivee
                ->diffInMinutes($attendance->heure_depart);

            $maximumHours = round($minutes / 60, 2);

            if ($maximumHours <= 0) {
                return response()->json([
                    'message' => 'La durée de présence est invalide.'
                ], 422);
            }

            if ($validated['heures_validees'] > $maximumHours) {
                return response()->json([
                    'message' => 'Les heures validées dépassent la durée réelle.',
                    'heures_maximum' => $maximumHours
                ], 422);
            }

            $attendance->update([
                'heures_validees' => $validated['heures_validees'],
                'statut' => 'validated',
                'validated_by' => $user->id,
            ]);

            return response()->json([
                'message' => 'Heures validées avec succès.',
                'attendance' => $attendance->fresh()
            ]);
        });
    }

    // 6. Le volontaire consulte son historique de présence
    public function history(Request $request)
    {
        $user = $request->user();

        if ($user->role !== 'volunteer') {
            return response()->json([
                'message' => 'Accès réservé aux bénévoles.'
            ], 403);
        }

        $attendances = Attendance::whereHas(
            'application',
            function ($query) use ($user) {
                $query->where('volunteer_id', $user->id);
            }
        )
            ->with('application.activity.association')
            ->latest()
            ->paginate(10);

        $attendances->getCollection()->each(function ($attendance) {
            $attendance->makeHidden('qr_token');
        });

        return response()->json([
            'message' => 'Historique de présence récupéré avec succès.',
            'attendances' => $attendances
        ]);
    }
}
