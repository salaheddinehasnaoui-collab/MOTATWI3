
import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../../theme/app_colors.dart';
import '../welcome_screen.dart';
import 'volunteer_skills_screen.dart';

const Color _profileGreen = Color(0xFF237A57);
const Color _darkGreen = Color(0xFF18563D);
const Color _lightGreen = Color(0xFFE8F4EC);
const Color _pageBackground = Color(0xFFF7F8F4);
const Color _greyText = Color(0xFF6B7280);

class VolunteerProfileScreen extends StatefulWidget {
  final String selectedLanguage;

  const VolunteerProfileScreen({
    super.key,
    this.selectedLanguage = 'Français',
  });

  @override
  State<VolunteerProfileScreen> createState() =>
      _VolunteerProfileScreenState();
}

class _VolunteerProfileScreenState extends State<VolunteerProfileScreen> {
  bool isLoading = true;
  bool isLoggingOut = false;
  String? errorMessage;

  Map<String, dynamic> user = {};
  Map<String, dynamic> profile = {};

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
    loadProfile();
  }

  Future<void> loadProfile() async {
    if (mounted) {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
    }

    final response = await ApiService.get('volunteer/profile');

    if (!mounted) return;

    if (response['success'] != true) {
      setState(() {
        errorMessage = response['message']?.toString() ??
            tr(
              'Impossible de charger votre profil.',
              'Unable to load your profile.',
              'تعذر تحميل ملفك الشخصي.',
            );
        isLoading = false;
      });
      return;
    }

    final data = response['data'];

    if (data is! Map) {
      setState(() {
        errorMessage = tr(
          'Réponse invalide du serveur.',
          'Invalid server response.',
          'استجابة غير صالحة من الخادم.',
        );
        isLoading = false;
      });
      return;
    }

    setState(() {
      user = data['user'] is Map
          ? Map<String, dynamic>.from(data['user'])
          : <String, dynamic>{};

      profile = data['profile'] is Map
          ? Map<String, dynamic>.from(data['profile'])
          : <String, dynamic>{};

      isLoading = false;
    });
  }

  // USER INFORMATION

  String get fullName {
    final firstName = user['prenom']?.toString() ?? '';
    final lastName = user['nom']?.toString() ?? '';

    final name = '$firstName $lastName'.trim();

    return name.isEmpty
        ? tr('Bénévole', 'Volunteer', 'متطوع')
        : name;
  }

  String get email {
    return user['email']?.toString() ??
        tr('Non renseigné', 'Not provided', 'غير متوفر');
  }

  String get phone {
    return user['telephone']?.toString() ??
        tr('Non renseigné', 'Not provided', 'غير متوفر');
  }

  String get initials {
    final firstName = user['prenom']?.toString() ?? '';
    final lastName = user['nom']?.toString() ?? '';

    final first = firstName.isNotEmpty ? firstName[0] : '';
    final last = lastName.isNotEmpty ? lastName[0] : '';

    final result = '$first$last'.trim();

    return result.isEmpty ? 'M' : result.toUpperCase();
  }

  String? get photoUrl {
    dynamic value = user['photo'];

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

  int? getCount(String key) {
    final value = profile[key] ?? user[key];

    if (value == null) return null;

    return int.tryParse(value.toString());
  }

  // NAVIGATION

  void openSkillsScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VolunteerSkillsScreen(
          selectedLanguage: widget.selectedLanguage,
        ),
      ),
    );
  }

  // LOGOUT

  Future<void> logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: Text(
            tr('Déconnexion', 'Logout', 'تسجيل الخروج'),
            style: const TextStyle(
              color: _darkGreen,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            tr(
              'Voulez-vous vraiment vous déconnecter ?',
              'Are you sure you want to log out?',
              'هل تريد حقاً تسجيل الخروج؟',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, false),
              child: Text(
                tr('Annuler', 'Cancel', 'إلغاء'),
              ),
            ),
            ElevatedButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
              ),
              child: Text(
                tr('Déconnexion', 'Logout', 'تسجيل الخروج'),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() => isLoggingOut = true);

    final response = await ApiService.post('logout', {});

    if (!mounted) return;

    if (response['success'] == true) {
      ApiService.token = null;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const WelcomeScreen(),
        ),
        (route) => false,
      );
    } else {
      setState(() => isLoggingOut = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            response['message']?.toString() ??
                tr(
                  'Impossible de se déconnecter.',
                  'Unable to log out.',
                  'تعذر تسجيل الخروج.',
                ),
          ),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // PROFILE AVATAR

  Widget buildAvatar() {
    final url = photoUrl;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: const Color(0xFF55D58A),
          width: 3,
        ),
      ),
      child: CircleAvatar(
        radius: 48,
        backgroundColor: _lightGreen,
        backgroundImage: url != null ? NetworkImage(url) : null,
        onBackgroundImageError: url != null ? (_, __) {} : null,
        child: url == null
            ? Text(
                initials,
                style: const TextStyle(
                  color: _darkGreen,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              )
            : null,
      ),
    );
  }

  // STATISTICS

  Widget buildStatistics() {
    final statistics = <Widget>[];

    final activitiesCount = getCount('activities_count');
    final applicationsCount = getCount('applications_count');
    final favoritesCount = getCount('favorites_count');

    if (activitiesCount != null) {
      statistics.add(
        _buildStatCard(
          count: activitiesCount,
          label: tr('Activités', 'Activities', 'الأنشطة'),
          icon: Icons.volunteer_activism_outlined,
        ),
      );
    }

    if (applicationsCount != null) {
      statistics.add(
        _buildStatCard(
          count: applicationsCount,
          label: tr('Candidatures', 'Applications', 'الطلبات'),
          icon: Icons.assignment_outlined,
        ),
      );
    }

    if (favoritesCount != null) {
      statistics.add(
        _buildStatCard(
          count: favoritesCount,
          label: tr('Favoris', 'Favorites', 'المفضلة'),
          icon: Icons.favorite_border,
        ),
      );
    }

    if (statistics.isEmpty) {
      return const SizedBox.shrink();
    }

    return Row(
      children: [
        for (int i = 0; i < statistics.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(child: statistics[i]),
        ],
      ],
    );
  }

  Widget _buildStatCard({
    required int count,
    required String label,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 14,
        horizontal: 5,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFEFF2EF),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 9,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: _profileGreen, size: 21),
          const SizedBox(height: 7),
          Text(
            count.toString(),
            style: const TextStyle(
              color: _darkGreen,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: const TextStyle(
              color: _greyText,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // INFORMATION CARD

  Widget buildInformationCard() {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tr('Mes informations', 'My information', 'معلوماتي'),
            style: const TextStyle(
              color: _darkGreen,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 17),
          _informationRow(
            Icons.person_outline,
            tr('Nom complet', 'Full name', 'الاسم الكامل'),
            fullName,
          ),
          const Divider(height: 23, color: Color(0xFFEEF1EE)),
          _informationRow(
            Icons.email_outlined,
            tr('Adresse e-mail', 'Email address', 'البريد الإلكتروني'),
            email,
          ),
          const Divider(height: 23, color: Color(0xFFEEF1EE)),
          _informationRow(
            Icons.phone_outlined,
            tr('Téléphone', 'Phone', 'الهاتف'),
            phone,
          ),
        ],
      ),
    );
  }

  Widget _informationRow(
    IconData icon,
    String label,
    String value,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: const BoxDecoration(
            color: _lightGreen,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: _profileGreen,
            size: 19,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: _greyText,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  color: _darkGreen,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // MENU

  Widget buildMenu() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildMenuItem(
            icon: Icons.workspace_premium_outlined,
            title: tr('Mes compétences', 'My skills', 'مهاراتي'),
            subtitle: tr(
              'Gérer mes compétences',
              'Manage my skills',
              'إدارة مهاراتي',
            ),
            onTap: openSkillsScreen,
          ),
          const Divider(
            height: 1,
            indent: 65,
            endIndent: 15,
            color: Color(0xFFEEF1EE),
          ),
          _buildMenuItem(
            icon: Icons.logout_rounded,
            title: tr('Déconnexion', 'Log out', 'تسجيل الخروج'),
            subtitle: tr(
              'Quitter votre compte',
              'Sign out of your account',
              'الخروج من حسابك',
            ),
            isLogout: true,
            onTap: isLoggingOut ? () {} : logout,
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isLogout = false,
  }) {
    final color = isLogout ? AppColors.error : _profileGreen;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 7,
      ),
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: color.withAlpha(18),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: 21),
      ),
      title: Text(
        title,
        style: const TextStyle(
          color: _darkGreen,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          color: _greyText,
          fontSize: 11,
        ),
      ),
      trailing: isLogout && isLoggingOut
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.error,
              ),
            )
          : Icon(
              isArabic ? Icons.chevron_left : Icons.chevron_right,
              color: const Color(0xFF9CA3AF),
            ),
      onTap: onTap,
    );
  }

  // ERROR STATE

  Widget buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 55,
              color: _greyText,
            ),
            const SizedBox(height: 15),
            Text(
              errorMessage ??
                  tr(
                    'Impossible de charger votre profil.',
                    'Unable to load your profile.',
                    'تعذر تحميل ملفك الشخصي.',
                  ),
              textAlign: TextAlign.center,
              style: const TextStyle(color: _greyText),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: loadProfile,
              icon: const Icon(Icons.refresh),
              label: Text(
                tr('Réessayer', 'Retry', 'إعادة المحاولة'),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: _profileGreen,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // HEADER

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        22,
        MediaQuery.of(context).padding.top + 16,
        22,
        27,
      ),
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr('MON ESPACE', 'MY SPACE', 'مساحتي'),
                  style: const TextStyle(
                    color: Color(0xFFC9E8D6),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  tr('Mon Profil', 'My Profile', 'ملفي الشخصي'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  tr(
                    'Gérez vos informations personnelles.',
                    'Manage your personal information.',
                    'قم بإدارة معلوماتك الشخصية.',
                  ),
                  style: const TextStyle(
                    color: Color(0xFFE0F0E6),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Material(
            color: Colors.white.withAlpha(25),
            borderRadius: BorderRadius.circular(14),
            child: IconButton(
              onPressed: isLoading ? null : loadProfile,
              tooltip: tr('Actualiser', 'Refresh', 'تحديث'),
              icon: const Icon(
                Icons.refresh_rounded,
                color: Colors.white,
                size: 23,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // MAIN CONTENT

  Widget buildProfileContent() {
    return RefreshIndicator(
      onRefresh: loadProfile,
      color: _profileGreen,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        children: [
          _buildHeader(),

          const SizedBox(height: 24),

          Center(child: buildAvatar()),

          const SizedBox(height: 12),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                Text(
                  fullName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF1B2A3A),
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  email,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: _greyText,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 11),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: _lightGreen,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.verified_rounded,
                        color: _profileGreen,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        tr('Volontaire', 'Volunteer', 'متطوع'),
                        style: const TextStyle(
                          color: _darkGreen,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 23),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                buildStatistics(),

                if (getCount('activities_count') != null ||
                    getCount('applications_count') != null ||
                    getCount('favorites_count') != null)
                  const SizedBox(height: 23),

                buildInformationCard(),

                const SizedBox(height: 20),

                Text(
                  tr('Mon compte', 'My account', 'حسابي'),
                  style: const TextStyle(
                    color: _darkGreen,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                buildMenu(),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // BUILD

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
          backgroundColor: _pageBackground,
          body: isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                    color: _profileGreen,
                  ),
                )
              : errorMessage != null
                  ? buildErrorState()
                  : buildProfileContent(),
        ),
      ),
    );
  }
}
