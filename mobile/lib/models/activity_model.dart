import '../services/api_service.dart';

class ActivityModel {
  final int? id;
  final int? associationId;
  final int? categoryId;
  final int? cityId;

  final String titre;
  final String? titreAr;
  final String? titreFr;
  final String? titreEn;
  final String? description;
  final String? descriptionAr;
  final String? descriptionFr;
  final String? descriptionEn;
  final String? image;
  final String? adresse;
  final String? heureDebut;

  final double? latitude;
  final double? longitude;

  final DateTime? dateDebut;
  final DateTime? dateFin;
  final DateTime? dateLimite;

  final int nombrePlaces;
  final int? placesRestantes;
  final int? acceptedApplicationsCount;
  final String statut;

  final Map<String, dynamic>? category;
  final Map<String, dynamic>? city;
  final Map<String, dynamic>? association;

  final int? applicationsCount;

  const ActivityModel({
    this.id,
    this.associationId,
    this.categoryId,
    this.cityId,
    required this.titre,
    this.titreAr,
    this.titreFr,
    this.titreEn,
    this.description,
    this.descriptionAr,
    this.descriptionFr,
    this.descriptionEn,
    this.image,
    this.adresse,
    this.heureDebut,
    this.latitude,
    this.longitude,
    this.dateDebut,
    this.dateFin,
    this.dateLimite,
    this.nombrePlaces = 0,
    this.placesRestantes,
    this.acceptedApplicationsCount,
    this.statut = 'draft',
    this.category,
    this.city,
    this.association,
    this.applicationsCount,
  });

  factory ActivityModel.fromJson(Map<String, dynamic> json) {
    return ActivityModel(
      id: _toInt(json['id']),
      associationId: _toInt(json['association_id']),
      categoryId: _toInt(json['category_id']),
      cityId: _toInt(json['city_id']),
      titre: (json['titre'] ?? json['title'] ?? '').toString(),
      titreAr: (json['titre_ar'] ?? json['title_ar'])?.toString(),
      titreFr: (json['titre_fr'] ?? json['title_fr'])?.toString(),
      titreEn: (json['titre_en'] ?? json['title_en'])?.toString(),
      description: json['description']?.toString(),
      descriptionAr: json['description_ar']?.toString(),
      descriptionFr: json['description_fr']?.toString(),
      descriptionEn: json['description_en']?.toString(),
      image: _imageValue(json['image_url'] ?? json['image']),
      adresse: json['adresse']?.toString(),
      heureDebut: json['heure_debut']?.toString(),
      latitude: _toDouble(json['latitude']),
      longitude: _toDouble(json['longitude']),
      dateDebut: _toDate(json['date_debut']),
      dateFin: _toDate(json['date_fin']),
      dateLimite: _toDate(json['date_limite']),
      nombrePlaces: _toInt(json['nombre_places']) ?? 0,
      placesRestantes: _toInt(json['places_restantes']),
      acceptedApplicationsCount: _toInt(json['accepted_applications_count']),
      statut: (json['statut'] ?? 'draft').toString(),
      category: _toMap(json['category']),
      city: _toMap(json['city']),
      association: _toMap(json['association']),
      applicationsCount: _toInt(json['applications_count']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'association_id': associationId,
      'category_id': categoryId,
      'city_id': cityId,
      'titre': titre,
      'titre_ar': titreAr,
      'titre_fr': titreFr,
      'titre_en': titreEn,
      'description': description,
      'description_ar': descriptionAr,
      'description_fr': descriptionFr,
      'description_en': descriptionEn,
      'image': image,
      'adresse': adresse,
      'heure_debut': heureDebut,
      'latitude': latitude,
      'longitude': longitude,
      'date_debut': dateDebut?.toIso8601String(),
      'date_fin': dateFin?.toIso8601String(),
      'date_limite': dateLimite?.toIso8601String(),
      'nombre_places': nombrePlaces,
      'places_restantes': placesRestantes,
      'accepted_applications_count': acceptedApplicationsCount,
      'statut': statut,
      'category': category,
      'city': city,
      'association': association,
      'applications_count': applicationsCount,
    };
  }

  String? get imageUrl {
    return ApiService.resolvePublicStorageUrl(image);
  }

  String localizedCategoryName(String language) {
    return _localizedName(category, language);
  }

  String localizedTitle(String language) {
    return _localizedValue(
      language,
      arabic: titreAr,
      french: titreFr,
      english: titreEn,
      fallback: titre,
    );
  }

  String localizedDescription(String language) {
    return _localizedValue(
      language,
      arabic: descriptionAr,
      french: descriptionFr,
      english: descriptionEn,
      fallback: description ?? '',
    );
  }

  String localizedCityName(String language) {
    return _localizedName(city, language);
  }

  String get formattedDate {
    if (dateDebut == null) return '';

    final day = dateDebut!.day.toString().padLeft(2, '0');
    final month = dateDebut!.month.toString().padLeft(2, '0');

    return '$day/$month/${dateDebut!.year}';
  }

  bool get isPublished => statut == 'published';
  bool get isCancelled => statut == 'cancelled';
  bool get isFull => statut == 'full';

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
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

  static String? _imageValue(dynamic value) {
    if (value == null) return null;

    if (value is Map) {
      final imageUrl = value['url'] ?? value['path'];
      return imageUrl?.toString();
    }

    return value.toString();
  }

  static String _localizedName(Map<String, dynamic>? object, String language) {
    if (object == null) return '';

    final keys = language == 'العربية'
        ? ['nom_ar', 'nom_fr', 'nom_en', 'nom', 'name']
        : language == 'English'
        ? ['nom_en', 'nom_fr', 'nom_ar', 'nom', 'name']
        : ['nom_fr', 'nom_en', 'nom_ar', 'nom', 'name'];

    for (final key in keys) {
      final value = object[key]?.toString();

      if (value != null && value.trim().isNotEmpty) {
        return value;
      }
    }

    return '';
  }

  static String _localizedValue(
    String language, {
    required String? arabic,
    required String? french,
    required String? english,
    required String fallback,
  }) {
    final values = language == 'العربية'
        ? [arabic, french, english, fallback]
        : language == 'English'
        ? [english, french, arabic, fallback]
        : [french, english, arabic, fallback];

    for (final value in values) {
      if (value != null && value.trim().isNotEmpty) {
        return value;
      }
    }

    return '';
  }
}
