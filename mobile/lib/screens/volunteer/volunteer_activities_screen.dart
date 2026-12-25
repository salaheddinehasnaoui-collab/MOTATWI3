import 'package:flutter/material.dart';

import '../../models/activity_model.dart';
import '../../services/api_service.dart';
import '../../widgets/volunteer/volunteer_activity_list_card.dart';
import 'volunteer_activity_details_screen.dart';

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
  List<ActivityModel> activities = [];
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

        List<dynamic> rawActivities = [];

        if (response is Map && response['data'] is List) {
          rawActivities = response['data'];
        } else if (response is List) {
          rawActivities = response;
        }

        final loadedActivities = rawActivities
            .where((item) => item is Map)
            .map(
              (item) => ActivityModel.fromJson(
                Map<String, dynamic>.from(item as Map),
              ),
            )
            .toList();

        final categoryNames = <String>{allCategoryLabel};

        for (final activity in loadedActivities) {
          final name = activity.localizedCategoryName(
            widget.selectedLanguage,
          );

          if (name.isNotEmpty) {
            categoryNames.add(name);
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

  List<ActivityModel> get filteredActivities {
    return activities.where((activity) {
      final title = activity.titre.toLowerCase();
      final city = activity
          .localizedCityName(widget.selectedLanguage)
          .toLowerCase();
      final category = activity.localizedCategoryName(
        widget.selectedLanguage,
      );
      final query = searchQuery.toLowerCase().trim();

      final matchesSearch =
          title.contains(query) || city.contains(query);

      final matchesCategory =
          selectedCategory == allCategoryLabel ||
              category == selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();
  }

  void openDetails(ActivityModel activity) {
    if (activity.id == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VolunteerActivityDetailsScreen(
          activityId: activity.id.toString(),
          selectedLanguage: widget.selectedLanguage,
          initialActivity: activity.toJson(),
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
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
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
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: _textDark,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            tr(
              'Chaque geste compte. Faites la différence.',
              'Every action matters. Make a difference.',
              'كل مساهمة تصنع الفرق.',
            ),
            style: const TextStyle(
              fontSize: 12,
              color: _textGrey,
            ),
          ),
          const SizedBox(height: 10),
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
                  vertical: 12,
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
      height: 54,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 7,
        ),
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 7),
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
            visualDensity: const VisualDensity(horizontal: -1, vertical: -1),
            materialTapTargetSize: MaterialTapTargetSize.padded,
            labelPadding: const EdgeInsets.symmetric(horizontal: 9),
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

          return VolunteerActivityListCard(
            activity: activity,
            language: widget.selectedLanguage,
            onTap: () => openDetails(activity),
          );
        },
      ),
    );
  }
}