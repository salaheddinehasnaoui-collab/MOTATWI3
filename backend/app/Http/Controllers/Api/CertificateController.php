<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Attendance;
use App\Models\Certificate;
use Barryvdh\DomPDF\Facade\Pdf;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;

class CertificateController extends Controller
{
    // 1. L'association émet un certificat
    public function issue(Request $request, $attendanceId)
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

        $attendance = Attendance::whereKey($attendanceId)
            ->whereHas('application.activity', function ($query) use ($membership) {
                $query->where('association_id', $membership->association_id);
            })
            ->with([
                'application.volunteer',
                'application.activity.association'
            ])
            ->firstOrFail();

        if ($attendance->statut !== 'validated') {
            return response()->json([
                'message' => 'Le présence doit être validée avant l’émission du certificat.'
            ], 422);
        }

        if ((float) $attendance->heures_validees <= 0) {
            return response()->json([
                'message' => 'Aucune heure validée pour cette présence.'
            ], 422);
        }

        $existing = Certificate::where(
            'attendance_id',
            $attendance->id
        )->first();

        if ($existing) {
            return response()->json([
                'message' => 'Un certificat existe déjà pour cette présence.',
                'certificate' => $existing->only([
                    'id',
                    'numero_certificat',
                    'date_emission',
                    'verification_token'
                ])
            ]);
        }

        $volunteer = $attendance->application->volunteer;
        $activity = $attendance->application->activity;
        $association = $activity->association;

        $numero = 'MOT-' . now()->format('Y') . '-' .
            strtoupper(Str::random(10));

        $verificationToken = (string) Str::uuid();

        $dateEmission = now();

        $pdf = Pdf::loadView('certificates.pdf', [
            'numero' => $numero,
            'dateEmission' => $dateEmission,
            'volunteer' => $volunteer,
            'activity' => $activity,
            'association' => $association,
            'heures' => $attendance->heures_validees,
            'verificationToken' => $verificationToken,
        ])->setPaper('a4', 'landscape');

        $filePath = 'certificates/' . $numero . '.pdf';

        Storage::disk('local')->put(
            $filePath,
            $pdf->output()
        );

        $certificate = Certificate::create([
            'attendance_id' => $attendance->id,
            'numero_certificat' => $numero,
            'fichier_pdf' => $filePath,
            'date_emission' => $dateEmission,
            'verification_token' => $verificationToken,
        ]);

        return response()->json([
            'message' => 'Certificat émis avec succès.',
            'certificate' => [
                'id' => $certificate->id,
                'numero_certificat' => $certificate->numero_certificat,
                'date_emission' => $certificate->date_emission,
                'verification_token' => $certificate->verification_token,
            ]
        ], 201);
    }

    // 2. Le bénévole consulte ses certificats
    public function myCertificates(Request $request)
    {
        $user = $request->user();

        if ($user->role !== 'volunteer') {
            return response()->json([
                'message' => 'Accès réservé aux bénévoles.'
            ], 403);
        }

        $certificates = Certificate::whereHas(
            'attendance.application',
            function ($query) use ($user) {
                $query->where('volunteer_id', $user->id);
            }
        )
            ->with('attendance.application.activity.association')
            ->latest()
            ->paginate(10);

        return response()->json([
            'message' => 'Certificats récupérés avec succès.',
            'certificates' => $certificates
        ]);
    }

    // 3. Le bénévole consulte un certificat précis
    public function show(Request $request, $id)
    {
        $user = $request->user();

        if ($user->role !== 'volunteer') {
            return response()->json([
                'message' => 'Accès réservé aux bénévoles.'
            ], 403);
        }

        $certificate = Certificate::whereKey($id)
            ->whereHas('attendance.application', function ($query) use ($user) {
                $query->where('volunteer_id', $user->id);
            })
            ->with('attendance.application.activity.association')
            ->firstOrFail();

        return response()->json([
            'message' => 'Détails du certificat récupérés avec succès.',
            'certificate' => $certificate
        ]);
    }

    // 4. Le bénévole télécharge son PDF
    public function download(Request $request, $id)
    {
        $user = $request->user();

        if ($user->role !== 'volunteer') {
            return response()->json([
                'message' => 'Accès réservé aux bénévoles.'
            ], 403);
        }

        $certificate = Certificate::whereKey($id)
            ->whereHas('attendance.application', function ($query) use ($user) {
                $query->where('volunteer_id', $user->id);
            })
            ->firstOrFail();

        if (!Storage::disk('local')->exists($certificate->fichier_pdf)) {
            return response()->json([
                'message' => 'Fichier PDF introuvable.'
            ], 404);
        }

        return Storage::disk('local')->download(
            $certificate->fichier_pdf,
            $certificate->numero_certificat . '.pdf'
        );
    }

    // 5. L'association consulte ses certificats émis
    public function associationCertificates(Request $request)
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

        $certificates = Certificate::whereHas(
            'attendance.application.activity',
            function ($query) use ($membership) {
                $query->where('association_id', $membership->association_id);
            }
        )
            ->with([
                'attendance.application.volunteer',
                'attendance.application.activity'
            ])
            ->latest()
            ->paginate(10);

        return response()->json([
            'message' => 'Certificats de l’association récupérés avec succès.',
            'certificates' => $certificates
        ]);
    }

    // 6. Vérification publique d'un certificat
    public function verify($token)
    {
        $certificate = Certificate::where(
            'verification_token',
            $token
        )
            ->with([
                'attendance.application.volunteer',
                'attendance.application.activity.association'
            ])
            ->first();

        if (!$certificate) {
            return response()->json([
                'valid' => false,
                'message' => 'Certificat invalide ou introuvable.'
            ], 404);
        }

        $application = $certificate->attendance->application;

        return response()->json([
            'valid' => true,
            'message' => 'Certificat authentique.',
            'certificate' => [
                'numero_certificat' => $certificate->numero_certificat,
                'date_emission' => $certificate->date_emission,
                'volunteer' => $application->volunteer->nom . ' ' .
                    $application->volunteer->prenom,
                'activity' => $application->activity->titre,
                'association' => $application->activity->association->nom,
                'heures_validees' => $certificate->attendance->heures_validees,
            ]
        ]);
    }
}
