
import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import 'volunteer_activities_screen.dart';
import 'volunteer_applications_screen.dart';
import 'volunteer_favorites_screen.dart';
import 'volunteer_messages_screen.dart';
import 'volunteer_profile_screen.dart';

class VolunteerHomeScreen extends StatefulWidget {
  final String selectedLanguage;

  const VolunteerHomeScreen({
    super.key,
    this.selectedLanguage = 'Français',
  });

  @override
  State<VolunteerHomeScreen> createState() => _VolunteerHomeScreenState();
}

class _VolunteerHomeScreenState extends State<VolunteerHomeScreen> {
  int selectedIndex = 0;

  bool get isArabic => widget.selectedLanguage == 'العربية';

  String tr(String fr, String en, String ar) {
    if (widget.selectedLanguage == 'English') return en;
    if (isArabic) return ar;
    return fr;
  }

  List<Widget> get pages => [
        VolunteerHomeContent(
          selectedLanguage: widget.selectedLanguage,
          onOpenActivities: () {
            setState(() => selectedIndex = 1);
          },
          onOpenApplications: () {
            setState(() => selectedIndex = 2);
          },
        ),
        VolunteerActivitiesScreen(
          selectedLanguage: widget.selectedLanguage,
        ),
        VolunteerApplicationsScreen(
          selectedLanguage: widget.selectedLanguage,
        ),
        VolunteerFavoritesScreen(
          selectedLanguage: widget.selectedLanguage,
        ),
        VolunteerMessagesScreen(
          selectedLanguage: widget.selectedLanguage,
        ),
        VolunteerProfileScreen(
          selectedLanguage: widget.selectedLanguage,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F8F4),
        body: IndexedStack(
          index: selectedIndex,
          children: pages,
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: (index) {
            setState(() => selectedIndex = index);
          },
          backgroundColor: Colors.white,
          indicatorColor: const Color(0xFFE2F1E8),
          elevation: 8,
          height: 68,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home_rounded),
              label: tr('Accueil', 'Home', 'الرئيسية'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.volunteer_activism_outlined),
              selectedIcon: const Icon(Icons.volunteer_activism_rounded),
              label: tr('Activités', 'Activities', 'الأنشطة'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.assignment_outlined),
              selectedIcon: const Icon(Icons.assignment_rounded),
              label: tr('Candidatures', 'Applications', 'طلباتي'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.favorite_border_rounded),
              selectedIcon: const Icon(Icons.favorite_rounded),
              label: tr('Favoris', 'Favorites', 'المفضلة'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.chat_bubble_outline_rounded),
              selectedIcon: const Icon(Icons.chat_bubble_rounded),
              label: tr('Messages', 'Messages', 'الرسائل'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.person_outline_rounded),
              selectedIcon: const Icon(Icons.person_rounded),
              label: tr('Profil', 'Profile', 'الملف الشخصي'),
            ),
          ],
        ),
      ),
    );
  }
}

class VolunteerHomeContent extends StatefulWidget {
  final String selectedLanguage;
  final VoidCallback onOpenActivities;
  final VoidCallback onOpenApplications;

  const VolunteerHomeContent({
    super.key,
    required this.selectedLanguage,
    required this.onOpenActivities,
    required this.onOpenApplications,
  });

  @override
  State<VolunteerHomeContent> createState() =>
      _VolunteerHomeContentState();
}

class _VolunteerHomeContentState extends State<VolunteerHomeContent> {
  bool loading = true;

  String firstName = '';
  String lastName = '';
  String city = '';

  int totalApplications = 0;
  int acceptedApplications = 0;

  List<dynamic> recentActivities = [];

  bool get isArabic => widget.selectedLanguage == 'العربية';

  String tr(String fr, String en, String ar) {
    if (widget.selectedLanguage == 'English') return en;
    if (isArabic) return ar;
    return fr;
  }

  @override
  void initState() {
    super.initState();
    loadDashboard();
  }

  List<dynamic> extractList(dynamic value) {
    if (value is List) return value;

    if (value is Map) {
      if (value['data'] is List) return value['data'];
      if (value['activities'] is List) return value['activities'];
      if (value['applications'] is List) return value['applications'];
    }

    return [];
  }

