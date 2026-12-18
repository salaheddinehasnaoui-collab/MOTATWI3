
import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../../theme/app_colors.dart';

class VolunteerActivitiesScreen extends StatefulWidget {
  final String selectedLanguage;

  const VolunteerActivitiesScreen({
    super.key,
    this.selectedLanguage = 'Français',
  });

  @override
  State<VolunteerActivitiesScreen> createState() =>
      _VolunteerActivitiesScreenState();
}

class _VolunteerActivitiesScreenState
    extends State<VolunteerActivitiesScreen> {
  List<dynamic> activities = [];
  List<String> categories = [];

  String selectedCategory = '';
  String searchQuery = '';

  bool isLoading = true;
  String? errorMessage;

  bool get isArabic => widget.selectedLanguage == 'العربية';
  bool get isEnglish => widget.selectedLanguage == 'English';

  String tr(String fr, String en, String ar) {
    if (isArabic) return ar;
    if (isEnglish) return en;
    return fr;
  }

  String get allCategoryLabel => tr('Tous', 'All', 'الكل');

  @override
  void initState() {
    super.initState();
    selectedCategory = allCategoryLabel;
    loadActivities();
  }

  Future<void> loadActivities() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    final result = await ApiService.get('activities');

    if (!mounted) return;

    if (result['success'] == true) {
      final data = result['data'];
      final response = data is Map ? data['activities'] : null;

      List<dynamic> loadedActivities = [];

      if (response is Map && response['data'] is List) {
        loadedActivities = response['data'];
      } else if (response is List) {
        loadedActivities = response;
      }

      final categoryNames = <String>{allCategoryLabel};

      for (final activity in loadedActivities) {
        if (activity is Map) {
          final name = _localizedName(activity['category']);

          if (name.isNotEmpty) categoryNames.add(name);
        }
      }

      setState(() {
        activities = loadedActivities;
        categories = categoryNames.toList();
        selectedCategory = allCategoryLabel;
        isLoading = false;
      });
    } else {
      setState(() {
        isLoading = false;
        errorMessage = result['message']?.toString() ??
            tr(
              'Impossible de charger les activités.',
              'Unable to load activities.',
              'تعذر تحميل الأنشطة.',
            );
      });
    }
  }

  String _localizedName(dynamic object) {
    if (object is! Map) return '';

    String? value;

    if (isArabic) {
      value = object['nom_ar']?.toString();
    } else if (isEnglish) {
      value = object['nom_en']?.toString();
    } else {
      value = object['nom_fr']?.toString();
    }

    value ??= object['nom_fr']?.toString();
    value ??= object['nom_en']?.toString();
    value ??= object['nom_ar']?.toString();
    value ??= object['nom']?.toString();

    return value ?? '';
  }

  String _categoryName(dynamic category) =>
      _localizedName(category);

  String _cityName(dynamic city) => _localizedName(city);

  String _formatDate(dynamic value) {
    if (value == null) {
      return tr(
        'Date non disponible',
        'Date unavailable',
        'التاريخ غير متوفر',
      );
    }

    final date = DateTime.tryParse(value.toString());
    if (date == null) return value.toString();

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  String? _imageUrl(dynamic activity) {
    if (activity is! Map) return null;

    dynamic value = activity['image_url'] ?? activity['image'];

    if (value is Map) {
      value = value['url'] ?? value['path'];
    }

    if (value == null) return null;

    final url = value.toString().trim();
    final uri = Uri.tryParse(url);

    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      return null;
    }

    return url;
  }

  List<dynamic> get filteredActivities {
    return activities.where((activity) {
      if (activity is! Map) return false;

      final title =
      (activity['titre'] ?? '').toString().toLowerCase();
      final city = _cityName(activity['city']).toLowerCase();
      final category = _categoryName(activity['category']);
      final query = searchQuery.toLowerCase();

      final matchesSearch =
          title.contains(query) || city.contains(query);

      final matchesCategory =
          selectedCategory == allCategoryLabel ||
              category == selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();
  }

  IconData _categoryIcon(String category) {
    final value = category.toLowerCase();

    if (value.contains('environnement') ||
        value.contains('environment') ||
        value.contains('nettoyage') ||
        value.contains('cleaning') ||
        value.contains('nature') ||
        value.contains('بيئة')) {
      return Icons.eco_outlined;
    }

    if (value.contains('education') ||
        value.contains('éducation') ||
        value.contains('تعليم')) {
      return Icons.menu_book_outlined;
    }

    if (value.contains('santé') ||
        value.contains('sante') ||
        value.contains('health') ||
        value.contains('صحة')) {
      return Icons.health_and_safety_outlined;
    }

    if (value.contains('social') || value.contains('اجتماعي')) {
      return Icons.volunteer_activism_outlined;
    }

    return Icons.favorite_border;
  }

  Widget _activityImage(dynamic activity, {double height = 190}) {
    final url = _imageUrl(activity);

    return SizedBox(
      width: double.infinity,
      height: height,
      child: url == null
          ? _imagePlaceholder()
          : Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _imagePlaceholder(),
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;

          return Container(
            color: const Color(0xFFE8F0EB),
            child: const Center(
              child: CircularProgressIndicator(
                color: AppColors.primary,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      color: const Color(0xFFE8F0EB),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.volunteer_activism_outlined,
              size: 55,
              color: AppColors.primary.withAlpha(150),
            ),
            const SizedBox(height: 8),
            Text(
              tr(
                'MOTATWI3',
                'MOTATWI3',
                'متطوع',
              ),
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void openDetails(dynamic activity) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VolunteerActivityDetailsScreen(
          activityId: activity['id'].toString(),
          selectedLanguage: widget.selectedLanguage,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        textTheme: Theme.of(context).textTheme.apply(
          fontFamily: widget.selectedLanguage == 'العربية' ? 'Cairo' : 'Inter',
        ),
        primaryTextTheme: Theme.of(context).primaryTextTheme.apply(
          fontFamily: widget.selectedLanguage == 'العربية' ? 'Cairo' : 'Inter',
        ),
      ),
      child: Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          foregroundColor: Colors.white,
          title: Text(
            tr('Activités', 'Activities', 'الأنشطة'),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: AppColors.primary,
          elevation: 0,
          centerTitle: false,
          actions: [
            IconButton(
              onPressed: loadActivities,
              icon: const Icon(
                Icons.refresh,
                color: Colors.white,
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
              child: TextField(
                onChanged: (value) {
                  setState(() => searchQuery = value);
                },
                decoration: InputDecoration(
                  hintText: tr(
                    'Rechercher une activité ou une ville...',
                    'Search for an activity or city...',
                    'ابحث عن نشاط أو مدينة...',
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.primary,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 15,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

            SizedBox(
              height: 44,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final category = categories[index];
                  final selected = selectedCategory == category;

                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(category),
                      selected: selected,
                      selectedColor: AppColors.primary,
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: selected
                            ? Colors.white
                            : AppColors.darkGreen,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) {
                        setState(() => selectedCategory = category);
                      },
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 12),

            Expanded(child: _buildBody()),
          ],
        ),
      ),
    ),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppColors.primary,
        ),
      );
    }

    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.wifi_off,
                size: 55,
                color: AppColors.secondaryText,
              ),
              const SizedBox(height: 12),
              Text(errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: loadActivities,
                child: Text(
                  tr('Réessayer', 'Retry', 'إعادة المحاولة'),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final results = filteredActivities;

    if (results.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.search_off,
              size: 60,
              color: AppColors.secondaryText,
            ),
            const SizedBox(height: 12),
            Text(
              tr(
                'Aucune activité trouvée.',
                'No activities found.',
                'لم يتم العثور على أنشطة.',
              ),
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: loadActivities,
      color: AppColors.primary,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        itemCount: results.length,
        itemBuilder: (context, index) {
          final activity = results[index];

          final title = (activity['titre'] ??
              tr('Activité', 'Activity', 'نشاط'))
              .toString();

          final city = _cityName(activity['city']);
          final category = _categoryName(activity['category']);
          final date = _formatDate(activity['date_debut']);
          final places =
              activity['nombre_places']?.toString() ?? '0';

          return Card(
            color: Colors.white,
            margin: const EdgeInsets.only(bottom: 20),
            elevation: 2,
            shadowColor: Colors.black.withAlpha(18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => openDetails(activity),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      _activityImage(activity, height: 190),
                      if (category.isNotEmpty)
                        Positioned(
                          top: 12,
                          left: isArabic ? null : 12,
                          right: isArabic ? 12 : null,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(235),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _categoryIcon(category),
                                  size: 15,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  category,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.darkGreen,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkGreen,
                          ),
                        ),

                        if (city.isNotEmpty) ...[
                          const SizedBox(height: 9),
                          _infoRow(
                            Icons.location_on_outlined,
                            city,
                          ),
                        ],

                        const SizedBox(height: 7),
                        _infoRow(
                          Icons.calendar_today_outlined,
                          date,
                        ),

                        const SizedBox(height: 7),
                        _infoRow(
                          Icons.people_outline,
                          tr(
                            '$places places',
                            '$places places',
                            '$places أماكن',
                          ),
                        ),

                        const SizedBox(height: 15),

                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                tr(
                                  'Découvrir cette activité',
                                  'Discover this activity',
                                  'اكتشف هذا النشاط',
                                ),
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.arrow_forward,
                              color: AppColors.primary,
                              size: 20,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(
          icon,
          size: 17,
          color: AppColors.secondaryText,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }
}

// ============================================================
// PAGE DETAILS ACTIVITE
// ============================================================

class VolunteerActivityDetailsScreen extends StatefulWidget {
  final String activityId;
  final String selectedLanguage;

  const VolunteerActivityDetailsScreen({
    super.key,
    required this.activityId,
    this.selectedLanguage = 'Français',
  });

  @override
  State<VolunteerActivityDetailsScreen> createState() =>
      _VolunteerActivityDetailsScreenState();
}

class _VolunteerActivityDetailsScreenState
    extends State<VolunteerActivityDetailsScreen> {
  Map<String, dynamic>? activity;

  bool isLoading = true;
  bool isApplying = false;
  String? errorMessage;

  bool get isArabic => widget.selectedLanguage == 'العربية';
  bool get isEnglish => widget.selectedLanguage == 'English';

  String tr(String fr, String en, String ar) {
    if (isArabic) return ar;
    if (isEnglish) return en;
    return fr;
  }

  @override
  void initState() {
    super.initState();
    loadDetails();
  }

  Future<void> loadDetails() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    final result =
    await ApiService.get('activities/${widget.activityId}');

    if (!mounted) return;

    if (result['success'] == true) {
      final data = result['data'];
      final details = data is Map ? data['activity'] : null;

      if (details is Map) {
        setState(() {
          activity = Map<String, dynamic>.from(details);
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
          errorMessage = tr(
            'Détails de l’activité indisponibles.',
            'Activity details are unavailable.',
            'تفاصيل النشاط غير متوفرة.',
          );
        });
      }
    } else {
      setState(() {
        isLoading = false;
        errorMessage = result['message']?.toString() ??
            tr(
              'Impossible de charger les détails.',
              'Unable to load details.',
              'تعذر تحميل التفاصيل.',
            );
      });
    }
  }

  String _localizedName(dynamic object) {
    if (object is! Map) return '';

    String? value;

    if (isArabic) {
      value = object['nom_ar']?.toString();
    } else if (isEnglish) {
      value = object['nom_en']?.toString();
    } else {
      value = object['nom_fr']?.toString();
    }

    value ??= object['nom_fr']?.toString();
    value ??= object['nom_en']?.toString();
    value ??= object['nom_ar']?.toString();
    value ??= object['nom']?.toString();

    return value ?? '';
  }

  String _formatDate(dynamic value) {
    if (value == null) {
      return tr('Non précisée', 'Not specified', 'غير محدد');
    }

    final date = DateTime.tryParse(value.toString());
    if (date == null) return value.toString();

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  String? _imageUrl() {
    if (activity == null) return null;

    dynamic value =
        activity!['image_url'] ?? activity!['image'];

    if (value is Map) {
      value = value['url'] ?? value['path'];
    }

    if (value == null) return null;

    final url = value.toString().trim();
    final uri = Uri.tryParse(url);

    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      return null;
    }

    return url;
  }

  Widget _detailsImage() {
    final url = _imageUrl();

    return SizedBox(
      width: double.infinity,
      height: 230,
      child: url == null
          ? Container(
        color: const Color(0xFFE8F0EB),
        child: const Center(
          child: Icon(
            Icons.volunteer_activism_outlined,
            size: 75,
            color: AppColors.primary,
          ),
        ),
      )
          : Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          color: const Color(0xFFE8F0EB),
          child: const Center(
            child: Icon(
              Icons.volunteer_activism_outlined,
              size: 75,
              color: AppColors.primary,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> applyForActivity() async {
    if (isApplying) return;

    setState(() => isApplying = true);

    final result = await ApiService.post(
      'activities/${widget.activityId}/apply',
      {},
    );

    if (!mounted) return;

    setState(() => isApplying = false);

    if (result['success'] == true) {
      final data = result['data'];
      final message =
      data is Map ? data['message']?.toString() : null;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            message ??
                tr(
                  'Votre candidature a été envoyée avec succès.',
                  'Your application was submitted successfully.',
                  'تم إرسال طلبك بنجاح.',
                ),
          ),
          backgroundColor: AppColors.primary,
        ),
      );

      await loadDetails();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result['message']?.toString() ??
                tr(
                  'Impossible d’envoyer votre candidature.',
                  'Unable to submit your application.',
                  'تعذر إرسال طلبك.',
                ),
          ),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        textTheme: Theme.of(context).textTheme.apply(
          fontFamily: widget.selectedLanguage == 'العربية' ? 'Cairo' : 'Inter',
        ),
        primaryTextTheme: Theme.of(context).primaryTextTheme.apply(
          fontFamily: widget.selectedLanguage == 'العربية' ? 'Cairo' : 'Inter',
        ),
      ),
      child: Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          foregroundColor: Colors.white,
          title: Text(
            tr(
              'Détails de l’activité',
              'Activity details',
              'تفاصيل النشاط',
            ),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: AppColors.primary,
          elevation: 0,
          iconTheme: const IconThemeData(
            color: Colors.white,
          ),
        ),
        body: _buildDetailsBody(),
      ),
    ),
    );
  }

  Widget _buildDetailsBody() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppColors.primary,
        ),
      );
    }

    if (errorMessage != null || activity == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 55,
                color: AppColors.error,
              ),
              const SizedBox(height: 12),
              Text(
                errorMessage ??
                    tr(
                      'Activité introuvable.',
                      'Activity not found.',
                      'النشاط غير موجود.',
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: loadDetails,
                child: Text(
                  tr('Réessayer', 'Retry', 'إعادة المحاولة'),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final association = activity!['association'];
    final category = _localizedName(activity!['category']);
    final city = _localizedName(activity!['city']);

    final accepted = int.tryParse(
      activity!['accepted_applications_count']?.toString() ??
          '0',
    ) ??
        0;

    final remaining = int.tryParse(
      activity!['places_restantes']?.toString() ?? '',
    ) ??
        ((int.tryParse(
          activity!['nombre_places']?.toString() ?? '0',
        ) ??
            0) -
            accepted);

    final associationName = association is Map
        ? (association['nom'] ??
        association['name'] ??
        association['nom_association'] ??
        tr('Association', 'Association', 'جمعية'))
        .toString()
        : tr('Association', 'Association', 'جمعية');

    final placesFull = remaining <= 0;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _detailsImage(),

                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        activity!['titre']?.toString() ??
                            tr('Activité', 'Activity', 'نشاط'),
                        style: const TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkGreen,
                        ),
                      ),

                      const SizedBox(height: 16),

                      if (category.isNotEmpty)
                        _detailRow(
                          Icons.category_outlined,
                          category,
                        ),

                      if (city.isNotEmpty)
                        _detailRow(
                          Icons.location_on_outlined,
                          city,
                        ),

                      _detailRow(
                        Icons.business_outlined,
                        associationName,
                      ),

                      _detailRow(
                        Icons.calendar_today_outlined,
                        '${tr('Début', 'Start', 'البداية')} : ${_formatDate(activity!['date_debut'])}',
                      ),

                      _detailRow(
                        Icons.event_outlined,
                        '${tr('Fin', 'End', 'النهاية')} : ${_formatDate(activity!['date_fin'])}',
                      ),

                      _detailRow(
                        Icons.access_time,
                        '${tr('Date limite', 'Deadline', 'آخر أجل')} : ${_formatDate(activity!['date_limite'])}',
                      ),

                      _detailRow(
                        Icons.people_outline,
                        tr(
                          '$remaining places restantes',
                          '$remaining places remaining',
                          '$remaining أماكن متبقية',
                        ),
                      ),

                      const SizedBox(height: 22),

                      Text(
                        tr('Description', 'Description', 'الوصف'),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkGreen,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        activity!['description']?.toString() ??
                            tr(
                              'Aucune description disponible.',
                              'No description available.',
                              'لا يوجد وصف متاح.',
                            ),
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.6,
                          color: AppColors.secondaryText,
                        ),
                      ),

                      const SizedBox(height: 20),

                      if ((activity!['adresse'] ?? '')
                          .toString()
                          .isNotEmpty) ...[
                        Text(
                          tr('Adresse', 'Address', 'العنوان'),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkGreen,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _detailRow(
                          Icons.location_on_outlined,
                          activity!['adresse'].toString(),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Color(0x11000000),
                blurRadius: 10,
                offset: Offset(0, -3),
              ),
            ],
          ),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed:
              (isApplying || placesFull) ? null : applyForActivity,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.grey.shade400,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              child: isApplying
                  ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
                  : Text(
                placesFull
                    ? tr('Complet', 'Full', 'مكتمل')
                    : tr('Postuler', 'Apply', 'تقدم بطلب'),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _detailRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: AppColors.primary,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.secondaryText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
