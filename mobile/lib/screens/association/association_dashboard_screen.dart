
import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../../theme/app_colors.dart';
import 'association_activities_screen.dart';
import 'association_applications_screen.dart';
import 'association_attendance_screen.dart';
import 'association_messages_screen.dart';
import 'association_profile_screen.dart';

class AssociationDashboardScreen extends StatefulWidget {
  final String selectedLanguage;

  const AssociationDashboardScreen({
    super.key,
    this.selectedLanguage = 'Français',
  });

  @override
  State<AssociationDashboardScreen> createState() =>
      _AssociationDashboardScreenState();
}

class _AssociationDashboardScreenState
    extends State<AssociationDashboardScreen> {
  int selectedIndex = 0;

  bool get isArabic => widget.selectedLanguage == 'العربية';

  String tr(String fr, String en, String ar) {
    switch (widget.selectedLanguage) {
      case 'English':
        return en;
      case 'العربية':
        return ar;
      default:
        return fr;
    }
  }

  void navigateTo(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      AssociationHomeContent(
        selectedLanguage: widget.selectedLanguage,
        onNavigate: navigateTo,
      ),
      AssociationActivitiesScreen(
        selectedLanguage: widget.selectedLanguage,
      ),
      AssociationApplicationsScreen(
        selectedLanguage: widget.selectedLanguage,
      ),
      AssociationMessagesScreen(
        selectedLanguage: widget.selectedLanguage,
      ),
      AssociationProfileScreen(
        selectedLanguage: widget.selectedLanguage,
      ),
      AssociationAttendanceScreen(
        selectedLanguage: widget.selectedLanguage,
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
        body: IndexedStack(
          index: selectedIndex,
          children: pages,
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: navigateTo,
          backgroundColor: Colors.white,
          indicatorColor: AppColors.primary.withValues(alpha: 0.12),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.dashboard_outlined),
              selectedIcon: const Icon(Icons.dashboard),
              label: tr('Accueil', 'Home', 'الرئيسية'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.event_outlined),
              selectedIcon: const Icon(Icons.event),
              label: tr('Activités', 'Activities', 'الأنشطة'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.assignment_outlined),
              selectedIcon: const Icon(Icons.assignment),
              label: tr('Candidatures', 'Applications', 'الترشيحات'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.chat_bubble_outline),
              selectedIcon: const Icon(Icons.chat_bubble),
              label: tr('Messages', 'Messages', 'الرسائل'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.person_outline),
              selectedIcon: const Icon(Icons.person),
              label: tr('Profil', 'Profile', 'الملف الشخصي'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.qr_code_scanner_outlined),
              selectedIcon: const Icon(Icons.qr_code_scanner),
              label: tr('Présence', 'Attendance', 'الحضور'),
            ),
          ],
        ),
      ),
    ),
    );
  }
}

// ============================================================
// ASSOCIATION HOME CONTENT
// ============================================================

class AssociationHomeContent extends StatefulWidget {
  final ValueChanged<int> onNavigate;
  final String selectedLanguage;

  const AssociationHomeContent({
    super.key,
    required this.onNavigate,
    required this.selectedLanguage,
  });

  @override
  State<AssociationHomeContent> createState() =>
      _AssociationHomeContentState();
}