  String localizedValue(dynamic value) {
    if (value is! Map) return '';

    if (isArabic) {
      return (value['nom_ar'] ??
              value['name_ar'] ??
              value['nom_fr'] ??
              value['name'] ??
              '')
          .toString();
    }

    if (widget.selectedLanguage == 'English') {
      return (value['nom_en'] ??
              value['name_en'] ??
              value['nom_fr'] ??
              value['name'] ??
              '')
          .toString();
    }

    return (value['nom_fr'] ?? value['name_fr'] ?? value['name'] ?? '')
        .toString();
  }

  void readVolunteer(dynamic data) {
    if (data is! Map) return;

    final user = data['user'] is Map ? data['user'] : data;
    final profile = data['volunteer'] is Map ? data['volunteer'] : user;

    firstName = (user['prenom'] ??
            user['first_name'] ??
            user['name'] ??
            '')
        .toString();

    lastName = (user['nom'] ?? user['last_name'] ?? '').toString();

    final cityData = profile['city'] ?? profile['ville'];

    if (cityData is Map) {
      city = localizedValue(cityData);
    } else {
      city = (profile['city_name'] ?? profile['ville_name'] ?? '')
          .toString();
    }
  }

  Future<void> loadDashboard() async {
    if (mounted) {
      setState(() => loading = true);
    }

    try {
      final results = await Future.wait([
        ApiService.get('profile'),
        ApiService.get('my-applications'),
        ApiService.get('activities'),
      ]);

      if (!mounted) return;

      final profileResponse = results[0];
      final applicationsResponse = results[1];
      final activitiesResponse = results[2];

      if (profileResponse['success'] == true) {
        readVolunteer(profileResponse['data']);
      }

      if (applicationsResponse['success'] == true) {
        final applications = extractList(applicationsResponse['data']);

        totalApplications = applications.length;

        acceptedApplications = applications.where((application) {
          if (application is! Map) return false;

          final status =
              (application['statut'] ?? application['status'] ?? '')
                  .toString()
                  .toLowerCase();

          return status == 'accepted';
        }).length;
      }

      if (activitiesResponse['success'] == true) {
        final activities = extractList(activitiesResponse['data']);
        recentActivities = activities.take(4).toList();
      }
    } catch (e) {
      debugPrint('Dashboard error: $e');
    }

    if (mounted) {
      setState(() => loading = false);
    }
  }

  String activityTitle(dynamic activity) {
    if (activity is! Map) {
      return tr('Activité', 'Activity', 'نشاط');
    }

    return (activity['titre'] ??
            activity['title'] ??
            tr('Activité', 'Activity', 'نشاط'))
        .toString();
  }

  String activityCity(dynamic activity) {
    if (activity is! Map) return '';

    final cityData = activity['city'] ?? activity['ville'];

    if (cityData is Map) {
      return localizedValue(cityData);
    }

    return (activity['city_name'] ?? activity['ville_name'] ?? '')
        .toString();
  }

  String activityCategory(dynamic activity) {
    if (activity is! Map) return '';

    final category = activity['category'] ?? activity['categorie'];

    if (category is Map) {
      return localizedValue(category);
    }

    return '';
  }

