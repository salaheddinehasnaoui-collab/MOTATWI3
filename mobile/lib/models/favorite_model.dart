import 'activity_model.dart';

class FavoriteModel {
  final int? id;
  final int? volunteerId;
  final int? activityId;
  final DateTime? createdAt;
  final ActivityModel? activity;

  const FavoriteModel({
    this.id,
    this.volunteerId,
    this.activityId,
    this.createdAt,
    this.activity,
  });

  factory FavoriteModel.fromJson(Map<String, dynamic> json) {
    final activityData =
        _toMap(json['activity']) ??
        (json.keys.any(
              (key) => key.startsWith('titre') || key.startsWith('title'),
            )
            ? json
            : null);

    return FavoriteModel(
      id: _toInt(json['id']),
      volunteerId: _toInt(json['volunteer_id'] ?? json['user_id']),
      activityId: _toInt(json['activity_id'] ?? activityData?['id']),
      createdAt: _toDate(json['created_at']),
      activity: activityData == null
          ? null
          : ActivityModel.fromJson(activityData),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'volunteer_id': volunteerId,
      'activity_id': activityId,
      'created_at': createdAt?.toIso8601String(),
      'activity': activity?.toJson(),
    };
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
