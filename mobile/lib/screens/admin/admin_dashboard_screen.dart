
import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../../theme/app_colors.dart';
import 'admin_users_screen.dart';
import 'admin_associations_screen.dart';
import 'admin_activities_screen.dart';
import 'admin_profile_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  final String selectedLanguage;

  const AdminDashboardScreen({
    super.key,
    this.selectedLanguage = 'Français',
  });

  @override
  State<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int selectedIndex = 0;

  bool get isArabic => widget.selectedLanguage == 'العربية';
  bool get isEnglish => widget.selectedLanguage == 'English';

  String tr(String fr, String en, String ar) {
    if (isArabic) return ar;
    if (isEnglish) return en;
    return fr;
  }

  @override
  Widget build(BuildContext context) {
    final titles = [
      tr('Tableau de bord', 'Dashboard', 'لوحة التحكم'),
      tr('Utilisateurs', 'Users', 'المستخدمون'),
      tr('Associations', 'Associations', 'الجمعيات'),
      tr('Activités', 'Activities', 'الأنشطة'),
      tr('Profil', 'Profile', 'الملف الشخصي'),
    ];

    final screens = [
      AdminHomeContent(
        selectedLanguage: widget.selectedLanguage,
      ),
      AdminUsersScreen(
        selectedLanguage: widget.selectedLanguage,
      ),
      AdminAssociationsScreen(
        selectedLanguage: widget.selectedLanguage,
      ),
      AdminActivitiesScreen(
        selectedLanguage: widget.selectedLanguage,
      ),
      AdminProfileScreen(
        selectedLanguage: widget.selectedLanguage,
      ),
    ];

    final destinations = [
      NavigationDestination(
        icon: const Icon(Icons.dashboard_outlined),
        selectedIcon: const Icon(Icons.dashboard),
        label: tr('Accueil', 'Home', 'الرئيسية'),
      ),
      NavigationDestination(
        icon: const Icon(Icons.people_outline),
        selectedIcon: const Icon(Icons.people),
        label: tr('Utilisateurs', 'Users', 'المستخدمون'),
      ),
      NavigationDestination(
        icon: const Icon(Icons.apartment_outlined),
        selectedIcon: const Icon(Icons.apartment),
        label: tr('Associations', 'Associations', 'الجمعيات'),
      ),
      NavigationDestination(
        icon: const Icon(Icons.event_outlined),
        selectedIcon: const Icon(Icons.event),
        label: tr('Activités', 'Activities', 'الأنشطة'),
      ),
      NavigationDestination(
        icon: const Icon(Icons.person_outline),
        selectedIcon: const Icon(Icons.person),
        label: tr('Profil', 'Profile', 'الملف الشخصي'),
      ),
    ];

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
            titles[selectedIndex],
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
        body: IndexedStack(
          index: selectedIndex,
          children: screens,
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: (index) {
            setState(() {
              selectedIndex = index;
            });
          },
          backgroundColor: Colors.white,
          indicatorColor: AppColors.primary.withValues(alpha: 0.12),
          destinations: destinations,
        ),
      ),
    ),
    );
  }
}

// =====================================================
// ADMIN HOME CONTENT
// =====================================================

class AdminHomeContent extends StatefulWidget {
  final String selectedLanguage;

  const AdminHomeContent({
    super.key,
    this.selectedLanguage = 'Français',
  });

  @override
  State<AdminHomeContent> createState() =>
      _AdminHomeContentState();
}

class _AdminHomeContentState extends State<AdminHomeContent> {
  bool isLoading = true;
  String? errorMessage;

  Map<String, dynamic> dashboard = {};

  bool get isArabic => widget.selectedLanguage == 'العربية';
  bool get isEnglish => widget.selectedLanguage == 'English';

  String tr(String fr, String en, String ar) {
    if (isArabic) return ar;
    if (isEnglish) return en;
    return fr;
  }

