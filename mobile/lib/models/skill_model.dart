class SkillModel {
  final int? id;
  final String nom;
  final String? nomAr;
  final String? nomFr;
  final String? nomEn;
  final String? description;
  final String? niveau;

  const SkillModel({
    this.id,
    required this.nom,
    this.nomAr,
    this.nomFr,
    this.nomEn,
    this.description,
    this.niveau,
  });

  factory SkillModel.fromJson(Map<String, dynamic> json) {
    return SkillModel(
      id: _toInt(json['id']),
      nom: (json['nom'] ?? json['name'] ?? '').toString(),
      nomAr: (json['nom_ar'] ?? json['ar'])?.toString(),
      nomFr: (json['nom_fr'] ?? json['fr'])?.toString(),
      nomEn: (json['nom_en'] ?? json['en'])?.toString(),
      description: json['description']?.toString(),
      niveau: (json['niveau'] ?? json['level'] ?? _pivotLevel(json['pivot']))
          ?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'nom_ar': nomAr,
      'nom_fr': nomFr,
      'nom_en': nomEn,
      'description': description,
      'niveau': niveau,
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

  static dynamic _pivotLevel(dynamic value) {
    if (value is Map) return value['niveau'] ?? value['level'];
    return null;
  }
}
