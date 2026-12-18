
import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../../theme/app_colors.dart';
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
  State<VolunteerHomeScreen> createState() =>
      _VolunteerHomeScreenState();
}

class _VolunteerHomeScreenState extends State<VolunteerHomeScreen> {
  int selectedIndex = 0;

  bool get isArabic => widget.selectedLanguage == 'العربية';
  bool get isEnglish => widget.selectedLanguage == 'English';

  String tr(String fr, String en, String ar) {
    if (isArabic) return ar;
    if (isEnglish) return en;
    return fr;
  }

  late final List<Widget> pages = [
    VolunteerHomeContent(
      selectedLanguage: widget.selectedLanguage,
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

  List<String> get titles => [
    'MOTATWI3',
    tr('Activités', 'Activities', 'الأنشطة'),
    tr('Mes candidatures', 'My applications', 'طلباتي'),
    tr('Favoris', 'Favorites', 'المفضلة'),
    tr('Messages', 'Messages', 'الرسائل'),
    tr('Mon profil', 'My profile', 'ملفي الشخصي'),
  ];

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
      textDirection:
      isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          foregroundColor: Colors.white,
          title: Text(
            titles[selectedIndex],
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: AppColors.primary,
          elevation: 0,
        ),
        body: IndexedStack(
          index: selectedIndex,
          children: pages,
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: selectedIndex,
          backgroundColor: Colors.white,
          indicatorColor:
          AppColors.primary.withValues(alpha: 0.12),
          onDestinationSelected: (index) {
            setState(() {
              selectedIndex = index;
            });
          },
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home),
              label: tr('Accueil', 'Home', 'الرئيسية'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.volunteer_activism_outlined),
              selectedIcon: const Icon(Icons.volunteer_activism),
              label: tr('Activités', 'Activities', 'الأنشطة'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.assignment_outlined),
              selectedIcon: const Icon(Icons.assignment),
              label: tr('Candidatures', 'Applications', 'الطلبات'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.favorite_border),
              selectedIcon: const Icon(Icons.favorite),
              label: tr('Favoris', 'Favorites', 'المفضلة'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.chat_outlined),
              selectedIcon: const Icon(Icons.chat),
              label: tr('Messages', 'Messages', 'الرسائل'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.person_outline),
              selectedIcon: const Icon(Icons.person),
              label: tr('Profil', 'Profile', 'الملف الشخصي'),
            ),
          ],
        ),
      ),
    ),
    );
  }
}

// ============================================================
// DASHBOARD DU BENEVOLE
// ============================================================

class VolunteerHomeContent extends StatefulWidget {
  final String selectedLanguage;

  const VolunteerHomeContent({
    super.key,
    this.selectedLanguage = 'Français',
  });

  @override
  State<VolunteerHomeContent> createState() =>
      _VolunteerHomeContentState();
}

