class CityModel {
  final int? id;
  final int? regionId;
  final String nom;
  final String? nomAr;
  final String? nomFr;
  final String? nomEn;
  final Map<String, dynamic>? region;

  const CityModel({
    this.id,
    this.regionId,
    required this.nom,
    this.nomAr,
    this.nomFr,
    this.nomEn,
    this.region,
  });

  factory CityModel.fromJson(Map<String, dynamic> json) {
    return CityModel(
      id: _toInt(json['id']),
      regionId: _toInt(json['region_id']),
      nom: (json['nom'] ?? json['name'] ?? '').toString(),
      nomAr: json['nom_ar']?.toString(),
      nomFr: json['nom_fr']?.toString(),
      nomEn: json['nom_en']?.toString(),
      region: _toMap(json['region']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'region_id': regionId,
      'nom': nom,
      'nom_ar': nomAr,
      'nom_fr': nomFr,
      'nom_en': nomEn,
      'region': region,
    };
  }

  String localizedName(String language) {
    final values = language == 'العربية'
        ? [nomAr, nomFr, nomEn, nom]
        : language == 'English'
        ? [nomEn, nomFr, nomAr, nom]
        : [nomFr, nomEn, nomAr, nom];

    for (final value in values) {
      if (value != null && value.trim().isNotEmpty) {
        return value;
      }
    }
    return nom;
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }

  static Map<String, dynamic>? _toMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return null;
  }
}
