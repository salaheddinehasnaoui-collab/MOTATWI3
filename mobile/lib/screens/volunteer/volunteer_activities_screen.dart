
import 'package:flutter/material.dart';

import 'volunteer_activity_details_screen.dart';
import '../../services/api_service.dart';

const Color _greenDark = Color(0xFF18563D);
const Color _green = Color(0xFF237A57);
const Color _greenLight = Color(0xFFE8F4EC);
const Color _textDark = Color(0xFF18563D);
const Color _textGrey = Color(0xFF6B7280);
const Color _background = Color(0xFFF7F8F4);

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
    if (mounted) {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
    }

    try {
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
    } catch (_) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
        errorMessage = tr(
          'Une erreur est survenue lors du chargement.',
          'An error occurred while loading activities.',
          'حدث خطأ أثناء تحميل الأنشطة.',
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
    value ??= object['name']?.toString();

    return value ?? '';
  }

  String _categoryName(dynamic category) => _localizedName(category);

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
          (activity['titre'] ?? activity['title'] ?? '')
              .toString()
              .toLowerCase();

      final city = _cityName(activity['city']).toLowerCase();
      final category = _categoryName(activity['category']);
      final query = searchQuery.toLowerCase().trim();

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

  Widget _imagePlaceholder({double iconSize = 55}) {
    return Container(
      color: _greenLight,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.volunteer_activism_outlined,
              size: iconSize,
              color: _green.withAlpha(150),
            ),
            const SizedBox(height: 8),
            const Text(
              'MOTATWI3',
              style: TextStyle(
                color: _green,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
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
                  color: _greenLight,
                  child: const Center(
                    child: CircularProgressIndicator(
                      color: _green,
                      strokeWidth: 2,
                    ),
                  ),
                );
              },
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
          initialActivity: Map<String, dynamic>.from(activity),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        textTheme: Theme.of(context).textTheme.apply(
              fontFamily: isArabic ? 'Cairo' : 'Inter',
            ),
        primaryTextTheme: Theme.of(context).primaryTextTheme.apply(
              fontFamily: isArabic ? 'Cairo' : 'Inter',
            ),
      ),
      child: Directionality(
        textDirection:
            isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: Scaffold(
          backgroundColor: _background,
          body: Column(
            children: [
              _buildHeader(),
              _buildSearchSection(),
              _buildCategoryFilters(),
              Expanded(child: _buildBody()),
            ],
          ),
        ),
      ),
    );
  }

  // Header unifié avec les autres pages du bénévole.
  Widget _buildHeader() {
    final safeTop = MediaQuery.of(context).padding.top;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(22, safeTop + 16, 22, 27),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF237A57),
            Color(0xFF18563D),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              tr('Activités', 'Activities', 'الأنشطة'),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          IconButton(
            tooltip: tr('Actualiser', 'Refresh', 'تحديث'),
            onPressed: isLoading ? null : loadActivities,
            icon: const Icon(
              Icons.refresh_rounded,
              color: Colors.white,
              size: 23,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tr(
              'Trouvez une mission qui vous inspire',
              'Find a cause that inspires you',
              'اكتشف فرصة تطوعية تلهمك',
            ),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: _textDark,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            tr(
              'Chaque geste compte. Faites la différence.',
              'Every action matters. Make a difference.',
              'كل مساهمة تصنع الفرق.',
            ),
            style: const TextStyle(
              fontSize: 13,
              color: _textGrey,
            ),
          ),
          const SizedBox(height: 17),
          Container(
            decoration: BoxDecoration(
              color: _background,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: const Color(0xFFE7ECE8),
              ),
            ),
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
                hintStyle: const TextStyle(
                  fontSize: 13,
                  color: _textGrey,
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: _green,
                  size: 23,
                ),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          setState(() => searchQuery = '');
                        },
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 19,
                          color: _textGrey,
                        ),
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: 12,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilters() {
    if (categories.isEmpty) {
      return const SizedBox(height: 15);
    }

    return SizedBox(
      height: 65,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 12,
        ),
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 9),
        itemBuilder: (context, index) {
          final category = categories[index];
          final selected = selectedCategory == category;

          return ChoiceChip(
            label: Text(category),
            selected: selected,
            showCheckmark: false,
            selectedColor: _green,
            backgroundColor: Colors.white,
            side: BorderSide(
              color: selected ? _green : const Color(0xFFE5EAE6),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
            labelStyle: TextStyle(
              color: selected ? Colors.white : _textDark,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
            onSelected: (_) {
              setState(() => selectedCategory = category);
            },
          );
        },
      ),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: _green,
          strokeWidth: 2.5,
        ),
      );
    }

    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: const BoxDecoration(
                  color: _greenLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.wifi_off_rounded,
                  size: 40,
                  color: _green,
                ),
              ),
              const SizedBox(height: 17),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: _textGrey,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: loadActivities,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(
                  tr('Réessayer', 'Retry', 'إعادة المحاولة'),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final results = filteredActivities;

    if (results.isEmpty) {
      return RefreshIndicator(
        onRefresh: loadActivities,
        color: _green,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const SizedBox(height: 85),
            Icon(
              Icons.search_off_rounded,
              size: 65,
              color: _green.withAlpha(130),
            ),
            const SizedBox(height: 16),
            Text(
              tr(
                'Aucune activité trouvée.',
                'No activities found.',
                'لم يتم العثور على أنشطة.',
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _textDark,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              tr(
                'Essayez une autre recherche.',
                'Try another search.',
                'جرّب البحث بكلمات أخرى.',
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _textGrey,
                fontSize: 13,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: loadActivities,
      color: _green,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 5, 16, 25),
        itemCount: results.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.only(
                left: 2,
                right: 2,
                top: 5,
                bottom: 14,
              ),
              child: Row(
                children: [
                  Text(
                    tr(
                      'Activités disponibles',
                      'Available activities',
                      'الأنشطة المتاحة',
                    ),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: _textDark,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: _greenLight,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${results.length} ${tr('résultat(s)', 'result(s)', 'نتيجة')}',
                      style: const TextStyle(
                        color: _green,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          final activity = results[index - 1];

          final title = (activity['titre'] ??
                  tr('Activité', 'Activity', 'نشاط'))
              .toString();

          final city = _cityName(activity['city']);
          final category = _categoryName(activity['category']);
          final date = _formatDate(activity['date_debut']);
          final places =
              activity['nombre_places']?.toString() ?? '0';

          return _buildActivityCard(
            activity: activity,
            title: title,
            city: city,
            category: category,
            date: date,
            places: places,
          );
        },
      ),
    );
  }

  Widget _buildActivityCard({
    required dynamic activity,
    required String title,
    required String city,
    required String category,
    required String date,
    required String places,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => openDetails(activity),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  _activityImage(activity, height: 185),
                  if (category.isNotEmpty)
                    Positioned(
                      top: 13,
                      left: isArabic ? null : 13,
                      right: isArabic ? 13 : null,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(240),
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _categoryIcon(category),
                              size: 15,
                              color: _green,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              category,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: _textDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 15, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        height: 1.35,
                        fontWeight: FontWeight.bold,
                        color: _textDark,
                      ),
                    ),
                    const SizedBox(height: 13),
                    if (city.isNotEmpty)
                      _infoRow(Icons.location_on_outlined, city),
                    _infoRow(Icons.calendar_today_outlined, date),
                    _infoRow(
                      Icons.people_outline_rounded,
                      tr(
                        '$places places',
                        '$places places',
                        '$places أماكن',
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      height: 1,
                      color: const Color(0xFFF0F2EF),
                    ),
                    const SizedBox(height: 13),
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
                              color: _green,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(7),
                          decoration: const BoxDecoration(
                            color: _greenLight,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isArabic
                                ? Icons.arrow_back_rounded
                                : Icons.arrow_forward_rounded,
                            color: _green,
                            size: 18,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        children: [
          Icon(icon, size: 17, color: _green),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: _textGrey,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
