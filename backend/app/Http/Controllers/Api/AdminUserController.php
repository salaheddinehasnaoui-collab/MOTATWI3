<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\Request;

class AdminUserController extends Controller
{
    // Vérifier que l'utilisateur est admin
    private function checkAdmin(Request $request)
    {
        if ($request->user()->role !== 'admin') {
            return response()->json([
                'message' => 'Accès réservé à l’administrateur.'
            ], 403);
        }

        return null;
    }

    // 1. Liste de tous les utilisateurs
    public function index(Request $request)
    {
        if ($response = $this->checkAdmin($request)) {
            return $response;
        }

        $users = User::select(
            'id',
            'nom',
            'prenom',
            'email',
            'telephone',
            'role',
            'langue',
            'photo',
            'is_active',
            'created_at'
        )
        ->latest()
        ->paginate(15);

        return response()->json([
            'message' => 'Utilisateurs récupérés avec succès.',
            'users' => $users,
        ]);
    }

    // 2. Détails d'un utilisateur
    public function show(Request $request, $id)
    {
        if ($response = $this->checkAdmin($request)) {
            return $response;
        }

        $user = User::select(
            'id',
            'nom',
            'prenom',
            'email',
            'telephone',
            'role',
            'langue',
            'photo',
            'is_active',
            'created_at'
        )->findOrFail($id);

        return response()->json([
            'message' => 'Utilisateur récupéré avec succès.',
            'user' => $user,
        ]);
    }

    // 3. Activer ou désactiver un utilisateur
    public function toggleStatus(Request $request, $id)
    {
        if ($response = $this->checkAdmin($request)) {
            return $response;
        }

        $user = User::findOrFail($id);

        if ($user->role === 'admin') {
            return response()->json([
                'message' => 'Impossible de modifier le statut d’un administrateur.'
            ], 403);
        }

        $user->is_active = !$user->is_active;
        $user->save();

        if (!$user->is_active) {
            $user->tokens()->delete();
        }

        return response()->json([
            'message' => $user->is_active
                ? 'Compte activé avec succès.'
                : 'Compte désactivé avec succès.',
            'user_id' => $user->id,
            'is_active' => $user->is_active,
        ]);
    }
}