class _VolunteerHomeContentState
    extends State<VolunteerHomeContent> {
  bool isLoading = true;

  String volunteerName = '';
  String cityName = '';

  int totalApplications = 0;
  int acceptedApplications = 0;

  List<Map<String, dynamic>> recentActivities = [];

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
    loadDashboard();
  }

  // ------------------------------------------------------------
  // EXTRAIRE UNE LISTE DEPUIS LES REPONSES API
  // ------------------------------------------------------------

  List<Map<String, dynamic>> extractList(
      dynamic data,
      String key,
      ) {
    dynamic result;

    if (data is Map) {
      result = data[key];

      // Support pagination Laravel:
      // { applications: { data: [...] } }
      if (result is Map) {
        result = result['data'] ?? result['items'];
      }

      // Support direct pagination:
      // { data: [...] }
      if (result == null && data['data'] is List) {
        result = data['data'];
      }
    } else if (data is List) {
      result = data;
    }

    if (result is! List) return [];

    return result
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  // ------------------------------------------------------------
  // CHARGER LE NOM ET LA VILLE
  // ------------------------------------------------------------

  void readVolunteer(dynamic data) {
    if (data is! Map) return;

    final user = data['user'] ??
        data['volunteer'] ??
        data['profile'] ??
        data;

    if (user is! Map) return;

    final firstName =
        user['prenom']?.toString() ?? '';
    final lastName =
        user['nom']?.toString() ?? '';

    String name = '$firstName $lastName'.trim();

    if (name.isEmpty) {
      name = user['name']?.toString() ??
          user['nom_complet']?.toString() ??
          '';
    }

    if (name.isNotEmpty) {
      volunteerName = name;
    }

    final city = user['city'] ?? user['ville'];

    if (city is Map) {
      cityName = cityNameFromMap(city);
    } else if (user['city_name'] != null) {
      cityName = user['city_name'].toString();
    } else if (user['ville_nom'] != null) {
      cityName = user['ville_nom'].toString();
    }
  }

  String cityNameFromMap(Map city) {
    if (isArabic) {
      return city['nom_ar']?.toString() ??
          city['nom_fr']?.toString() ??
          '';
    }

    if (isEnglish) {
      return city['nom_en']?.toString() ??
          city['nom_fr']?.toString() ??
          '';
    }

    return city['nom_fr']?.toString() ??
        city['nom_en']?.toString() ??
        '';
  }

  // ------------------------------------------------------------
  // CHARGER LES DONNEES DU DASHBOARD
  // ------------------------------------------------------------

  Future<void> loadDashboard() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
    });

    try {
      final responses = await Future.wait([
        ApiService.get('profile'),
        ApiService.get('my-applications'),
        ApiService.get('activities'),
      ]);

      if (!mounted) return;

      // PROFIL
      final profileResponse = responses[0];

      if (profileResponse['success'] == true) {
        readVolunteer(profileResponse['data']);
      }

      // CANDIDATURES
      final applicationsResponse = responses[1];

      if (applicationsResponse['success'] == true) {
        final applications = extractList(
          applicationsResponse['data'],
          'applications',
        );

        totalApplications = applications.length;

        acceptedApplications = applications.where((application) {
          final status = application['statut'] ??
              application['status'];

          return status?.toString().toLowerCase() == 'accepted';
        }).length;
      }

      // ACTIVITES RECENTES
      final activitiesResponse = responses[2];

      if (activitiesResponse['success'] == true) {
        final activities = extractList(
          activitiesResponse['data'],
          'activities',
        );

        recentActivities = activities.take(4).toList();
      }
    } catch (e) {
      debugPrint('Dashboard error: $e');
    }

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });
  }

  // ------------------------------------------------------------
  // NOM DE L'ACTIVITE
  // ------------------------------------------------------------

  String activityName(Map<String, dynamic> activity) {
    if (isArabic) {
      return activity['nom_ar']?.toString() ??
          activity['titre_ar']?.toString() ??
          activity['titre']?.toString() ??
          activity['title']?.toString() ??
          activity['nom_fr']?.toString() ??
          tr('Activité', 'Activity', 'نشاط');
    }

    if (isEnglish) {
      return activity['nom_en']?.toString() ??
          activity['titre_en']?.toString() ??
          activity['titre']?.toString() ??
          activity['title']?.toString() ??
          activity['nom_fr']?.toString() ??
          tr('Activité', 'Activity', 'نشاط');
    }

    return activity['nom_fr']?.toString() ??
        activity['titre']?.toString() ??
        activity['title']?.toString() ??
        activity['nom_en']?.toString() ??
        tr('Activité', 'Activity', 'نشاط');
  }

  String activityCity(Map<String, dynamic> activity) {
    final city = activity['city'] ?? activity['ville'];

    if (city is Map) {
      return cityNameFromMap(city);
    }

    return activity['city_name']?.toString() ??
        activity['ville_nom']?.toString() ??
        '';
  }

  // ------------------------------------------------------------
  // BUILD
  // ------------------------------------------------------------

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
      textDirection:
      isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: isLoading
          ? const Center(
        child: CircularProgressIndicator(
          color: AppColors.primary,
        ),
      )
          : RefreshIndicator(
        color: AppColors.primary,
        onRefresh: loadDashboard,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildWelcomeCard(),

              const SizedBox(height: 25),

              Text(
                tr(
                  'Mon engagement',
                  'My commitment',
                  'مساهمتي',
                ),
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkGreen,
                ),
              ),

              const SizedBox(height: 14),

              Row(
                children: [
                  Expanded(
                    child: statCard(
                      icon: Icons.assignment_outlined,
                      value: totalApplications.toString(),
                      label: tr(
                        'Candidatures',
                        'Applications',
                        'الطلبات',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: statCard(
                      icon: Icons.check_circle_outline,
                      value: acceptedApplications.toString(),
                      label: tr(
                        'Acceptées',
                        'Accepted',
                        'المقبولة',
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              Row(
                mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      tr(
                        'Activités récentes',
                        'Recent activities',
                        'الأنشطة الأخيرة',
                      ),
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkGreen,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      // La navigation vers Activités
                      // sera gérée par le parent.
                    },
                    child: Text(
                      tr('Récents', 'Recent', 'الأخيرة'),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              if (recentActivities.isEmpty)
                emptyActivities()
              else
                ...recentActivities.map(
                      (activity) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: activityCard(activity),
                  ),
                ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    ),
    );
  }

  // ------------------------------------------------------------
  // CARTE DE BIENVENUE
  // ------------------------------------------------------------

  Widget buildWelcomeCard() {
    final displayName = volunteerName.isEmpty
        ? tr('Bénévole', 'Volunteer', 'متطوع')
        : volunteerName;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tr(
              'Bonjour $displayName 👋',
              'Hello $displayName 👋',
              'مرحباً $displayName 👋',
            ),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            tr(
              'Chaque geste compte. Continuez à faire '
                  'la différence avec MOTATWI3 !',
              'Every action counts. Keep making '
                  'a difference with MOTATWI3!',
              'كل خطوة مهمة. واصل إحداث الفرق '
                  'مع MOTATWI3!',
            ),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              height: 1.5,
            ),
          ),

          if (cityName.isNotEmpty) ...[
            const SizedBox(height: 15),
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  color: Colors.white,
                  size: 18,
                ),
                const SizedBox(width: 5),
                Text(
                  cityName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // STATISTIQUES
  // ------------------------------------------------------------

  Widget statCard({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: AppColors.primary,
            size: 28,
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: AppColors.darkGreen,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // ACTIVITES
  // ------------------------------------------------------------

  Widget activityCard(Map<String, dynamic> activity) {
    final title = activityName(activity);
    final location = activityCity(activity);

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor:
            AppColors.primary.withValues(alpha: 0.10),
            child: const Icon(
              Icons.volunteer_activism,
              color: AppColors.primary,
            ),
          ),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkGreen,
                  ),
                ),

                if (location.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 15,
                        color: AppColors.secondaryText,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          location,
                          style: const TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // AUCUNE ACTIVITE
  // ------------------------------------------------------------

  Widget emptyActivities() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.event_busy_outlined,
            size: 45,
            color: AppColors.secondaryText,
          ),
          const SizedBox(height: 12),
          Text(
            tr(
              'Aucune activité disponible pour le moment.',
              'No activities available at the moment.',
              'لا توجد أنشطة متاحة حالياً.',
            ),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}
