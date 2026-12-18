<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Conversation;
use App\Models\ConversationParticipant;
use App\Models\Message;
use Illuminate\Http\Request;

class MessageController extends Controller
{
    // 1. Afficher les messages d'une conversation
    public function index(Request $request, $conversationId)
    {
        $participant = ConversationParticipant::where(
            'conversation_id',
            $conversationId
        )
        ->where('user_id', $request->user()->id)
        ->first();

        if (!$participant) {
            return response()->json([
                'message' => 'Accès non autorisé à cette conversation.',
            ], 403);
        }

        $messages = Message::where(
            'conversation_id',
            $conversationId
        )
        ->with('sender:id,nom,prenom,photo')
        ->orderBy('id')
        ->paginate(30);

        return response()->json([
            'message' => 'Messages récupérés avec succès.',
            'messages' => $messages,
        ]);
    }

    // 2. Envoyer un message
    public function store(Request $request, $conversationId)
    {
        $data = $request->validate([
            'contenu' => 'required|string|max:5000',
        ]);

        $participant = ConversationParticipant::where(
            'conversation_id',
            $conversationId
        )
        ->where('user_id', $request->user()->id)
        ->first();

        if (!$participant) {
            return response()->json([
                'message' => 'Accès non autorisé à cette conversation.',
            ], 403);
        }

        $message = Message::create([
            'conversation_id' => $conversationId,
            'sender_id' => $request->user()->id,
            'contenu' => $data['contenu'],
        ]);

        // Le message envoyé est considéré comme lu par son expéditeur
        $participant->update([
            'last_read_at' => now(),
        ]);

        return response()->json([
            'message' => 'Message envoyé avec succès.',
            'data' => $message->load('sender:id,nom,prenom,photo'),
        ], 201);
    }

    // 3. Marquer une conversation comme lue
    public function markAsRead(Request $request, $conversationId)
    {
        $participant = ConversationParticipant::where(
            'conversation_id',
            $conversationId
        )
        ->where('user_id', $request->user()->id)
        ->first();

        if (!$participant) {
            return response()->json([
                'message' => 'Accès non autorisé à cette conversation.',
            ], 403);
        }

        $participant->update([
            'last_read_at' => now(),
        ]);

        return response()->json([
            'message' => 'Conversation marquée comme lue.',
        ]);
    }
}
