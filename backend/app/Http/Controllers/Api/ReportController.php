<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Report;
use App\Models\Activity;
use App\Models\Association;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class ReportController extends Controller
{
    // 1. Créer un signalement
    public function store(Request $request)
    {
        $data = $request->validate([
            'activity_id' => 'nullable|exists:activities,id',
            'association_id' => 'nullable|exists:associations,id',
            'motif' => 'required|string|max:255',
            'description' => 'nullable|string|max:5000',
        ]);

        // Un signalement doit concerner une activité OU une association
        if (
            empty($data['activity_id']) ===
            empty($data['association_id'])
        ) {
            return response()->json([
                'message' => 'Vous devez choisir une activité ou une association, mais pas les deux.',
            ], 422);
        }

        if (!empty($data['activity_id'])) {
            $activity = Activity::findOrFail($data['activity_id']);

            if ($activity->statut === 'cancelled') {
                return response()->json([
                    'message' => 'Impossible de signaler cette activité.',
                ], 422);
            }
        }

        $report = Report::create([
            'reporter_id' => $request->user()->id,
            'activity_id' => $data['activity_id'] ?? null,
            'association_id' => $data['association_id'] ?? null,
            'motif' => $data['motif'],
            'description' => $data['description'] ?? null,
            'statut' => 'pending',
        ]);

        return response()->json([
            'message' => 'Signalement envoyé avec succès.',
            'report' => $report,
        ], 201);
    }

    // 2. Mes signalements
    public function myReports(Request $request)
    {
        $reports = Report::where(
            'reporter_id',
            $request->user()->id
        )
        ->with([
            'activity:id,titre',
            'association:id,nom',
        ])
        ->latest()
        ->paginate(15);

        return response()->json([
            'message' => 'Mes signalements récupérés avec succès.',
            'reports' => $reports,
        ]);
    }

    // 3. Détails de mon signalement
    public function showMyReport(Request $request, $id)
    {
        $report = Report::where(
            'reporter_id',
            $request->user()->id
        )
        ->with([
            'activity:id,titre',
            'association:id,nom',
        ])
        ->findOrFail($id);

        return response()->json([
            'message' => 'Signalement récupéré avec succès.',
            'report' => $report,
        ]);
    }

    // 4. Admin : tous les signalements
    public function index(Request $request)
    {
        if ($request->user()->role !== 'admin') {
            return response()->json([
                'message' => 'Accès réservé à l’administrateur.',
            ], 403);
        }

        $reports = Report::with([
            'reporter:id,nom,prenom',
            'activity:id,titre',
            'association:id,nom',
        ])
        ->latest()
        ->paginate(15);

        return response()->json([
            'message' => 'Tous les signalements récupérés avec succès.',
            'reports' => $reports,
        ]);
    }

    // 5. Admin : détails d'un signalement
    public function show(Request $request, $id)
    {
        if ($request->user()->role !== 'admin') {
            return response()->json([
                'message' => 'Accès réservé à l’administrateur.',
            ], 403);
        }

        $report = Report::with([
            'reporter:id,nom,prenom,email',
            'activity:id,titre',
            'association:id,nom',
        ])->findOrFail($id);

        return response()->json([
            'message' => 'Détails du signalement récupérés avec succès.',
            'report' => $report,
        ]);
    }

    // 6. Admin : modifier le statut
    public function updateStatus(Request $request, $id)
    {
        if ($request->user()->role !== 'admin') {
            return response()->json([
                'message' => 'Accès réservé à l’administrateur.',
            ], 403);
        }

        $data = $request->validate([
            'statut' => [
                'required',
                Rule::in([
                    'reviewed',
                    'resolved',
                    'rejected',
                ]),
            ],
        ]);

        $report = Report::findOrFail($id);

        $report->update([
            'statut' => $data['statut'],
        ]);

        return response()->json([
            'message' => 'Statut du signalement modifié avec succès.',
            'report' => $report,
        ]);
    }
}
