class AssociationModel {
  final int? id;
  final int? userId;
  final String nom;
  final String? description;
  final String? email;
  final String? telephone;
  final String? adresse;
  final int? cityId;
  final String? logo;
  final String? document;
  final String statut;
  final DateTime? createdAt;
  final Map<String, dynamic>? city;
  final Map<String, dynamic>? user;

  const AssociationModel({
    this.id,
    this.userId,
    required this.nom,
    this.description,
    this.email,
    this.telephone,
    this.adresse,
    this.cityId,
    this.logo,
    this.document,
    this.statut = 'pending',
    this.createdAt,
    this.city,
    this.user,
  });

  factory AssociationModel.fromJson(Map<String, dynamic> json) {
    return AssociationModel(
      id: _toInt(json['id']),
      userId: _toInt(json['user_id']),
      nom:
          (json['nom'] ??
                  json['nom_association'] ??
                  json['raison_sociale'] ??
                  json['name'] ??
                  '')
              .toString(),
      description: json['description']?.toString(),
      email: json['email']?.toString(),
      telephone: (json['telephone'] ?? json['phone'])?.toString(),
      adresse: (json['adresse'] ?? json['address'])?.toString(),
      cityId: _toInt(json['city_id']),
      logo: json['logo']?.toString(),
      document:
          (json['document'] ?? json['document_url'] ?? json['document_path'])
              ?.toString(),
      statut:
          (json['statut_verification'] ??
                  json['verification_status'] ??
                  json['statut'] ??
                  json['status'] ??
                  'pending')
              .toString(),
      createdAt: _toDate(json['created_at']),
      city: _toMap(json['city']),
      user: _toMap(json['user']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'nom': nom,
      'description': description,
      'email': email,
      'telephone': telephone,
      'adresse': adresse,
      'city_id': cityId,
      'logo': logo,
      'document': document,
      'statut': statut,
      'created_at': createdAt?.toIso8601String(),
      'city': city,
      'user': user,
    };
  }

  bool get isPending => statut == 'pending';
  bool get isVerified => statut == 'verified';
  bool get isRejected => statut == 'rejected';

  String get phone => telephone ?? '';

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
