class UserModel {
  final int? id;
  final String nom;
  final String prenom;
  final String email;
  final String? telephone;
  final String role;
  final String? langue;
  final String? image;
  final bool isActive;
  final DateTime? emailVerifiedAt;
  final DateTime? createdAt;
  final Map<String, dynamic>? association;

  const UserModel({
    this.id,
    required this.nom,
    this.prenom = '',
    required this.email,
    this.telephone,
    this.role = 'volunteer',
    this.langue,
    this.image,
    this.isActive = true,
    this.emailVerifiedAt,
    this.createdAt,
    this.association,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: _toInt(json['id']),
      nom: (json['nom'] ?? json['last_name'] ?? json['name'] ?? '').toString(),
      prenom: (json['prenom'] ?? json['first_name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      telephone: (json['telephone'] ?? json['phone'])?.toString(),
      role: (json['role'] ?? 'volunteer').toString(),
      langue: (json['langue'] ?? json['language'])?.toString(),
      image: (json['image'] ?? json['photo'] ?? json['avatar'])?.toString(),
      isActive: _toBool(
        json['is_active'] ?? json['active'],
        defaultValue: true,
      ),
      emailVerifiedAt: _toDate(json['email_verified_at']),
      createdAt: _toDate(json['created_at']),
      association: _toMap(json['association']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'prenom': prenom,
      'email': email,
      'telephone': telephone,
      'role': role,
      'langue': langue,
      'image': image,
      'is_active': isActive,
      'email_verified_at': emailVerifiedAt?.toIso8601String(),
      'created_at': createdAt?.toIso8601String(),
      'association': association,
    };
  }

  String get fullName {
    return '$prenom $nom'.trim();
  }

  bool get isVolunteer => role == 'volunteer';
  bool get isAssociation => role == 'association';
  bool get isAdmin => role == 'admin';

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }

  static DateTime? _toDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  static bool _toBool(dynamic value, {required bool defaultValue}) {
    if (value == null) return defaultValue;
    if (value is bool) return value;
    return value.toString() == '1' || value.toString().toLowerCase() == 'true';
  }

  static Map<String, dynamic>? _toMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return null;
  }
}