  @override
  Widget build(BuildContext context) {
    final fullName = '$firstName $lastName'.trim();

    final displayName = fullName.isEmpty
        ? tr('Bénévole', 'Volunteer', 'متطوع')
        : fullName;

    return RefreshIndicator(
      color: const Color(0xFF237A57),
      onRefresh: loadDashboard,
      child: loading
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(
                  height: 350,
                  child: Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF237A57),
                    ),
                  ),
                ),
              ],
            )
          : ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              children: [
                _buildWelcomeHeader(displayName),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 22, 18, 28),
                  child: Column(
                    children: [
                      _buildSectionHeader(
                        tr('Mon activité', 'My activity', 'نشاطي'),
                        tr(
                          'Voir mes candidatures',
                          'My applications',
                          'طلباتي',
                        ),
                        widget.onOpenApplications,
                      ),
                      const SizedBox(height: 12),
                      _buildStatistics(),
                      const SizedBox(height: 25),
                      _buildSectionHeader(
                        tr(
                          'Activités récentes',
                          'Recent activities',
                          'الأنشطة الأخيرة',
                        ),
                        tr('Voir tout', 'See all', 'عرض الكل'),
                        widget.onOpenActivities,
                      ),
                      const SizedBox(height: 12),
                      if (recentActivities.isEmpty)
                        _buildEmptyActivities()
                      else
                        ...recentActivities.map(_buildActivityCard),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildWelcomeHeader(String name) {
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
      child: Stack(
        children: [
          Positioned(
            right: -8,
            bottom: -20,
            child: Icon(
              Icons.volunteer_activism_rounded,
              size: 105,
              color: Colors.white.withOpacity(0.10),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      tr('Accueil', 'Home', 'الرئيسية'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: tr('Actualiser', 'Refresh', 'تحديث'),
                    onPressed: loadDashboard,
                    icon: const Icon(
                      Icons.refresh_rounded,
                      color: Colors.white,
                      size: 23,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.16),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  tr(
                    'ESPACE BÉNÉVOLE',
                    'VOLUNTEER SPACE',
                    'فضاء المتطوع',
                  ),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
              ),
              const SizedBox(height: 13),
              Text(
                '${tr('Bonjour', 'Hello', 'مرحبا')} $name 👋',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                tr(
                  'Prêt à faire la différence aujourd’hui ?',
                  'Ready to make a difference today?',
                  'هل أنت مستعد لإحداث فرق اليوم؟',
                ),
                style: TextStyle(
                  color: Colors.white.withOpacity(0.85),
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
              if (city.isNotEmpty) ...[
                const SizedBox(height: 13),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_rounded,
                      color: Color(0xFFFFD19C),
                      size: 17,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      city,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(
    String title,
    String action,
    VoidCallback onTap,
  ) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: Color(0xFF183C2D),
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(
            foregroundColor: const Color(0xFF237A57),
            padding: const EdgeInsets.symmetric(horizontal: 5),
          ),
          child: Text(
            action,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatistics() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            icon: Icons.assignment_outlined,
            value: totalApplications.toString(),
            label: tr('Candidatures', 'Applications', 'الترشيحات'),
            color: const Color(0xFF237A57),
            onTap: widget.onOpenApplications,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            icon: Icons.check_circle_outline_rounded,
            value: acceptedApplications.toString(),
            label: tr('Acceptées', 'Accepted', 'مقبولة'),
            color: const Color(0xFFD98A3A),
            onTap: widget.onOpenApplications,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0xFFE9EEE9),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.11),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: color, size: 21),
              ),
              const SizedBox(height: 15),
              Text(
                value,
                style: const TextStyle(
                  color: Color(0xFF183C2D),
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFF77827B),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActivityCard(dynamic activity) {
    final title = activityTitle(activity);
    final cityName = activityCity(activity);
    final category = activityCategory(activity);

    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE9EEE9),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F3EC),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.volunteer_activism_rounded,
              color: Color(0xFF237A57),
              size: 23,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (category.isNotEmpty) ...[
                  Text(
                    category,
                    style: const TextStyle(
                      color: Color(0xFF237A57),
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF183C2D),
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (cityName.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 13,
                        color: Color(0xFF8A968E),
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          cityName,
                          style: const TextStyle(
                            color: Color(0xFF8A968E),
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const Icon(
            Icons.arrow_forward_ios_rounded,
            size: 14,
            color: Color(0xFF9BA69F),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyActivities() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: 28,
        horizontal: 20,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFE9EEE9),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: const BoxDecoration(
              color: Color(0xFFE8F3EC),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.event_available_rounded,
              color: Color(0xFF237A57),
              size: 27,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            tr(
              'Aucune activité disponible',
              'No activities available',
              'لا توجد أنشطة متاحة',
            ),
            style: const TextStyle(
              color: Color(0xFF183C2D),
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            tr(
              'Les nouvelles activités apparaîtront ici.',
              'New activities will appear here.',
              'ستظهر الأنشطة الجديدة هنا.',
            ),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF8A968E),
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: widget.onOpenActivities,
            child: Text(
              tr(
                'Découvrir les activités',
                'Explore activities',
                'اكتشف الأنشطة',
              ),
              style: const TextStyle(
                color: Color(0xFF237A57),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
