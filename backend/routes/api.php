<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\VolunteerProfileController;
use App\Http\Controllers\Api\VolunteerSkillController;
use App\Http\Controllers\Api\AssociationController;
use App\Http\Controllers\Api\ActivityController;
use App\Http\Controllers\Api\ApplicationController;
use App\Http\Controllers\Api\AttendanceController;
use App\Http\Controllers\Api\CertificateController;
use App\Http\Controllers\Api\ReviewController;
use App\Http\Controllers\Api\FavoriteController;
use App\Http\Controllers\Api\NotificationController;
use App\Http\Controllers\Api\ConversationController;
use App\Http\Controllers\Api\MessageController;
use App\Http\Controllers\Api\ReportController;
use App\Http\Controllers\Api\AdminDashboardController;
use App\Http\Controllers\Api\AdminUserController;
use App\Http\Controllers\Api\AdminAssociationController;
use App\Http\Controllers\Api\AdminActivityController;
use App\Http\Controllers\Api\AdminCategoryController;
use App\Http\Controllers\Api\AdminCityController;
use App\Http\Controllers\Api\AdminSkillController;

// Routes publiques
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);
Route::post('/association/register', [AssociationController::class, 'register']);
Route::get(
    '/certificates/verify/{token}',
    [CertificateController::class, 'verify']
);
Route::get('/activities/{activityId}/reviews', [ReviewController::class, 'activityReviews']);
Route::get('/cities', [AdminCityController::class, 'publicIndex']);

