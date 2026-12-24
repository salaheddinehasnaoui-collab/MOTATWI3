import 'activity_model.dart';

class ApplicationModel {
  final int? id;
  final int? volunteerId;
  final int? activityId;
  final String statut;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final ActivityModel? activity;
  final Map<String, dynamic>? volunteer;
  final String? message;
  final String? attendanceStatus;

  const ApplicationModel({
    this.id,
    this.volunteerId,
    this.activityId,
    this.statut = 'pending',
    this.createdAt,
    this.updatedAt,
    this.activity,
    this.volunteer,
    this.message,
    this.attendanceStatus,
  });

  factory ApplicationModel.fromJson(Map<String, dynamic> json) {
    final activityData = _toMap(json['activity']);

    return ApplicationModel(
      id: _toInt(json['id']),
      volunteerId: _toInt(json['volunteer_id'] ?? json['user_id']),
      activityId: _toInt(json['activity_id']),
      statut: (json['statut'] ?? json['status'] ?? 'pending').toString(),
      createdAt: _toDate(json['created_at'] ?? json['date_candidature']),
      updatedAt: _toDate(json['updated_at']),
      activity: activityData == null
          ? null
          : ActivityModel.fromJson(activityData),
      volunteer: _toMap(json['volunteer'] ?? json['user']),
      message: json['message']?.toString(),
      attendanceStatus: (json['attendance_status'] ?? json['presence_status'])
          ?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'volunteer_id': volunteerId,
      'activity_id': activityId,
      'statut': statut,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'activity': activity?.toJson(),
      'volunteer': volunteer,
      'message': message,
      'attendance_status': attendanceStatus,
    };
  }

  bool get isPending => statut.toLowerCase().trim() == 'pending';
  bool get isAccepted => statut.toLowerCase().trim() == 'accepted';
  bool get isRejected => statut.toLowerCase().trim() == 'rejected';
  bool get isCancelled => statut.toLowerCase().trim() == 'cancelled';
  bool get isValidated => attendanceStatus == 'validated';

  String get formattedDate {
    if (createdAt == null) return '';
    final d = createdAt!.day.toString().padLeft(2, '0');
    final m = createdAt!.month.toString().padLeft(2, '0');
    return '$d/$m/${createdAt!.year}';
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }

  static DateTime? _toDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  static Map<String, dynamic>? _toMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return null;
  }
}
