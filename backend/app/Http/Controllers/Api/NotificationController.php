<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Notification;
use Illuminate\Http\Request;

class NotificationController extends Controller
{
    // Consulter les notifications
    public function index(Request $request)
    {
        $notifications = Notification::where('user_id', $request->user()->id)
            ->latest()
            ->paginate(15);

        return response()->json([
            'message' => 'Notifications récupérées avec succès.',
            'notifications' => $notifications,
        ]);
    }

    // Nombre de notifications non lues
    public function unreadCount(Request $request)
    {
        $count = Notification::where('user_id', $request->user()->id)
            ->where('lu', false)
            ->count();

        return response()->json([
            'message' => 'Nombre de notifications non lues récupéré.',
            'non_lues' => $count,
        ]);
    }

    // Marquer une notification comme lue
    public function markAsRead(Request $request, $id)
    {
        $notification = Notification::where('user_id', $request->user()->id)
            ->findOrFail($id);

        $notification->update([
            'lu' => true,
        ]);

        return response()->json([
            'message' => 'Notification marquée comme lue.',
            'notification' => $notification,
        ]);
    }

    // Marquer toutes les notifications comme lues
    public function markAllAsRead(Request $request)
    {
        Notification::where('user_id', $request->user()->id)
            ->where('lu', false)
            ->update([
                'lu' => true,
            ]);

        return response()->json([
            'message' => 'Toutes les notifications sont marquées comme lues.',
        ]);
    }

    // Supprimer une notification
    public function destroy(Request $request, $id)
    {
        $notification = Notification::where('user_id', $request->user()->id)
            ->findOrFail($id);

        $notification->delete();

        return response()->json([
            'message' => 'Notification supprimée avec succès.',
        ]);
    }
}
