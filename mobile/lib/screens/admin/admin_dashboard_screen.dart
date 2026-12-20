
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
        selectedIcon: const Icon(Icons.dashboard_rounded),
        label: tr('Accueil', 'Home', 'الرئيسية'),
      ),
      NavigationDestination(
        icon: const Icon(Icons.people_outline),
        selectedIcon: const Icon(Icons.people_rounded),
        label: tr('Utilisateurs', 'Users', 'المستخدمون'),
      ),
      NavigationDestination(
        icon: const Icon(Icons.apartment_outlined),
        selectedIcon: const Icon(Icons.apartment_rounded),
        label: tr('Associations', 'Associations', 'الجمعيات'),
      ),
      NavigationDestination(
        icon: const Icon(Icons.event_outlined),
        selectedIcon: const Icon(Icons.event_rounded),
        label: tr('Activités', 'Activities', 'الأنشطة'),
      ),
      NavigationDestination(
        icon: const Icon(Icons.person_outline),
        selectedIcon: const Icon(Icons.person_rounded),
        label: tr('Profil', 'Profile', 'الملف الشخصي'),
      ),
    ];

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
          backgroundColor: AppColors.background,
          body: IndexedStack(
            index: selectedIndex,
            children: screens,
          ),
          bottomNavigationBar: NavigationBar(
            elevation: 8,
            shadowColor: Colors.black.withValues(alpha: 0.08),
            surfaceTintColor: Colors.transparent,
            height: 76,
            labelBehavior:
                NavigationDestinationLabelBehavior.alwaysShow,
            indicatorShape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            selectedIndex: selectedIndex,
            onDestinationSelected: (index) {
              setState(() {
                selectedIndex = index;
              });
            },
            backgroundColor: Colors.white,
            indicatorColor:
                AppColors.primary.withValues(alpha: 0.12),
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

  String get fontFamily => isArabic ? 'Cairo' : 'Inter';

  String tr(String fr, String en, String ar) {
    if (isArabic) return ar;
    if (isEnglish) return en;
    return fr;
  }

  Map<String, dynamic> asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;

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

  Widget sectionTitle(String title, {String? subtitle}) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.darkGreen,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.secondaryText,
              ),
            ),
          ],
        ],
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
      width: (MediaQuery.of(context).size.width - 44) / 2,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: color.withValues(alpha: 0.12),
        ),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.11),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 22,
                ),
              ),
              const Spacer(),
              Icon(
                Icons.trending_up_rounded,
                color: color.withValues(alpha: 0.45),
                size: 18,
              ),
            ],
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
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 11,
              fontWeight: FontWeight.w500,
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
    required IconData icon,
    required Map<String, dynamic> rows,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.07),
        ),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  icon,
                  color: AppColors.primary,
                  size: 19,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkGreen,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Divider(
            height: 1,
            color: Colors.grey.withValues(alpha: 0.13),
          ),
          const SizedBox(height: 7),
          ...rows.entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      entry.key,
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  Text(
                    entry.value?.toString() ?? '0',
                    style: const TextStyle(
                      color: AppColors.darkGreen,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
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
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(
              color: Colors.grey.withValues(alpha: 0.10),
            ),
            boxShadow: AppColors.softShadow,
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.event_outlined,
                  color: AppColors.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkGreen,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      cityName.isEmpty
                          ? associationName
                          : '$associationName • $cityName',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 5),
              const Icon(
                Icons.chevron_right,
                color: AppColors.secondaryText,
                size: 19,
              ),
            ],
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
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        children: [
          const Icon(
            Icons.event_busy_outlined,
            color: AppColors.secondaryText,
            size: 30,
          ),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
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
  // DASHBOARD HEADER
  // =====================================================

  Widget dashboardHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(21, 20, 21, 27),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.darkGreen,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(26),
          bottomRight: Radius.circular(26),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 43,
                height: 43,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.volunteer_activism,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 11),
              const Text(
                'MOTATWI3',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  tr('Administration', 'Administration', 'الإدارة'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 25),
          Text(
            tr(
              'Bienvenue, Administrateur !',
              'Welcome, Administrator!',
              'مرحباً أيها المدير!',
            ),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 21,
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
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.82),
              fontSize: 12,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 19),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.13),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.admin_panel_settings_outlined,
                  color: Colors.white,
                  size: 19,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    tr(
                      'Espace de gestion de la plateforme',
                      'Platform management space',
                      'فضاء إدارة المنصة',
                    ),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.white70,
                  size: 12,
                ),
              ],
            ),
          ),
        ],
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
        padding: EdgeInsets.zero,
        children: [
          dashboardHeader(context),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 3, 16, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                sectionTitle(
                  tr(
                    'Statistiques générales',
                    'General statistics',
                    'الإحصائيات العامة',
                  ),
                  subtitle: tr(
                    'Aperçu global de la plateforme.',
                    'Overall platform overview.',
                    'نظرة عامة على المنصة.',
                  ),
                ),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    statCard(
                      title: tr('Utilisateurs', 'Users', 'المستخدمون'),
                      value: number(users['total']),
                      icon: Icons.people_outline,
                      color: AppColors.primary,
                    ),
                    statCard(
                      title: tr('Associations', 'Associations', 'الجمعيات'),
                      value: number(associations['total']),
                      icon: Icons.apartment_outlined,
                      color: AppColors.accent,
                    ),
                    statCard(
                      title: tr('Activités', 'Activities', 'الأنشطة'),
                      value: number(activities['total']),
                      icon: Icons.event_outlined,
                      color: Colors.blue,
                    ),
                    statCard(
                      title: tr('Candidatures', 'Applications', 'الترشيحات'),
                      value: number(applications['total']),
                      icon: Icons.assignment_outlined,
                      color: Colors.purple,
                    ),
                    statCard(
                      title: tr('Présences', 'Attendances', 'الحضور'),
                      value: number(attendances['total']),
                      icon: Icons.fact_check_outlined,
                      color: Colors.teal,
                    ),
                    statCard(
                      title: tr('Signalements', 'Reports', 'التبليغات'),
                      value: number(reports['total']),
                      icon: Icons.flag_outlined,
                      color: AppColors.error,
                    ),
                  ],
                ),

                sectionTitle(
                  tr('Détails', 'Details', 'التفاصيل'),
                  subtitle: tr(
                    'Répartition des données par catégorie.',
                    'Data breakdown by category.',
                    'تفاصيل البيانات حسب الفئة.',
                  ),
                ),

                detailCard(
                  title: tr('Utilisateurs', 'Users', 'المستخدمون'),
                  icon: Icons.people_outline,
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
                  icon: Icons.apartment_outlined,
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
                  icon: Icons.event_outlined,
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
                  icon: Icons.assignment_outlined,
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
                  icon: Icons.fact_check_outlined,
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
                  icon: Icons.flag_outlined,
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

                sectionTitle(
                  tr(
                    'Activités récentes',
                    'Recent activities',
                    'الأنشطة الأخيرة',
                  ),
                  subtitle: tr(
                    'Les dernières activités publiées sur la plateforme.',
                    'The latest activities on the platform.',
                    'أحدث الأنشطة على المنصة.',
                  ),
                ),

                latestActivities(),
                const SizedBox(height: 15),
              ],
            ),
          ),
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
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.09),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.error_outline,
                  color: AppColors.error,
                  size: 35,
                ),
              ),
              const SizedBox(height: 15),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: loadDashboard,
                icon: const Icon(Icons.refresh),
                label: Text(
                  tr('Réessayer', 'Retry', 'إعادة المحاولة'),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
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
