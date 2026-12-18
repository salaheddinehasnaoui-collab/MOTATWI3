<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use App\Models\Association;
use App\Models\AssociationMember;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\Rules\Password;
use Illuminate\Support\Facades\Storage;

class AssociationController extends Controller
{
    public function register(Request $request)
    {
        $validated = $request->validate([
            'nom' => 'required|string|max:255',
            'description' => 'nullable|string',
            'email' => 'required|email|max:255|unique:users,email',
            'telephone' => 'nullable|string|max:20',
            'adresse' => 'required|string|max:255',
            'city_id' => 'required|exists:cities,id',

            'prenom_responsable' => 'required|string|max:255',
            'nom_responsable' => 'required|string|max:255',

            'password' => [
                'required',
                'confirmed',
                Password::min(8),
            ],
        ]);

        $result = DB::transaction(function () use ($validated) {

            // Création du compte utilisateur
            $user = User::create([
                'nom' => $validated['nom_responsable'],
                'prenom' => $validated['prenom_responsable'],
                'email' => $validated['email'],
                'telephone' => $validated['telephone'] ?? null,
                'password' => Hash::make($validated['password']),
                'role' => 'association',
                'langue' => 'fr',
                'is_active' => true,
            ]);

            // Création de l'association
            $association = Association::create([
                'nom' => $validated['nom'],
                'description' => $validated['description'] ?? null,
                'email' => $validated['email'],
                'telephone' => $validated['telephone'] ?? null,
                'adresse' => $validated['adresse'],
                'city_id' => $validated['city_id'],
                'statut_verification' => 'pending',
            ]);

            // Ajouter le responsable comme owner
            AssociationMember::create([
                'association_id' => $association->id,
                'user_id' => $user->id,
                'role' => 'owner',
            ]);

            // Création du token
            $token = $user->createToken('motatwi3')->plainTextToken;

            return [
                'user' => $user,
                'association' => $association,
                'token' => $token,
            ];
        });

        return response()->json([
            'message' => 'Inscription de l’association réussie. En attente de vérification.',
            'user' => $result['user'],
            'association' => $result['association'],
            'token' => $result['token'],
        ], 201);
    }
    public function show(Request $request)
{
    $user = $request->user();

    if ($user->role !== 'association') {
        return response()->json([
            'message' => 'Accès réservé aux associations.'
        ], 403);
    }

    $memberships = $user->associationMembers()
        ->with('association.city')
        ->get();

    return response()->json([
        'user' => $user,
        'associations' => $memberships,
    ]);
}
public function update(Request $request)
{
    $user = $request->user();

    if ($user->role !== 'association') {
        return response()->json([
            'message' => 'Accès réservé aux associations.'
        ], 403);
    }

    $membership = $user->associationMembers()
        ->where('role', 'owner')
        ->first();

    if (!$membership) {
        return response()->json([
            'message' => 'Association introuvable.'
        ], 404);
    }

    $validated = $request->validate([
        'nom' => 'sometimes|required|string|max:255',
        'description' => 'nullable|string',
        'telephone' => 'nullable|string|max:20',
        'adresse' => 'sometimes|required|string|max:255',
        'city_id' => 'sometimes|required|exists:cities,id',
    ]);

    $membership->association->update($validated);

    return response()->json([
        'message' => 'Informations mises à jour avec succès.',
        'association' => $membership->association->fresh()->load('city'),
    ]);
}
public function uploadDocuments(Request $request)
{
    $user = $request->user();

    if ($user->role !== 'association') {
        return response()->json([
            'message' => 'Accès réservé aux associations.'
        ], 403);
    }

    $membership = $user->associationMembers()
        ->where('role', 'owner')
        ->first();

    if (!$membership) {
        return response()->json([
            'message' => 'Association introuvable.'
        ], 404);
    }

    $validated = $request->validate([
        'logo' => 'sometimes|image|mimes:jpg,jpeg,png,webp|max:2048',
        'document_verification' => 'sometimes|file|mimes:pdf,jpg,jpeg,png|max:10240',
    ]);

    $association = $membership->association;

    if ($request->hasFile('logo')) {
        if ($association->logo) {
            Storage::disk('public')->delete($association->logo);
        }

        $validated['logo'] = $request->file('logo')
            ->store('associations/logos', 'public');
    }

    if ($request->hasFile('document_verification')) {
        if ($association->document_verification) {
            Storage::disk('local')->delete(
                $association->document_verification
            );
        }

        $validated['document_verification'] =
            $request->file('document_verification')
                ->store('association-documents', 'local');

        $validated['statut_verification'] = 'pending';
    }

    $association->update($validated);

    return response()->json([
        'message' => 'Documents téléchargés avec succès.',
        'association' => $association->fresh(),
    ]);
}
public function downloadVerificationDocument(Request $request)
{
    $user = $request->user();

    if ($user->role === 'admin') {
        $association = \App\Models\Association::findOrFail(
            $request->query('association_id')
        );
    } else {
        if ($user->role !== 'association') {
            return response()->json([
                'message' => 'Accès non autorisé.'
            ], 403);
        }

        $membership = $user->associationMembers()
            ->whereIn('role', ['owner', 'manager'])
            ->first();

        if (!$membership) {
            return response()->json([
                'message' => 'Association introuvable.'
            ], 404);
        }

        $association = $membership->association;
    }

    if (!$association->document_verification) {
        return response()->json([
            'message' => 'Aucun document disponible.'
        ], 404);
    }

    $path = $association->document_verification;

    if (!\Illuminate\Support\Facades\Storage::disk('local')->exists($path)) {
        return response()->json([
            'message' => 'Document introuvable.'
        ], 404);
    }

    return \Illuminate\Support\Facades\Storage::disk('local')
        ->download($path);
}
public function addMember(Request $request)
{
    $user = $request->user();

    if ($user->role !== 'association') {
        return response()->json([
            'message' => 'Accès réservé aux associations.'
        ], 403);
    }

    $membership = $user->associationMembers()
        ->where('role', 'owner')
        ->first();

    if (!$membership) {
        return response()->json([
            'message' => 'Seul le propriétaire peut ajouter un membre.'
        ], 403);
    }

    $validated = $request->validate([
        'nom' => 'required|string|max:255',
        'prenom' => 'required|string|max:255',
        'email' => 'required|email|unique:users,email',
        'telephone' => 'nullable|string|max:20',
        'password' => 'required|string|min:8|confirmed',
    ]);

    $result = DB::transaction(function () use ($validated, $membership) {

        $newUser = User::create([
            'nom' => $validated['nom'],
            'prenom' => $validated['prenom'],
            'email' => $validated['email'],
            'telephone' => $validated['telephone'] ?? null,
            'password' => Hash::make($validated['password']),
            'role' => 'association',
            'langue' => 'fr',
            'is_active' => true,
        ]);

        AssociationMember::create([
            'association_id' => $membership->association_id,
            'user_id' => $newUser->id,
            'role' => 'manager',
        ]);

        return $newUser;
    });

    return response()->json([
        'message' => 'Manager ajouté avec succès.',
        'member' => $result,
    ], 201);
}
public function members(Request $request)
{
    $user = $request->user();

    if ($user->role !== 'association') {
        return response()->json([
            'message' => 'Accès réservé aux associations.'
        ], 403);
    }

    $membership = $user->associationMembers()
        ->where('role', 'owner')
        ->first();

    if (!$membership) {
        return response()->json([
            'message' => 'Accès réservé au propriétaire.'
        ], 403);
    }

    $members = AssociationMember::where(
        'association_id',
        $membership->association_id
    )->with('user:id,nom,prenom,email,telephone,role')
     ->get();

    return response()->json([
        'members' => $members
    ]);
}
public function removeMember(Request $request, $memberId)
{
    $user = $request->user();

    if ($user->role !== 'association') {
        return response()->json([
            'message' => 'Accès réservé aux associations.'
        ], 403);
    }

    $membership = $user->associationMembers()
        ->where('role', 'owner')
        ->first();

    if (!$membership) {
        return response()->json([
            'message' => 'Accès réservé au propriétaire.'
        ], 403);
    }

    $member = AssociationMember::where(
        'association_id',
        $membership->association_id
    )->find($memberId);

    if (!$member) {
        return response()->json([
            'message' => 'Membre introuvable.'
        ], 404);
    }

    if ($member->role === 'owner') {
        return response()->json([
            'message' => 'Impossible de supprimer le propriétaire.'
        ], 403);
    }

    $member->delete();

    return response()->json([
        'message' => 'Membre supprimé avec succès.'
    ]);
}
}