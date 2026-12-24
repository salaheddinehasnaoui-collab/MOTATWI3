import 'package:flutter/material.dart';

import '../../models/activity_model.dart';
import '../../models/application_model.dart';
import '../../models/user_model.dart';
import '../../models/volunteer_profile_model.dart';
import '../../services/api_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/common/empty_state_widget.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/volunteer/volunteer_activity_card.dart';
import '../../widgets/volunteer/volunteer_stat_card.dart';

import 'volunteer_activities_screen.dart';
import 'volunteer_applications_screen.dart';
import 'volunteer_favorites_screen.dart';
import 'volunteer_messages_screen.dart';
import 'volunteer_profile_screen.dart';

class VolunteerHomeScreen extends StatefulWidget {
  final String selectedLanguage;

  const VolunteerHomeScreen({super.key, this.selectedLanguage = 'Français'});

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
    VolunteerActivitiesScreen(selectedLanguage: widget.selectedLanguage),
    VolunteerApplicationsScreen(selectedLanguage: widget.selectedLanguage),
    VolunteerFavoritesScreen(selectedLanguage: widget.selectedLanguage),
    VolunteerMessagesScreen(selectedLanguage: widget.selectedLanguage),
    VolunteerProfileScreen(selectedLanguage: widget.selectedLanguage),
  ];

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: IndexedStack(index: selectedIndex, children: pages),
        bottomNavigationBar: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: (index) {
            setState(() => selectedIndex = index);
          },
          backgroundColor: AppColors.surface,
          indicatorColor: AppColors.primaryLight,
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
  State<VolunteerHomeContent> createState() => _VolunteerHomeContentState();
}

class _VolunteerHomeContentState extends State<VolunteerHomeContent> {
  bool loading = true;
  bool hasError = false;

  String firstName = '';
  String lastName = '';
  String city = '';

  int totalApplications = 0;
  int acceptedApplications = 0;

  List<ActivityModel> recentActivities = [];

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

  Map<String, dynamic>? _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return null;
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
    final responseData = _asMap(data);
    if (responseData == null) return;

    final userData = _asMap(responseData['user']) ?? responseData;
    final profileData =
        _asMap(responseData['profile']) ??
        _asMap(responseData['volunteer']) ??
        userData;
    final user = UserModel.fromJson(userData);
    final profile = VolunteerProfileModel.fromJson(profileData);

    firstName = user.prenom;
    lastName = user.nom;

    final cityData = profile.city ?? profileData['ville'];

    if (cityData is Map) {
      city = localizedValue(cityData);
    } else {
      city = (profileData['city_name'] ?? profileData['ville_name'] ?? '')
          .toString();
    }
  }

  Future<void> loadDashboard() async {
    if (!mounted) return;

    setState(() {
      loading = true;
      hasError = false;
    });

    try {
      final results = await Future.wait([
        ApiService.get('volunteer/profile'),
        ApiService.get('my-applications'),
        ApiService.get('activities'),
      ]);

      if (!mounted) return;

      final profileResponse = results[0];
      final applicationsResponse = results[1];
      final activitiesResponse = results[2];
      hasError = results.any((response) => response['success'] != true);

      if (profileResponse['success'] == true) {
        readVolunteer(profileResponse['data']);
      }

      if (applicationsResponse['success'] == true) {
        final applications = extractList(applicationsResponse['data'])
            .whereType<Map>()
            .map(
              (application) => ApplicationModel.fromJson(
                Map<String, dynamic>.from(application),
              ),
            )
            .toList();

        totalApplications = applications.length;
        acceptedApplications = applications
            .where((application) => application.isAccepted)
            .length;
      }

      if (activitiesResponse['success'] == true) {
        final activities = extractList(activitiesResponse['data']);

        recentActivities = activities
            .whereType<Map>()
            .take(4)
            .map(
              (activity) =>
                  ActivityModel.fromJson(Map<String, dynamic>.from(activity)),
            )
            .toList();
      }
    } catch (e) {
      debugPrint('Dashboard error: $e');

      if (mounted) {
        setState(() => hasError = true);
      }
    }

    if (mounted) {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fullName = '$firstName $lastName'.trim();

    final displayName = fullName.isEmpty
        ? tr('Bénévole', 'Volunteer', 'متطوع')
        : fullName;

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: loadDashboard,
      child: loading
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(
                  height: 350,
                  child: Center(
                    child: LoadingWidget(
                      message: tr(
                        'Chargement...',
                        'Loading...',
                        'جاري التحميل...',
                      ),
                    ),
                  ),
                ),
              ],
            )
          : hasError
          ? _buildErrorState()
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
                        ...recentActivities.map(
                          (activity) => Padding(
                            padding: const EdgeInsets.only(bottom: 11),
                            child: VolunteerActivityCard(
                              activity: activity,
                              language: widget.selectedLanguage,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildErrorState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(
          height: 420,
          child: AppErrorWidget(
            message: tr(
              'Impossible de charger les données',
              'Unable to load data',
              'تعذر تحميل البيانات',
            ),
            retryText: tr('Réessayer', 'Try again', 'إعادة المحاولة'),
            onRetry: loadDashboard,
          ),
        ),
      ],
    );
  }

  Widget _buildWelcomeHeader(String name) {
    final safeTop = MediaQuery.of(context).padding.top;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(22, safeTop + 16, 22, 27),
      decoration: const BoxDecoration(
        gradient: AppColors.primaryGradient,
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
              color: Colors.white.withValues(alpha: 0.10),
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
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  tr('ESPACE BÉNÉVOLE', 'VOLUNTEER SPACE', 'فضاء المتطوع'),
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
                  color: Colors.white.withValues(alpha: 0.85),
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

  Widget _buildSectionHeader(String title, String action, VoidCallback onTap) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: AppColors.darkGreen,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.primary,
            padding: const EdgeInsets.symmetric(horizontal: 5),
          ),
          child: Text(
            action,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }

  Widget _buildStatistics() {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: widget.onOpenApplications,
            child: VolunteerStatCard(
              title: tr('Candidatures', 'Applications', 'الترشيحات'),
              value: totalApplications.toString(),
              icon: Icons.assignment_outlined,
              color: AppColors.primary,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: GestureDetector(
            onTap: widget.onOpenApplications,
            child: VolunteerStatCard(
              title: tr('Acceptées', 'Accepted', 'مقبولة'),
              value: acceptedApplications.toString(),
              icon: Icons.check_circle_outline_rounded,
              color: AppColors.accent,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyActivities() {
    return EmptyStateWidget(
      title: tr(
        'Aucune activité disponible',
        'No activities available',
        'لا توجد أنشطة متاحة',
      ),
      message: tr(
        'Les nouvelles activités apparaîtront ici.',
        'New activities will appear here.',
        'ستظهر الأنشطة الجديدة هنا.',
      ),
      icon: Icons.event_available_rounded,
      actionText: tr(
        'Découvrir les activités',
        'Explore activities',
        'اكتشف الأنشطة',
      ),
      onAction: widget.onOpenActivities,
    );
  }
}
