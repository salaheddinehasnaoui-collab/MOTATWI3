class CategoryModel {
  final int? id;
  final String nom;
  final String? nomAr;
  final String? nomFr;
  final String? nomEn;
  final String? description;
  final String? icon;
  final bool isActive;

  const CategoryModel({
    this.id,
    required this.nom,
    this.nomAr,
    this.nomFr,
    this.nomEn,
    this.description,
    this.icon,
    this.isActive = true,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: _toInt(json['id']),
      nom: (json['nom'] ?? json['name'] ?? '').toString(),
      nomAr: json['nom_ar']?.toString(),
      nomFr: json['nom_fr']?.toString(),
      nomEn: json['nom_en']?.toString(),
      description: json['description']?.toString(),
      icon: json['icon']?.toString(),
      isActive: _toBool(
        json['is_active'] ?? json['active'],
        defaultValue: true,
      ),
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
      'icon': icon,
      'is_active': isActive,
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

  static bool _toBool(dynamic value, {required bool defaultValue}) {
    if (value == null) return defaultValue;
    if (value is bool) return value;
    return value.toString() == '1' || value.toString().toLowerCase() == 'true';
  }
}
