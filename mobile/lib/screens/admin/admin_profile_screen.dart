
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
      ),
    );
  }

  Future<void> showLogoutDialog() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(tr('Déconnexion', 'Logout', 'تسجيل الخروج')),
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
          elevation: 0,
          scrolledUnderElevation: 0,
          foregroundColor: Colors.white,
          backgroundColor: AppColors.primary,
          title: Text(
            tr('Mon profil', 'My profile', 'ملفي الشخصي'),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            IconButton(
              onPressed: isLoading ? null : loadProfile,
              icon: const Icon(Icons.refresh),
              tooltip: tr('Actualiser', 'Refresh', 'تحديث'),
            ),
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
            const Icon(
              Icons.error_outline,
              color: AppColors.error,
              size: 45,
            ),
            const SizedBox(height: 12),
            Text(errorMessage!, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: loadProfile,
              icon: const Icon(Icons.refresh),
              label: Text(tr('Réessayer', 'Retry', 'إعادة المحاولة')),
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
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 15),
            CircleAvatar(
              radius: 52,
              backgroundColor: AppColors.primary.withValues(alpha: 0.12),
              child: const Icon(
                Icons.admin_panel_settings,
                size: 55,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              fullName,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.darkGreen,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              tr('Administrateur', 'Administrator', 'المسؤول'),
              style: const TextStyle(color: AppColors.secondaryText),
            ),
            const SizedBox(height: 5),
            Text(
              tr(
                'Gestion de la plateforme MOTATWI3',
                'MOTATWI3 platform management',
                'إدارة منصة متطوع',
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.secondaryText),
            ),
            const SizedBox(height: 30),
            _sectionTitle(
              tr(
                'Informations personnelles',
                'Personal information',
                'المعلومات الشخصية',
              ),
            ),
            const SizedBox(height: 15),
            _infoField(
              label: tr('Nom complet', 'Full name', 'الاسم الكامل'),
              value: fullName,
              icon: Icons.person_outline,
            ),
            const SizedBox(height: 15),
            _infoField(
              label: tr('Adresse e-mail', 'Email address', 'البريد الإلكتروني'),
              value: email,
              icon: Icons.email_outlined,
            ),
            const SizedBox(height: 15),
            _infoField(
              label: tr('Téléphone', 'Phone', 'الهاتف'),
              value: phone,
              icon: Icons.phone_outlined,
            ),
            const SizedBox(height: 15),
            _infoField(
              label: tr('Langue du compte', 'Account language', 'لغة الحساب'),
              value: language,
              icon: Icons.language,
            ),
            const SizedBox(height: 12),
            _infoNotice(),
            const SizedBox(height: 30),
            _sectionTitle(tr('Paramètres', 'Settings', 'الإعدادات')),
            const SizedBox(height: 12),
            _settingsTile(
              icon: Icons.lock_outline,
              title: tr(
                'Modifier le mot de passe',
                'Change password',
                'تغيير كلمة المرور',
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
              title: tr('Notifications', 'Notifications', 'الإشعارات'),
              onTap: () => showMessage(
                tr(
                  'Paramètres des notifications prochainement.',
                  'Notification settings coming soon.',
                  'إعدادات الإشعارات قريباً.',
                ),
              ),
            ),
            _settingsTile(
              icon: Icons.info_outline,
              title: tr(
                'À propos de MOTATWI3',
                'About MOTATWI3',
                'حول متطوع',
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
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: isLoggingOut ? null : showLogoutDialog,
                icon: isLoggingOut
                    ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Icon(Icons.logout, color: AppColors.error),
                label: Text(
                  isLoggingOut
                      ? tr(
                    'Déconnexion...',
                    'Logging out...',
                    'جار تسجيل الخروج...',
                  )
                      : tr('Déconnexion', 'Logout', 'تسجيل الخروج'),
                  style: const TextStyle(color: AppColors.error),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.error),
                ),
              ),
            ),
            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }

  Widget _infoNotice() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: AppColors.accent),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              tr(
                'Les informations du profil sont affichées depuis votre compte. La modification sera disponible lorsqu’une route dédiée sera ajoutée au backend.',
                'Profile information is displayed from your account. Editing will be available when a dedicated backend endpoint is added.',
                'تُعرض معلومات الملف الشخصي من حسابك. ستتوفر إمكانية التعديل عند إضافة مسار مخصص في الخادم.',
              ),
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Align(
      alignment: isArabic ? Alignment.centerRight : Alignment.centerLeft,
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
          color: AppColors.darkGreen,
        ),
      ),
    );
  }

  Widget _infoField({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.grey.withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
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
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon, color: AppColors.primary),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
