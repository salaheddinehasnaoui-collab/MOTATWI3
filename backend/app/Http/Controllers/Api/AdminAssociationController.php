<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Association;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use Illuminate\Validation\Rule;

class AdminAssociationController extends Controller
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

    // 1. Liste des associations
    public function index(Request $request)
    {
        if ($response = $this->checkAdmin($request)) {
            return $response;
        }

        $associations = Association::with([
            'city:id,nom_fr'
        ])
            ->latest()
            ->paginate(15);

        return response()->json([
            'message' => 'Associations récupérées avec succès.',
            'associations' => $associations,
        ]);
    }

    // 2. Détails d'une association
    public function show(Request $request, $id)
    {
        if ($response = $this->checkAdmin($request)) {
            return $response;
        }

        $association = Association::with([
            'city:id,nom_fr',
            'members.user:id,nom,prenom,email,telephone,role',
        ])->findOrFail($id);

        $documentExists = $association->document_verification
            && Storage::disk('local')->exists(
                $association->document_verification
            );

        $associationData = $association->toArray();

        // URL sécurisée : seul un administrateur connecté
        // pourra accéder au document.
        $associationData['document_verification_url'] =
            $documentExists
                ? url(
                    '/api/admin/associations/' .
                    $association->id .
                    '/document'
                )
                : null;

        $associationData['has_verification_document'] =
            (bool) $documentExists;

        return response()->json([
            'message' => 'Détails de l’association récupérés avec succès.',
            'association' => $associationData,
        ]);
    }

    // 3. Afficher le document de vérification
    public function downloadVerificationDocument(
        Request $request,
        $id
    ) {
        if ($response = $this->checkAdmin($request)) {
            return $response;
        }

        $association = Association::findOrFail($id);

        $documentPath = $association->document_verification;

        if (
            !$documentPath ||
            !Storage::disk('local')->exists($documentPath)
        ) {
            return response()->json([
                'message' => 'Le document de vérification est introuvable.'
            ], 404);
        }

        $fullPath = Storage::disk('local')->path($documentPath);

        $mimeType = Storage::disk('local')->mimeType($documentPath)
            ?? 'application/octet-stream';

        return response()->file($fullPath, [
            'Content-Type' => $mimeType,
            'Content-Disposition' => 'inline; filename="' .
                basename($documentPath) . '"',
        ]);
    }

    // 4. Vérifier ou refuser une association
    public function updateVerificationStatus(Request $request, $id)
    {
        if ($response = $this->checkAdmin($request)) {
            return $response;
        }

        $request->validate([
            'statut_verification' => [
                'required',
                Rule::in(['verified', 'rejected']),
            ],
        ]);

        $association = Association::findOrFail($id);

        if ($request->statut_verification === 'verified') {
            if (
                !$association->document_verification ||
                !Storage::disk('local')->exists(
                    $association->document_verification
                )
            ) {
                return response()->json([
                    'message' => 'Le document de vérification est introuvable.'
                ], 422);
            }
        }

        $association->statut_verification =
            $request->statut_verification;

        $association->save();

        // Publier les activités en brouillon après vérification
        if ($association->statut_verification === 'verified') {
            $association->activities()
                ->where('statut', 'draft')
                ->where('date_limite', '>', now())
                ->where('date_debut', '>', now())
                ->update(['statut' => 'published']);
        }

        return response()->json([
            'message' => $association->statut_verification === 'verified'
                ? 'Association vérifiée avec succès.'
                : 'Association refusée avec succès.',
            'association' => [
                'id' => $association->id,
                'nom' => $association->nom,
                'statut_verification' =>
                    $association->statut_verification,
            ],
        ]);
    }
}
