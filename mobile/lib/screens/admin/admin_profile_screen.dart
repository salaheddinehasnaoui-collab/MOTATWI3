
import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../../theme/app_colors.dart';
import '../welcome_screen.dart';

class AdminProfileScreen extends StatefulWidget {
  final String selectedLanguage;

  const AdminProfileScreen({
    super.key,
    this.selectedLanguage = 'Français',
  });

  @override
  State<AdminProfileScreen> createState() => _AdminProfileScreenState();
}

class _AdminProfileScreenState extends State<AdminProfileScreen> {
  bool isLoading = true;
  bool isLoggingOut = false;
  String? errorMessage;

  Map<String, dynamic> admin = {};

  bool get isArabic => widget.selectedLanguage == 'العربية';
  bool get isEnglish => widget.selectedLanguage == 'English';

  String tr(String fr, String en, String ar) {
    if (isArabic) return ar;
    if (isEnglish) return en;
    return fr;
  }

  Map<String, dynamic> asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return {};
  }

  String get fullName {
    final first = admin['prenom']?.toString() ?? '';
    final last = admin['nom']?.toString() ?? '';
    final name = '$first $last'.trim();

    if (name.isNotEmpty) return name;

    return admin['name']?.toString() ??
        admin['nom_complet']?.toString() ??
        tr('Administrateur', 'Administrator', 'المسؤول');
  }

  String get email => admin['email']?.toString() ??
      tr('Non renseigné', 'Not specified', 'غير محدد');

  String get phone => admin['telephone']?.toString() ??
      tr('Non renseigné', 'Not specified', 'غير محدد');

  String get language {
    switch (admin['langue']?.toString()) {
      case 'ar':
        return 'العربية';
      case 'en':
        return 'English';
      case 'fr':
        return 'Français';
      default:
        return tr('Non renseignée', 'Not specified', 'غير محددة');
    }
  }

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await ApiService.get('profile');

      if (!mounted) return;

      if (response['success'] == true) {
        final data = asMap(response['data']);
        final user = asMap(
          data['user'] ?? data['profile'] ?? data['data'],
        );

        setState(() {
          admin = user.isNotEmpty ? user : data;
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
          errorMessage = response['message']?.toString() ??
              tr(
                'Impossible de récupérer le profil.',
                'Unable to retrieve profile.',
                'تعذر تحميل الملف الشخصي.',
              );
        });
      }
    } catch (_) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = tr(
          'Une erreur est survenue.',
          'An error occurred.',
          'حدث خطأ.',
        );
      });
    }
  }

  void showMessage(String message, {bool error = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? AppColors.error : AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Future<void> showLogoutDialog() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            const Icon(
              Icons.logout_rounded,
              color: AppColors.error,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                tr('Déconnexion', 'Logout', 'تسجيل الخروج'),
                style: const TextStyle(
                  color: AppColors.darkGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          tr(
            'Voulez-vous vraiment vous déconnecter ?',
            'Do you really want to log out?',
            'هل تريد تسجيل الخروج فعلاً؟',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(tr('Annuler', 'Cancel', 'إلغاء')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(tr('Déconnexion', 'Logout', 'تسجيل الخروج')),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await logout();
    }
  }

  Future<void> logout() async {
    if (isLoggingOut) return;

    setState(() => isLoggingOut = true);

    try {
      final response = await ApiService.post('logout', {});

      if (!mounted) return;

      if (response['success'] == true) {
        ApiService.token = null;

        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) => WelcomeScreen(
              selectedLanguage: widget.selectedLanguage,
            ),
          ),
          (route) => false,
        );
      } else {
        setState(() => isLoggingOut = false);

        showMessage(
          response['message']?.toString() ??
              tr(
                'Impossible de se déconnecter.',
                'Unable to log out.',
                'تعذر تسجيل الخروج.',
              ),
          error: true,
        );
      }
    } catch (_) {
      if (!mounted) return;

      setState(() => isLoggingOut = false);

      showMessage(
        tr(
          'Erreur lors de la déconnexion.',
          'Error while logging out.',
          'حدث خطأ أثناء تسجيل الخروج.',
        ),
        error: true,
      );
    }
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
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            toolbarHeight: 68,
            surfaceTintColor: Colors.transparent,
            flexibleSpace: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF0F5C37),
                    Color(0xFF1B7F4D),
                  ],
                ),
              ),
            ),
            centerTitle: true,
            elevation: 0,
            scrolledUnderElevation: 0,
            foregroundColor: Colors.white,
            backgroundColor: AppColors.primary,
            title: Text(
              tr('Mon profil', 'My profile', 'ملفي الشخصي'),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
            actions: [
              IconButton(
                onPressed: isLoading ? null : loadProfile,
                icon: const Icon(Icons.refresh),
                tooltip: tr('Actualiser', 'Refresh', 'تحديث'),
              ),
              const SizedBox(width: 5),
            ],
          ),
          body: isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primary,
                  ),
                )
              : errorMessage != null
                  ? _buildError()
                  : _buildProfile(),
        ),
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.error_outline,
                color: AppColors.error,
                size: 42,
              ),
            ),
            const SizedBox(height: 15),
            Text(
              errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.darkGreen,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: loadProfile,
              icon: const Icon(Icons.refresh),
              label: Text(
                tr('Réessayer', 'Retry', 'إعادة المحاولة'),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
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

  Widget _buildProfile() {
    return RefreshIndicator(
      onRefresh: loadProfile,
      color: AppColors.primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 25),
        child: Column(
          children: [
            _buildProfileHeader(),
            const SizedBox(height: 25),

            _sectionTitle(
              tr(
                'Informations personnelles',
                'Personal information',
                'المعلومات الشخصية',
              ),
              Icons.person_outline_rounded,
            ),
            const SizedBox(height: 13),

            _infoField(
              label: tr('Nom complet', 'Full name', 'الاسم الكامل'),
              value: fullName,
              icon: Icons.person_outline,
            ),
            const SizedBox(height: 12),

            _infoField(
              label: tr(
                'Adresse e-mail',
                'Email address',
                'البريد الإلكتروني',
              ),
              value: email,
              icon: Icons.email_outlined,
            ),
            const SizedBox(height: 12),

            _infoField(
              label: tr('Téléphone', 'Phone', 'الهاتف'),
              value: phone,
              icon: Icons.phone_outlined,
            ),
            const SizedBox(height: 12),

            _infoField(
              label: tr(
                'Langue du compte',
                'Account language',
                'لغة الحساب',
              ),
              value: language,
              icon: Icons.language_rounded,
            ),

            const SizedBox(height: 14),
            _infoNotice(),

            const SizedBox(height: 27),

            _sectionTitle(
              tr('Paramètres', 'Settings', 'الإعدادات'),
              Icons.settings_outlined,
            ),
            const SizedBox(height: 13),

            _settingsTile(
              icon: Icons.lock_outline_rounded,
              title: tr(
                'Modifier le mot de passe',
                'Change password',
                'تغيير كلمة المرور',
              ),
              subtitle: tr(
                'Gérer la sécurité de votre compte',
                'Manage your account security',
                'إدارة أمان حسابك',
              ),
              onTap: () => showMessage(
                tr(
                  'Cette fonctionnalité sera ajoutée prochainement.',
                  'This feature will be added soon.',
                  'ستتم إضافة هذه الخاصية قريباً.',
                ),
              ),
            ),

            _settingsTile(
              icon: Icons.notifications_outlined,
              title: tr(
                'Notifications',
                'Notifications',
                'الإشعارات',
              ),
              subtitle: tr(
                'Préférences de notification',
                'Notification preferences',
                'تفضيلات الإشعارات',
              ),
              onTap: () => showMessage(
                tr(
                  'Paramètres des notifications prochainement.',
                  'Notification settings coming soon.',
                  'إعدادات الإشعارات قريباً.',
                ),
              ),
            ),

            _settingsTile(
              icon: Icons.info_outline_rounded,
              title: tr(
                'À propos de MOTATWI3',
                'About MOTATWI3',
                'حول متطوع',
              ),
              subtitle: tr(
                'Informations sur la plateforme',
                'Platform information',
                'معلومات حول المنصة',
              ),
              onTap: () {
                showAboutDialog(
                  context: context,
                  applicationName: 'MOTATWI3',
                  applicationVersion: '1.0.0',
                  applicationLegalese: tr(
                    'Plateforme de bénévolat au Maroc.',
                    'Volunteering platform in Morocco.',
                    'منصة للتطوع في المغرب.',
                  ),
                );
              },
            ),

            const SizedBox(height: 25),
            _buildLogoutButton(),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 25, 20, 23),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0F5C37),
            Color(0xFF237A57),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.18),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.55),
                width: 2,
              ),
            ),
            child: const CircleAvatar(
              radius: 43,
              backgroundColor: Colors.white,
              child: Icon(
                Icons.admin_panel_settings_rounded,
                size: 48,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 15),
          Text(
            fullName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.verified_user_outlined,
                  color: Colors.white,
                  size: 15,
                ),
                const SizedBox(width: 6),
                Text(
                  tr(
                    'Administrateur',
                    'Administrator',
                    'المسؤول',
                  ),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            tr(
              'Gestion de la plateforme MOTATWI3',
              'MOTATWI3 platform management',
              'إدارة منصة متطوع',
            ),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton.icon(
        onPressed: isLoggingOut ? null : showLogoutDialog,
        icon: isLoggingOut
            ? const SizedBox(
                width: 19,
                height: 19,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.error,
                ),
              )
            : const Icon(
                Icons.logout_rounded,
                color: AppColors.error,
              ),
        label: Text(
          isLoggingOut
              ? tr(
                  'Déconnexion...',
                  'Logging out...',
                  'جار تسجيل الخروج...',
                )
              : tr(
                  'Déconnexion',
                  'Logout',
                  'تسجيل الخروج',
                ),
          style: const TextStyle(
            color: AppColors.error,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        style: OutlinedButton.styleFrom(
          side: BorderSide(
            color: AppColors.error.withValues(alpha: 0.5),
          ),
          backgroundColor: AppColors.error.withValues(alpha: 0.04),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  Widget _infoNotice() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.11),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.20),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: AppColors.accent,
            size: 21,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              tr(
                'Les informations du profil sont affichées depuis votre compte. La modification sera disponible lorsqu’une route dédiée sera ajoutée au backend.',
                'Profile information is displayed from your account. Editing will be available when a dedicated backend endpoint is added.',
                'تُعرض معلومات الملف الشخصي من حسابك. ستتوفر إمكانية التعديل عند إضافة مسار مخصص في الخادم.',
              ),
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.darkGreen,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            color: AppColors.primary,
            size: 19,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.darkGreen,
            ),
          ),
        ),
      ],
    );
  }

  Widget _infoField({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 15,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.08),
        ),
        boxShadow: AppColors.softShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.09),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: AppColors.primary,
              size: 21,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkGreen,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _settingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.08),
        ),
        boxShadow: AppColors.softShadow,
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 6,
        ),
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.09),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: AppColors.primary,
            size: 21,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13,
            color: AppColors.darkGreen,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.secondaryText,
          ),
        ),
        trailing: Icon(
          isArabic
              ? Icons.chevron_left_rounded
              : Icons.chevron_right_rounded,
          color: AppColors.secondaryText,
        ),
        onTap: onTap,
      ),
    );
  }
}