class _AssociationHomeContentState
    extends State<AssociationHomeContent> {
  bool isLoading = true;

  String associationName = 'Mon association';
  String verificationStatus = 'pending';

  int activitiesCount = 0;
  int applicationsCount = 0;
  int acceptedCount = 0;
  int unreadNotifications = 0;

  bool get isArabic => widget.selectedLanguage == 'العربية';

  String tr(String fr, String en, String ar) {
    switch (widget.selectedLanguage) {
      case 'English':
        return en;
      case 'العربية':
        return ar;
      default:
        return fr;
    }
  }

  @override
  void initState() {
    super.initState();
    loadDashboard();
  }

  List<Map<String, dynamic>> extractList(
      dynamic data,
      String key,
      ) {
    dynamic result;

    if (data is Map) {
      result = data[key];

      if (result is Map) {
        result = result['data'] ?? result['items'];
      }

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

  int extractTotal(dynamic data, String key) {
    if (data is! Map) return 0;

    dynamic result = data[key];

    if (result is Map) {
      final total = result['total'];

      if (total != null) {
        return int.tryParse(total.toString()) ?? 0;
      }

      result = result['data'] ?? result['items'];
    }

    if (result is List) {
      return result.length;
    }

    if (data['total'] != null) {
      return int.tryParse(data['total'].toString()) ?? 0;
    }

    return 0;
  }

  void readAssociation(dynamic data) {
    if (data is! Map) return;

    final association = data['association'] ??
        data['data'] ??
        data['profile'] ??
        data;

    if (association is! Map) return;

    final name = association['nom'] ??
        association['name'] ??
        association['nom_association'] ??
        association['raison_sociale'];

    if (name != null && name.toString().trim().isNotEmpty) {
      associationName = name.toString();
    }

    final status = association['statut_verification'] ??
        association['verification_status'] ??
        association['statut'];

    if (status != null) {
      verificationStatus = status.toString().toLowerCase();
    }
  }

  Future<void> loadDashboard() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
    });

    try {
      final responses = await Future.wait([
        ApiService.get('association/profile'),
        ApiService.get('association/activities'),
        ApiService.get('association/applications'),
        ApiService.get('notifications/unread-count'),
      ]);

      if (!mounted) return;

      final profileResponse = responses[0];

      if (profileResponse['success'] == true) {
        readAssociation(profileResponse['data']);
      }

      final activitiesResponse = responses[1];

      if (activitiesResponse['success'] == true) {
        activitiesCount = extractTotal(
          activitiesResponse['data'],
          'activities',
        );
      }

      final applicationsResponse = responses[2];

      if (applicationsResponse['success'] == true) {
        final data = applicationsResponse['data'];

        final applications = extractList(
          data,
          'applications',
        );

        applicationsCount = extractTotal(
          data,
          'applications',
        );

        acceptedCount = applications.where((application) {
          final status =
              application['statut'] ?? application['status'];

          return status?.toString().toLowerCase() == 'accepted';
        }).length;

        if (data is Map && data['accepted_count'] != null) {
          acceptedCount = int.tryParse(
            data['accepted_count'].toString(),
          ) ??
              acceptedCount;
        }
      }

      final notificationsResponse = responses[3];

      if (notificationsResponse['success'] == true) {
        final data = notificationsResponse['data'];

        if (data is Map) {
          final count = data['count'] ??
              data['unread_count'] ??
              data['unread'];

          if (count != null) {
            unreadNotifications =
                int.tryParse(count.toString()) ?? 0;
          }
        } else {
          unreadNotifications =
              int.tryParse(data.toString()) ?? 0;
        }
      }
    } catch (e) {
      debugPrint('Association dashboard error: $e');
    }

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });
  }

  String get verificationTitle {
    switch (verificationStatus) {
      case 'verified':
        return tr(
          'Association vérifiée',
          'Verified association',
          'جمعية موثقة',
        );
      case 'rejected':
        return tr(
          'Vérification refusée',
          'Verification rejected',
          'تم رفض التحقق',
        );
      case 'pending':
        return tr(
          'Vérification en attente',
          'Verification pending',
          'التحقق قيد الانتظار',
        );
      default:
        return tr(
          'Statut de vérification inconnu',
          'Unknown verification status',
          'حالة التحقق غير معروفة',
        );
    }
  }

  String get verificationDescription {
    switch (verificationStatus) {
      case 'verified':
        return tr(
          'Votre association a été vérifiée. Vous pouvez utiliser les fonctionnalités disponibles.',
          'Your association has been verified. You can use the available features.',
          'تم التحقق من جمعيتك. يمكنك استخدام الميزات المتاحة.',
        );
      case 'rejected':
        return tr(
          'La vérification de votre association a été refusée. Consultez votre profil.',
          'Your association verification was rejected. Check your profile.',
          'تم رفض التحقق من جمعيتك. يرجى مراجعة ملفك الشخصي.',
        );
      case 'pending':
        return tr(
          'Votre compte association est en attente de validation par l’administrateur.',
          'Your association account is waiting for administrator approval.',
          'حساب جمعيتك في انتظار موافقة المسؤول.',
        );
      default:
        return tr(
          'Le statut de votre vérification est indisponible.',
          'Your verification status is unavailable.',
          'حالة التحقق غير متاحة.',
        );
    }
  }

  IconData get verificationIcon {
    switch (verificationStatus) {
      case 'verified':
        return Icons.verified_outlined;
      case 'rejected':
        return Icons.cancel_outlined;
      default:
        return Icons.hourglass_top;
    }
  }

  Color get verificationColor {
    switch (verificationStatus) {
      case 'verified':
        return AppColors.primary;
      case 'rejected':
        return AppColors.error;
      default:
        return AppColors.accent;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
          elevation: 0,
          scrolledUnderElevation: 0,
          foregroundColor: Colors.white,
        backgroundColor: AppColors.primary,
        title: Text(
          tr(
            'Dashboard Association',
            'Association Dashboard',
            'لوحة تحكم الجمعية',
          ),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                onPressed: () => widget.onNavigate(3),
                icon: const Icon(
                  Icons.notifications_none,
                  color: Colors.white,
                ),
              ),
              if (unreadNotifications > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: AppColors.error,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 17,
                      minHeight: 17,
                    ),
                    child: Text(
                      unreadNotifications > 9
                          ? '9+'
                          : unreadNotifications.toString(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: isLoading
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
              welcomeCard(),
              const SizedBox(height: 20),
              verificationCard(),
              const SizedBox(height: 25),
              Text(
                tr(
                  'Vue d’ensemble',
                  'Overview',
                  'نظرة عامة',
                ),
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkGreen,
                ),
              ),
              const SizedBox(height: 15),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.25,
                children: [
                  AssociationStatCard(
                    title: tr(
                      'Activités',
                      'Activities',
                      'الأنشطة',
                    ),
                    value: activitiesCount.toString(),
                    icon: Icons.event_outlined,
                  ),
                  AssociationStatCard(
                    title: tr(
                      'Candidatures',
                      'Applications',
                      'الترشيحات',
                    ),
                    value: applicationsCount.toString(),
                    icon: Icons.assignment_outlined,
                  ),
                  AssociationStatCard(
                    title: tr(
                      'Bénévoles acceptés',
                      'Accepted volunteers',
                      'المتطوعون المقبولون',
                    ),
                    value: acceptedCount.toString(),
                    icon: Icons.people_outline,
                  ),
                  AssociationStatCard(
                    title: tr(
                      'Heures de bénévolat',
                      'Volunteering hours',
                      'ساعات التطوع',
                    ),
                    value: '—',
                    icon: Icons.access_time,
                  ),
                ],
              ),
              const SizedBox(height: 25),
              Text(
                tr(
                  'Actions rapides',
                  'Quick actions',
                  'إجراءات سريعة',
                ),
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkGreen,
                ),
              ),
              const SizedBox(height: 15),
              quickAction(
                icon: Icons.add_circle_outline,
                title: tr(
                  'Gérer les activités',
                  'Manage activities',
                  'إدارة الأنشطة',
                ),
                description: tr(
                  'Créer et consulter vos activités',
                  'Create and view your activities',
                  'إنشاء أنشطتك والاطلاع عليها',
                ),
                onTap: () => widget.onNavigate(1),
              ),
              quickAction(
                icon: Icons.assignment_outlined,
                title: tr(
                  'Consulter les candidatures',
                  'View applications',
                  'عرض الترشيحات',
                ),
                description: tr(
                  'Accepter ou refuser les bénévoles',
                  'Accept or reject volunteers',
                  'قبول أو رفض المتطوعين',
                ),
                onTap: () => widget.onNavigate(2),
              ),
              quickAction(
                icon: Icons.chat_outlined,
                title: tr(
                  'Messages',
                  'Messages',
                  'الرسائل',
                ),
                description: tr(
                  'Communiquer avec les bénévoles',
                  'Communicate with volunteers',
                  'التواصل مع المتطوعين',
                ),
                onTap: () => widget.onNavigate(3),
              ),
              quickAction(
                icon: Icons.qr_code_scanner,
                title: tr(
                  'Gérer les présences',
                  'Manage attendance',
                  'تدبير الحضور',
                ),
                description: tr(
                  'Scanner les QR codes et valider les heures',
                  'Scan QR codes and validate volunteering hours',
                  'مسح رموز QR والمصادقة على ساعات التطوع',
                ),
                onTap: () => widget.onNavigate(5),
              ),
              quickAction(
                icon: Icons.person_outline,
                title: tr(
                  'Mon profil',
                  'My profile',
                  'ملفي الشخصي',
                ),
                description: tr(
                  'Gérer les informations de votre association',
                  'Manage your association information',
                  'إدارة معلومات جمعيتك',
                ),
                onTap: () => widget.onNavigate(4),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget welcomeCard() {
    final isDefaultName = associationName == 'Mon association';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.volunteer_activism,
            color: Colors.white,
            size: 35,
          ),
          const SizedBox(height: 15),
          Text(
            isDefaultName
                ? tr(
              'Bienvenue sur MOTATWI3 !',
              'Welcome to MOTATWI3!',
              'مرحبا بك في MOTATWI3!',
            )
                : tr(
              'Bienvenue à $associationName !',
              'Welcome to $associationName!',
              'مرحبا بـ $associationName!',
            ),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            tr(
              'Ensemble, faisons grandir la solidarité au Maroc.',
              'Together, let us grow solidarity in Morocco.',
              'معاً، لنعزز التضامن في المغرب.',
            ),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget verificationCard() {
    final color = verificationColor;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: color.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            verificationIcon,
            color: color,
            size: 25,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  verificationTitle,
                  style: const TextStyle(
                    color: AppColors.darkGreen,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  verificationDescription,
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget quickAction({
    required IconData icon,
    required String title,
    required String description,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor:
          AppColors.primary.withValues(alpha: 0.10),
          child: Icon(
            icon,
            color: AppColors.primary,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.darkGreen,
          ),
        ),
        subtitle: Text(
          description,
          style: const TextStyle(fontSize: 12),
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

// ============================================================
// ASSOCIATION STAT CARD
// ============================================================

class AssociationStatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const AssociationStatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: AppColors.primary,
            size: 27,
          ),
          const SizedBox(height: 12),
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
}
