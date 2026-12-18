<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Association;
use App\Models\Conversation;
use App\Models\ConversationParticipant;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class ConversationController extends Controller
{
    // 1. Créer une conversation
    public function store(Request $request)
    {
        $user = $request->user();

        $data = $request->validate([
            'association_id' => 'required|exists:associations,id',
            'volunteer_id' => 'nullable|exists:users,id',
        ]);

        $association = Association::findOrFail($data['association_id']);

        if ($association->statut_verification !== 'verified') {
            return response()->json([
                'message' => 'Cette association n’est pas vérifiée.',
            ], 403);
        }

        if ($user->role === 'volunteer') {

            $target = $association->members()
                ->where('role', 'owner')
                ->first();

            if (!$target) {
                return response()->json([
                    'message' => 'Aucun responsable trouvé pour cette association.',
                ], 404);
            }

            $targetUserId = $target->user_id;

        } elseif ($user->role === 'association') {

            if (empty($data['volunteer_id'])) {
                return response()->json([
                    'message' => 'Le volunteer_id est obligatoire.',
                ], 422);
            }

            $membership = $user->associationMembers()
                ->where('association_id', $association->id)
                ->first();

            if (!$membership) {
                return response()->json([
                    'message' => 'Accès non autorisé à cette association.',
                ], 403);
            }

            $volunteer = \App\Models\User::where(
                'id',
                $data['volunteer_id']
            )->where('role', 'volunteer')->first();

            if (!$volunteer) {
                return response()->json([
                    'message' => 'Bénévole introuvable.',
                ], 404);
            }

            $targetUserId = $volunteer->id;

        } else {
            return response()->json([
                'message' => 'Accès réservé aux bénévoles et associations.',
            ], 403);
        }

        if ($user->id === $targetUserId) {
            return response()->json([
                'message' => 'Conversation invalide.',
            ], 422);
        }

        // Vérifier si la conversation existe déjà
        $existing = Conversation::whereHas('participants', function ($q) use ($user) {
            $q->where('user_id', $user->id);
        })
        ->whereHas('participants', function ($q) use ($targetUserId) {
            $q->where('user_id', $targetUserId);
        })
        ->withCount('participants')
        ->get()
        ->first(function ($conversation) {
            return $conversation->participants_count === 2;
        });

        if ($existing) {
            return response()->json([
                'message' => 'Conversation déjà existante.',
                'conversation' => $existing->load('participants.user:id,nom,prenom,photo,role'),
            ]);
        }

        $conversation = DB::transaction(function () use ($user, $targetUserId) {

            $conversation = Conversation::create();

            ConversationParticipant::create([
                'conversation_id' => $conversation->id,
                'user_id' => $user->id,
                'joined_at' => now(),
            ]);

            ConversationParticipant::create([
                'conversation_id' => $conversation->id,
                'user_id' => $targetUserId,
                'joined_at' => now(),
            ]);

            return $conversation;
        });

        return response()->json([
            'message' => 'Conversation créée avec succès.',
            'conversation' => $conversation->load('participants.user:id,nom,prenom,photo,role'),
        ], 201);
    }

    // 2. Mes conversations
    public function index(Request $request)
    {
        $conversations = Conversation::whereHas(
            'participants',
            function ($q) use ($request) {
                $q->where('user_id', $request->user()->id);
            }
        )
        ->with([
            'participants.user:id,nom,prenom,photo,role',
            'messages' => function ($q) {
                $q->latest()->limit(1);
            },
        ])
        ->latest()
        ->paginate(15);

        return response()->json([
            'message' => 'Conversations récupérées avec succès.',
            'conversations' => $conversations,
        ]);
    }

    // 3. Détails d'une conversation
    public function show(Request $request, $id)
    {
        $conversation = Conversation::whereHas(
            'participants',
            function ($q) use ($request) {
                $q->where('user_id', $request->user()->id);
            }
        )
        ->with('participants.user:id,nom,prenom,photo,role')
        ->findOrFail($id);

        return response()->json([
            'message' => 'Conversation récupérée avec succès.',
            'conversation' => $conversation,
        ]);
    }
}