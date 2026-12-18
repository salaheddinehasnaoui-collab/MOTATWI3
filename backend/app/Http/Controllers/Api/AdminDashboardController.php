<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use App\Models\Association;
use App\Models\Activity;
use App\Models\Application;
use App\Models\Attendance;
use App\Models\Report;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class AdminDashboardController extends Controller
{
    public function index(Request $request)
    {
        // Vérifier le rôle admin
        if ($request->user()->role !== 'admin') {
            return response()->json([
                'message' => 'Accès réservé à l’administrateur.',
            ], 403);
        }

        // 1. Statistiques des utilisateurs
        $users = [
            'total' => User::count(),
            'volunteers' => User::where('role', 'volunteer')->count(),
            'associations' => User::where('role', 'association')->count(),
            'admins' => User::where('role', 'admin')->count(),
            'active' => User::where('is_active', true)->count(),
            'inactive' => User::where('is_active', false)->count(),
        ];

        // 2. Statistiques des associations
        $associations = [
            'total' => Association::count(),
            'pending' => Association::where('statut_verification', 'pending')->count(),
            'verified' => Association::where('statut_verification', 'verified')->count(),
            'rejected' => Association::where('statut_verification', 'rejected')->count(),
        ];

        // 3. Statistiques des activités
        $activities = [
            'total' => Activity::count(),
            'draft' => Activity::where('statut', 'draft')->count(),
            'published' => Activity::where('statut', 'published')->count(),
            'full' => Activity::where('statut', 'full')->count(),
            'completed' => Activity::where('statut', 'completed')->count(),
            'cancelled' => Activity::where('statut', 'cancelled')->count(),
        ];

        // 4. Statistiques des candidatures
        $applications = [
            'total' => Application::count(),
            'pending' => Application::where('statut', 'pending')->count(),
            'accepted' => Application::where('statut', 'accepted')->count(),
            'rejected' => Application::where('statut', 'rejected')->count(),
            'cancelled' => Application::where('statut', 'cancelled')->count(),
        ];

        // 5. Statistiques des présences et heures
        $attendances = [
            'total' => Attendance::count(),
            'validated' => Attendance::where('statut', 'validated')->count(),
            'pending_validation' => Attendance::where('statut', 'pending_validation')->count(),
            'present' => Attendance::where('statut', 'present')->count(),
            'absent' => Attendance::where('statut', 'absent')->count(),
            'total_validated_hours' => (float) Attendance::where(
                'statut',
                'validated'
            )->sum('heures_validees'),
        ];

        // 6. Statistiques des signalements
        $reports = [
            'total' => Report::count(),
            'pending' => Report::where('statut', 'pending')->count(),
            'reviewed' => Report::where('statut', 'reviewed')->count(),
            'resolved' => Report::where('statut', 'resolved')->count(),
            'rejected' => Report::where('statut', 'rejected')->count(),
        ];

        // 7. Dernières activités
        $latestActivities = Activity::with([
            'association:id,nom',
            'city:id,nom_fr',
        ])
        ->latest()
        ->limit(5)
        ->get();

        // 8. Derniers signalements
        $latestReports = Report::with([
            'reporter:id,nom,prenom',
            'activity:id,titre',
            'association:id,nom',
        ])
        ->latest()
        ->limit(5)
        ->get();

        // 9. Inscriptions des 7 derniers jours
        $registrations = User::select(
            DB::raw('DATE(created_at) as date'),
            DB::raw('COUNT(*) as total')
        )
        ->where('created_at', '>=', now()->subDays(6)->startOfDay())
        ->groupBy(DB::raw('DATE(created_at)'))
        ->orderBy('date')
        ->get();

        return response()->json([
            'message' => 'Statistiques du tableau de bord récupérées avec succès.',
            'dashboard' => [
                'users' => $users,
                'associations' => $associations,
                'activities' => $activities,
                'applications' => $applications,
                'attendances' => $attendances,
                'reports' => $reports,
                'latest_activities' => $latestActivities,
                'latest_reports' => $latestReports,
                'registrations_last_7_days' => $registrations,
            ],
        ]);
    }
}