  Map<String, dynamic> asMap(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }

    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }

    return {};
  }

  List<dynamic> asList(dynamic value) {
    if (value is List) return value;
    return [];
  }

  int number(dynamic value) {
    if (value is num) return value.toInt();

    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  @override
  void initState() {
    super.initState();
    loadDashboard();
  }

  Future<void> loadDashboard() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await ApiService.get('admin/dashboard');

      if (!mounted) return;

      if (response['success'] == true) {
        final data = asMap(response['data']);
        final nestedData = asMap(data['data']);

        final result = asMap(
          data['dashboard'] ??
              nestedData['dashboard'] ??
              data['data'] ??
              data,
        );

        setState(() {
          dashboard = result;
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = response['message']?.toString() ??
              tr(
                'Impossible de charger le tableau de bord.',
                'Unable to load the dashboard.',
                'تعذر تحميل لوحة التحكم.',
              );

          isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = tr(
          'Une erreur est survenue lors du chargement.',
          'An error occurred while loading.',
          'حدث خطأ أثناء التحميل.',
        );

        isLoading = false;
      });
    }
  }

  // =====================================================
  // SECTION TITLE
  // =====================================================

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 12),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: AppColors.darkGreen,
          ),
        ),
      ),
    );
  }

  // =====================================================
  // STATISTICS CARD
  // =====================================================

  Widget statCard({
    required String title,
    required int value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      width: 155,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey.shade100,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: color,
              size: 23,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            value.toString(),
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: AppColors.darkGreen,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // DETAILS CARD
  // =====================================================

  Widget detailCard({
    required String title,
    required Map<String, dynamic> rows,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.darkGreen,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 10),
          ...rows.entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      entry.key,
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  Text(
                    entry.value?.toString() ?? '0',
                    style: const TextStyle(
                      color: AppColors.darkGreen,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // =====================================================
  // LATEST ACTIVITIES
  // =====================================================

  Widget latestActivities() {
    final activities = asList(dashboard['latest_activities']);

    if (activities.isEmpty) {
      return emptyMessage(
        tr(
          'Aucune activité récente.',
          'No recent activities.',
          'لا توجد أنشطة حديثة.',
        ),
      );
    }

    return Column(
      children: activities.take(5).map((item) {
        final activity = asMap(item);
        final association = asMap(activity['association']);
        final city = asMap(activity['city']);

        final title = activity['titre']?.toString() ??
            activity['titre_fr']?.toString() ??
            activity['title']?.toString() ??
            tr(
              'Activité sans titre',
              'Untitled activity',
              'نشاط بدون عنوان',
            );

        final associationName =
            association['nom']?.toString() ??
                tr(
                  'Association',
                  'Association',
                  'جمعية',
                );

        final cityName = isArabic
            ? (city['nom_ar'] ?? city['nom_fr'] ?? '').toString()
            : isEnglish
            ? (city['nom_en'] ?? city['nom_fr'] ?? '').toString()
            : (city['nom_fr'] ?? '').toString();

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFE8F2EC),
              child: Icon(
                Icons.event,
                color: AppColors.primary,
              ),
            ),
            title: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.darkGreen,
              ),
            ),
            subtitle: Text(
              cityName.isEmpty
                  ? associationName
                  : '$associationName • $cityName',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        );
      }).toList(),
    );
  }

  // =====================================================
  // EMPTY MESSAGE
  // =====================================================

  Widget emptyMessage(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: AppColors.secondaryText,
        ),
      ),
    );
  }

  // =====================================================
  // DASHBOARD CONTENT
  // =====================================================

  Widget buildDashboard() {
    final users = asMap(dashboard['users']);
    final associations = asMap(dashboard['associations']);
    final activities = asMap(dashboard['activities']);
    final applications = asMap(dashboard['applications']);
    final attendances = asMap(dashboard['attendances']);
    final reports = asMap(dashboard['reports']);

    return RefreshIndicator(
      onRefresh: loadDashboard,
      color: AppColors.primary,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          // Welcome card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  AppColors.primary,
                  AppColors.darkGreen,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr(
                    'Bienvenue, Administrateur !',
                    'Welcome, Administrator!',
                    'مرحباً أيها المدير!',
                  ),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  tr(
                    'Gérez la plateforme MOTATWI3 et suivez son activité.',
                    'Manage the MOTATWI3 platform and monitor its activity.',
                    'قم بإدارة منصة MOTATWI3 ومتابعة نشاطها.',
                  ),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          // General statistics
          sectionTitle(
            tr(
              'Statistiques générales',
              'General statistics',
              'الإحصائيات العامة',
            ),
          ),

          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              statCard(
                title: tr('Utilisateurs', 'Users', 'المستخدمون'),
                value: number(users['total']),
                icon: Icons.people,
                color: AppColors.primary,
              ),
              statCard(
                title: tr('Associations', 'Associations', 'الجمعيات'),
                value: number(associations['total']),
                icon: Icons.apartment,
                color: Colors.orange,
              ),
              statCard(
                title: tr('Activités', 'Activities', 'الأنشطة'),
                value: number(activities['total']),
                icon: Icons.event,
                color: Colors.blue,
              ),
              statCard(
                title: tr('Candidatures', 'Applications', 'الترشيحات'),
                value: number(applications['total']),
                icon: Icons.assignment,
                color: Colors.purple,
              ),
              statCard(
                title: tr('Présences', 'Attendances', 'الحضور'),
                value: number(attendances['total']),
                icon: Icons.fact_check,
                color: Colors.teal,
              ),
              statCard(
                title: tr('Signalements', 'Reports', 'التبليغات'),
                value: number(reports['total']),
                icon: Icons.flag,
                color: AppColors.error,
              ),
            ],
          ),

          // Details
          sectionTitle(
            tr('Détails', 'Details', 'التفاصيل'),
          ),

          detailCard(
            title: tr('Utilisateurs', 'Users', 'المستخدمون'),
            rows: {
              tr('Bénévoles', 'Volunteers', 'المتطوعون'):
              users['volunteers'],
              tr('Associations', 'Associations', 'الجمعيات'):
              users['associations'],
              tr('Administrateurs', 'Administrators', 'المديرون'):
              users['admins'],
              tr('Actifs', 'Active', 'النشطون'):
              users['active'],
              tr('Inactifs', 'Inactive', 'غير النشطين'):
              users['inactive'],
            },
          ),

          detailCard(
            title: tr('Associations', 'Associations', 'الجمعيات'),
            rows: {
              tr('En attente', 'Pending', 'قيد الانتظار'):
              associations['pending'],
              tr('Vérifiées', 'Verified', 'تم التحقق منها'):
              associations['verified'],
              tr('Refusées', 'Rejected', 'مرفوضة'):
              associations['rejected'],
            },
          ),

          detailCard(
            title: tr('Activités', 'Activities', 'الأنشطة'),
            rows: {
              tr('Brouillons', 'Drafts', 'المسودات'):
              activities['draft'],
              tr('Publiées', 'Published', 'المنشورة'):
              activities['published'],
              tr('Complètes', 'Full', 'مكتملة الأماكن'):
              activities['full'],
              tr('Terminées', 'Completed', 'المنتهية'):
              activities['completed'],
              tr('Annulées', 'Cancelled', 'الملغاة'):
              activities['cancelled'],
            },
          ),

          detailCard(
            title: tr('Candidatures', 'Applications', 'الترشيحات'),
            rows: {
              tr('En attente', 'Pending', 'قيد الانتظار'):
              applications['pending'],
              tr('Acceptées', 'Accepted', 'المقبولة'):
              applications['accepted'],
              tr('Refusées', 'Rejected', 'المرفوضة'):
              applications['rejected'],
              tr('Annulées', 'Cancelled', 'الملغاة'):
              applications['cancelled'],
            },
          ),

          detailCard(
            title: tr('Présences', 'Attendances', 'الحضور'),
            rows: {
              tr('Validées', 'Validated', 'تم تأكيدها'):
              attendances['validated'],
              tr(
                'En attente de validation',
                'Pending validation',
                'في انتظار التأكيد',
              ): attendances['pending_validation'],
              tr('Présents', 'Present', 'الحاضرون'):
              attendances['present'],
              tr('Absents', 'Absent', 'الغائبون'):
              attendances['absent'],
              tr(
                'Heures validées',
                'Validated hours',
                'الساعات المؤكدة',
              ): attendances['total_validated_hours'],
            },
          ),

          detailCard(
            title: tr('Signalements', 'Reports', 'التبليغات'),
            rows: {
              tr('En attente', 'Pending', 'قيد الانتظار'):
              reports['pending'],
              tr('Examinés', 'Reviewed', 'تمت مراجعتها'):
              reports['reviewed'],
              tr('Résolus', 'Resolved', 'تم حلها'):
              reports['resolved'],
              tr('Refusés', 'Rejected', 'مرفوضة'):
              reports['rejected'],
            },
          ),

          // Recent activities
          sectionTitle(
            tr(
              'Activités récentes',
              'Recent activities',
              'الأنشطة الأخيرة',
            ),
          ),

          latestActivities(),

          const SizedBox(height: 25),
        ],
      ),
    );
  }

  // =====================================================
  // BUILD
  // =====================================================

  @override
  Widget build(BuildContext context) {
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
                Icons.error_outline,
                color: AppColors.error,
                size: 45,
              ),
              const SizedBox(height: 12),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: loadDashboard,
                icon: const Icon(Icons.refresh),
                label: Text(
                  tr(
                    'Réessayer',
                    'Retry',
                    'إعادة المحاولة',
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return buildDashboard();
  }
}