// Routes protégées
Route::middleware('auth:sanctum')->group(function () {

    Route::post('/logout', [AuthController::class, 'logout']);

    Route::get('/profile', [AuthController::class, 'profile']);

    Route::prefix('volunteer')->group(function () {
        Route::get('/skills', [VolunteerSkillController::class, 'index']);
        Route::put('/skills', [VolunteerSkillController::class, 'update']);
        Route::get('/profile', [VolunteerProfileController::class, 'show']);
        Route::put('/profile', [VolunteerProfileController::class, 'update']);
    });
    Route::get('/association/profile', [AssociationController::class, 'show']);
    Route::put('/association/profile', [AssociationController::class, 'update']);
    Route::post(
    '/association/documents',
    [AssociationController::class, 'uploadDocuments']
    );
    Route::get(
    '/association/documents/verification',
    [AssociationController::class, 'downloadVerificationDocument']
);
Route::post(
    '/association/members',
    [AssociationController::class, 'addMember']
);
Route::get(
    '/association/members',
    [AssociationController::class, 'members']
);
Route::delete(
    '/association/members/{memberId}',
    [AssociationController::class, 'removeMember']
);
Route::post('/association/activities', [ActivityController::class, 'store']);
Route::get('/association/activities', [ActivityController::class, 'index']);
Route::get('/association/activities/{id}', [ActivityController::class, 'show']);
Route::put('/association/activities/{id}', [ActivityController::class, 'update']);
Route::delete('/association/activities/{id}', [ActivityController::class, 'destroy']);
// Applications - Volunteer
Route::post('/activities/{activityId}/apply', [ApplicationController::class, 'store']);
Route::get('/volunteer/applications', [ApplicationController::class, 'myApplications']);
Route::get('/volunteer/applications/{id}', [ApplicationController::class, 'myApplication']);
Route::delete('/volunteer/applications/{id}', [ApplicationController::class, 'cancel']);
// Applications - Association
Route::get('/association/applications', [ApplicationController::class, 'associationApplications']);
Route::get('/association/applications/{id}', [ApplicationController::class, 'associationApplication']);
Route::put('/association/applications/{id}/accept', [ApplicationController::class, 'accept']);
Route::put('/association/applications/{id}/reject', [ApplicationController::class, 'reject']);
// Attendance - Volunteer

Route::post(
    '/volunteer/applications/{applicationId}/attendance/qr',
    [AttendanceController::class, 'generateQr']
);

Route::get(
    '/volunteer/applications/{applicationId}/attendance/qr',
    [AttendanceController::class, 'showQr']
);

Route::get(
    '/volunteer/attendances',
    [AttendanceController::class, 'history']
);


// Attendance - Association

Route::post(
    '/association/attendances/scan',
    [AttendanceController::class, 'scanQr']
);

Route::put(
    '/association/attendances/{id}/departure',
    [AttendanceController::class, 'departure']
);

Route::put(
    '/association/attendances/{id}/validate',
    [AttendanceController::class, 'validateHours']
);
// Certificates - Volunteer

Route::get(
    '/volunteer/certificates',
    [CertificateController::class, 'myCertificates']
);

Route::get(
    '/volunteer/certificates/{id}',
    [CertificateController::class, 'show']
);

Route::get(
    '/volunteer/certificates/{id}/download',
    [CertificateController::class, 'download']
);


// Certificates - Association

Route::post(
    '/association/attendances/{attendanceId}/certificate',
    [CertificateController::class, 'issue']
);

Route::get(
    '/association/certificates',
    [CertificateController::class, 'associationCertificates']
);
// Reviews - Volunteer
Route::post('/activities/{activityId}/reviews', [ReviewController::class, 'store']);
Route::get('/volunteer/reviews', [ReviewController::class, 'myReviews']);
Route::put('/volunteer/reviews/{id}', [ReviewController::class, 'update']);
Route::delete('/volunteer/reviews/{id}', [ReviewController::class, 'destroy']);

// Reviews - Association
Route::get('/association/reviews', [ReviewController::class, 'associationReviews']);
// Favorites
Route::post('/volunteer/favorites/{activityId}', [FavoriteController::class, 'store']);
Route::get('/volunteer/favorites', [FavoriteController::class, 'index']);
Route::delete('/volunteer/favorites/{activityId}', [FavoriteController::class, 'destroy']);
// Notifications
Route::get('/notifications', [NotificationController::class, 'index']);

Route::get('/notifications/unread-count', [NotificationController::class, 'unreadCount']);

Route::put('/notifications/read-all', [NotificationController::class, 'markAllAsRead']);

Route::put('/notifications/{id}/read', [NotificationController::class, 'markAsRead']);

Route::delete('/notifications/{id}', [NotificationController::class, 'destroy']);
// Conversations
Route::post('/conversations', [ConversationController::class, 'store']);
Route::get('/conversations', [ConversationController::class, 'index']);
Route::get('/conversations/{id}', [ConversationController::class, 'show']);

// Messages
Route::get('/conversations/{conversationId}/messages', [MessageController::class, 'index']);

Route::post('/conversations/{conversationId}/messages', [MessageController::class, 'store']);

Route::put('/conversations/{conversationId}/read', [MessageController::class, 'markAsRead']);
// Reports - Utilisateur
Route::post('/reports', [ReportController::class, 'store']);
Route::get('/my-reports', [ReportController::class, 'myReports']);
Route::get('/my-reports/{id}', [ReportController::class, 'showMyReport']);

// Reports - Admin
Route::get('/admin/reports', [ReportController::class, 'index']);
Route::get('/admin/reports/{id}', [ReportController::class, 'show']);
Route::put('/admin/reports/{id}/status', [ReportController::class, 'updateStatus']);
Route::get('/admin/dashboard', [AdminDashboardController::class, 'index']);
Route::get('/admin/users', [AdminUserController::class, 'index']);
Route::get('/admin/users/{id}', [AdminUserController::class, 'show']);
Route::put('/admin/users/{id}/toggle-status', [AdminUserController::class, 'toggleStatus']);
Route::get('/admin/associations', [AdminAssociationController::class, 'index']);

Route::get('/admin/associations/{id}', [AdminAssociationController::class, 'show']);
Route::get(
    '/admin/associations/{id}/document',
    [AdminAssociationController::class, 'downloadVerificationDocument']
);
Route::put('/admin/associations/{id}/verification', [AdminAssociationController::class, 'updateVerificationStatus']);

// Admin - Activities Management
Route::get('/admin/activities', [AdminActivityController::class, 'index']);
Route::get('/admin/activities/{id}', [AdminActivityController::class, 'show']);
Route::put('/admin/activities/{id}/status', [AdminActivityController::class, 'updateStatus']);
// Admin - Categories Management
Route::get('/admin/categories', [AdminCategoryController::class, 'index']);
Route::get('/admin/categories/{id}', [AdminCategoryController::class, 'show']);
Route::post('/admin/categories', [AdminCategoryController::class, 'store']);
Route::put('/admin/categories/{id}', [AdminCategoryController::class, 'update']);
Route::delete('/admin/categories/{id}', [AdminCategoryController::class, 'destroy']);
// Admin - Cities Management
Route::get('/admin/cities', [AdminCityController::class, 'index']);
Route::get('/admin/cities/{id}', [AdminCityController::class, 'show']);
Route::post('/admin/cities', [AdminCityController::class, 'store']);
Route::put('/admin/cities/{id}', [AdminCityController::class, 'update']);
Route::delete('/admin/cities/{id}', [AdminCityController::class, 'destroy']);
// Admin - Skills Management
Route::get('/admin/skills', [AdminSkillController::class, 'index']);
Route::get('/admin/skills/{id}', [AdminSkillController::class, 'show']);
Route::post('/admin/skills', [AdminSkillController::class, 'store']);
Route::put('/admin/skills/{id}', [AdminSkillController::class, 'update']);
Route::delete('/admin/skills/{id}', [AdminSkillController::class, 'destroy']);
Route::get('/activities', [ActivityController::class, 'volunteerIndex']);
Route::get('/activities/{id}', [ActivityController::class, 'volunteerShow']);
Route::get('/my-applications', [ApplicationController::class, 'myApplications']);

Route::get('/my-applications/{id}', [ApplicationController::class, 'myApplication']);

Route::post('/my-applications/{id}/cancel', [ApplicationController::class, 'cancel']);
Route::get(
    '/categories',
    [AdminCategoryController::class, 'publicIndex']
);
});

