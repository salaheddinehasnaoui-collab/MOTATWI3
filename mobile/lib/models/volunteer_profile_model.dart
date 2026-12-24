import 'skill_model.dart';

class VolunteerProfileModel {
  final int? id;
  final int? userId;
  final int? cityId;
  final String? bio;
  final String? adresse;
  final DateTime? dateNaissance;
  final String? disponibilite;
  final List<SkillModel> skills;
  final Map<String, dynamic>? city;

  const VolunteerProfileModel({
    this.id,
    this.userId,
    this.cityId,
    this.bio,
    this.adresse,
    this.dateNaissance,
    this.disponibilite,
    this.skills = const [],
    this.city,
  });

  factory VolunteerProfileModel.fromJson(Map<String, dynamic> json) {
    final rawSkills = json['skills'] ?? json['competences'];

    return VolunteerProfileModel(
      id: _toInt(json['id']),
      userId: _toInt(json['user_id']),
      cityId: _toInt(json['city_id']),
      bio: json['bio']?.toString(),
      adresse: (json['adresse'] ?? json['address'])?.toString(),
      dateNaissance: _toDate(json['date_naissance'] ?? json['birth_date']),
      disponibilite: (json['disponibilite'] ?? json['availability'])
          ?.toString(),
      skills: _toSkillList(rawSkills),
      city: _toMap(json['city'] ?? json['ville']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'city_id': cityId,
      'bio': bio,
      'adresse': adresse,
      'date_naissance': dateNaissance?.toIso8601String(),
      'disponibilite': disponibilite,
      'skills': skills.map((skill) => skill.toJson()).toList(),
      'city': city,
    };
  }

  int get skillsCount => skills.length;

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

  static List<SkillModel> _toSkillList(dynamic value) {
    if (value is! List) return [];

    return value
        .whereType<Map>()
        .map((item) => SkillModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }
}
