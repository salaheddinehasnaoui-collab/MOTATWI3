
import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../../theme/app_colors.dart';
import '../welcome_screen.dart';

class AssociationProfileScreen extends StatefulWidget {
  final String selectedLanguage;

  const AssociationProfileScreen({
    super.key,
    this.selectedLanguage = 'Français',
  });

  @override
  State<AssociationProfileScreen> createState() =>
      _AssociationProfileScreenState();
}

class _AssociationProfileScreenState
    extends State<AssociationProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  final nomController = TextEditingController();
  final descriptionController = TextEditingController();
  final emailController = TextEditingController();
  final telephoneController = TextEditingController();
  final adresseController = TextEditingController();

  bool isLoading = true;
  bool isSaving = false;
  bool isLoggingOut = false;

  int? selectedCityId;
  List<Map<String, dynamic>> cities = [];

  String verificationStatus = 'pending';
  String? logoUrl;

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

  @override
  void dispose() {
    nomController.dispose();
    descriptionController.dispose();
    emailController.dispose();
    telephoneController.dispose();
    adresseController.dispose();
    super.dispose();
  }

  Map<String, dynamic> asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return {};
  }

  List<Map<String, dynamic>> extractList(
    dynamic response,
    String key,
  ) {
    final data = asMap(response);
    final value = data[key];

    if (value is List) {
      return value.map((e) => asMap(e)).toList();
    }

    final pagination = asMap(value);
    final items = pagination['data'];

    if (items is List) {
      return items.map((e) => asMap(e)).toList();
    }

    return [];
  }

  Future<void> loadProfile() async {
    if (mounted) {
      setState(() => isLoading = true);
    }

    try {
      final results = await Future.wait([
        ApiService.get('association/profile'),
        ApiService.get('cities'),
      ]);

      if (!mounted) return;

      if (results[0]['success'] == true) {
        final data = asMap(results[0]['data']);
        final association = asMap(
          data['association'] ?? data['profile'] ?? data['data'],
        );

        final profile = association.isNotEmpty ? association : data;

        nomController.text = profile['nom']?.toString() ?? '';
        descriptionController.text =
            profile['description']?.toString() ?? '';
        emailController.text = profile['email']?.toString() ?? '';
        telephoneController.text =
            profile['telephone']?.toString() ?? '';
        adresseController.text = profile['adresse']?.toString() ?? '';

        selectedCityId = int.tryParse(
          profile['city_id']?.toString() ?? '',
        );

        verificationStatus =
            profile['statut_verification']?.toString() ?? 'pending';

        logoUrl = profile['logo']?.toString();
      } else {
        showMessage(
          results[0]['message']?.toString() ??
              tr(
                'Impossible de charger le profil.',
                'Unable to load profile.',
                'تعذر تحميل الملف الشخصي.',
              ),
          isError: true,
        );
      }

      if (results[1]['success'] == true) {
        cities = extractList(results[1]['data'], 'cities');
      }
    } catch (e) {
      debugPrint('Association profile loading error: $e');

      if (mounted) {
        showMessage(
          tr(
            'Erreur lors du chargement du profil.',
            'Error loading profile.',
            'حدث خطأ أثناء تحميل الملف الشخصي.',
          ),
          isError: true,
        );
      }
    }

    if (mounted) {
      setState(() => isLoading = false);
    }
  }

  String cityName(Map<String, dynamic> city) {
    if (isArabic) {
      return city['nom_ar']?.toString() ??
          city['nom_fr']?.toString() ??
          city['nom_en']?.toString() ??
          '';
    }

    if (isEnglish) {
      return city['nom_en']?.toString() ??
          city['nom_fr']?.toString() ??
          city['nom_ar']?.toString() ??
          '';
    }

    return city['nom_fr']?.toString() ??
        city['nom_en']?.toString() ??
        city['nom_ar']?.toString() ??
        '';
  }

  String get verificationLabel {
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
      default:
        return tr(
          'En attente de vérification',
          'Verification pending',
          'في انتظار التحقق',
        );
    }
  }

  String get verificationDescription {
    switch (verificationStatus) {
      case 'verified':
        return tr(
          'Votre association est vérifiée. Vous pouvez publier vos activités.',
          'Your association is verified. You can publish activities.',
          'تم توثيق جمعيتك. يمكنك الآن نشر الأنشطة.',
        );
      case 'rejected':
        return tr(
          'Votre demande de vérification a été refusée. Veuillez contacter l’administration.',
          'Your verification request was rejected. Please contact the administration.',
          'تم رفض طلب التحقق. يرجى التواصل مع الإدارة.',
        );
      default:
        return tr(
          'Votre demande est en cours de traitement par l’administration.',
          'Your request is being reviewed by the administration.',
          'طلبك قيد المراجعة من طرف الإدارة.',
        );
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

  IconData get verificationIcon {
    switch (verificationStatus) {
      case 'verified':
        return Icons.verified_outlined;
      case 'rejected':
        return Icons.cancel_outlined;
      default:
        return Icons.hourglass_empty;
    }
  }

  Future<void> saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    if (selectedCityId == null) {
      showMessage(
        tr(
          'Veuillez sélectionner une ville.',
          'Please select a city.',
          'يرجى اختيار المدينة.',
        ),
        isError: true,
      );
      return;
    }

    setState(() => isSaving = true);

    final body = {
      'nom': nomController.text.trim(),
      'description': descriptionController.text.trim(),
      'email': emailController.text.trim(),
      'telephone': telephoneController.text.trim(),
      'adresse': adresseController.text.trim(),
      'city_id': selectedCityId,
    };

    try {
      final response = await ApiService.put(
        'association/profile',
        body,
      );

      if (!mounted) return;

      setState(() => isSaving = false);

      if (response['success'] == true) {
        showMessage(
          tr(
            'Profil modifié avec succès.',
            'Profile updated successfully.',
            'تم تحديث الملف الشخصي بنجاح.',
          ),
        );
        await loadProfile();
      } else {
        showMessage(
          response['message']?.toString() ??
              tr(
                'Impossible de modifier le profil.',
                'Unable to update profile.',
                'تعذر تحديث الملف الشخصي.',
              ),
          isError: true,
        );
      }
    } catch (e) {
      if (!mounted) return;

      setState(() => isSaving = false);

      showMessage(
        tr(
          'Erreur lors de la modification du profil.',
          'Error updating profile.',
          'حدث خطأ أثناء تحديث الملف الشخصي.',
        ),
        isError: true,
      );
    }
  }

  Future<void> confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            tr('Déconnexion', 'Log out', 'تسجيل الخروج'),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.darkGreen,
            ),
          ),
          content: Text(
            tr(
              'Voulez-vous vraiment vous déconnecter de votre compte ?',
              'Are you sure you want to log out of your account?',
              'هل أنت متأكد أنك تريد تسجيل الخروج من حسابك؟',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(tr('Annuler', 'Cancel', 'إلغاء')),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(tr('Déconnexion', 'Log out', 'تسجيل الخروج')),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await logout();
    }
  }

  Future<void> logout() async {
    if (isLoggingOut) return;

    setState(() => isLoggingOut = true);

    try {
      await ApiService.post('logout', {});
    } catch (e) {
      debugPrint('Logout API error: $e');
    }

    ApiService.token = null;

    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => WelcomeScreen(
          selectedLanguage: widget.selectedLanguage,
        ),
      ),
      (route) => false,
    );
  }

  void showMessage(String message, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            isError ? AppColors.error : AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget buildSectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: AppColors.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 11),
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
      ),
    );
  }

  Widget buildTextField({
    required String label,
    required IconData icon,
    required TextEditingController controller,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        validator: validator,
        style: const TextStyle(
          fontSize: 14,
          color: AppColors.darkGreen,
        ),
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(
            icon,
            color: AppColors.primary,
            size: 21,
          ),
          filled: true,
          fillColor: AppColors.background,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 16,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
              color: Colors.grey.shade200,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: AppColors.primary,
              width: 1.4,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: AppColors.error,
            ),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: AppColors.error,
              width: 1.4,
            ),
          ),
        ),
      ),
    );
  }

  Widget buildVerificationCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: verificationColor.withOpacity(0.09),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: verificationColor.withOpacity(0.25),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: verificationColor.withOpacity(0.13),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              verificationIcon,
              color: verificationColor,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  verificationLabel,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: verificationColor,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  verificationDescription,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: AppColors.secondaryText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildLogo() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 22,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 14,
            offset: const Offset(0, 5),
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
                color: AppColors.primary.withOpacity(0.2),
                width: 2,
              ),
            ),
            child: CircleAvatar(
              radius: 43,
              backgroundColor: AppColors.primary.withOpacity(0.10),
              backgroundImage:
                  logoUrl != null && logoUrl!.isNotEmpty
                      ? NetworkImage(logoUrl!)
                      : null,
              child: logoUrl == null || logoUrl!.isEmpty
                  ? const Icon(
                      Icons.business_outlined,
                      size: 38,
                      color: AppColors.primary,
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 13),
          Text(
            nomController.text.isEmpty
                ? tr('Mon association', 'My association', 'جمعيتي')
                : nomController.text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.darkGreen,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            tr(
              'Profil de l’association',
              'Association profile',
              'الملف الشخصي للجمعية',
            ),
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildCityDropdown() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: DropdownButtonFormField<int>(
        value: cities.any(
          (city) =>
              int.tryParse(city['id'].toString()) == selectedCityId,
        )
            ? selectedCityId
            : null,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: tr('Ville', 'City', 'المدينة'),
          prefixIcon: const Icon(
            Icons.location_city_outlined,
            color: AppColors.primary,
          ),
          filled: true,
          fillColor: AppColors.background,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 15,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.grey.shade200),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: AppColors.primary,
              width: 1.4,
            ),
          ),
        ),
        items: cities.map((city) {
          final id = int.tryParse(city['id'].toString());

          if (id == null) return null;

          return DropdownMenuItem<int>(
            value: id,
            child: Text(cityName(city)),
          );
        }).whereType<DropdownMenuItem<int>>().toList(),
        onChanged: (value) {
          setState(() => selectedCityId = value);
        },
        validator: (value) {
          if (value == null) {
            return tr(
              'Veuillez sélectionner une ville',
              'Please select a city',
              'يرجى اختيار المدينة',
            );
          }
          return null;
        },
      ),
    );
  }

  Widget buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 53,
      child: ElevatedButton.icon(
        onPressed: isSaving ? null : saveProfile,
        icon: isSaving
            ? const SizedBox(
                width: 19,
                height: 19,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.save_outlined, size: 20),
        label: Text(
          isSaving
              ? tr('Enregistrement...', 'Saving...', 'جارٍ الحفظ...')
              : tr(
                  'Enregistrer les modifications',
                  'Save changes',
                  'حفظ التغييرات',
                ),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  Widget buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton.icon(
        onPressed: isLoggingOut ? null : confirmLogout,
        icon: isLoggingOut
            ? const SizedBox(
                width: 19,
                height: 19,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.error,
                ),
              )
            : const Icon(Icons.logout, size: 20),
        label: Text(
          isLoggingOut
              ? tr(
                  'Déconnexion...',
                  'Logging out...',
                  'جارٍ تسجيل الخروج...',
                )
              : tr(
                  'Se déconnecter',
                  'Log out',
                  'تسجيل الخروج',
                ),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.error,
          side: BorderSide(
            color: AppColors.error.withOpacity(0.5),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  Widget buildFormCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildSectionTitle(
              tr(
                'Informations générales',
                'General information',
                'المعلومات العامة',
              ),
              Icons.business_outlined,
            ),
            buildTextField(
              label: tr(
                'Nom de l’association',
                'Association name',
                'اسم الجمعية',
              ),
              icon: Icons.business_outlined,
              controller: nomController,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return tr(
                    'Le nom est obligatoire',
                    'Name is required',
                    'الاسم إجباري',
                  );
                }
                return null;
              },
            ),
            buildTextField(
              label: tr('Description', 'Description', 'الوصف'),
              icon: Icons.description_outlined,
              controller: descriptionController,
              maxLines: 4,
            ),
            const SizedBox(height: 5),
            buildSectionTitle(
              tr(
                'Coordonnées',
                'Contact information',
                'معلومات الاتصال',
              ),
              Icons.contact_mail_outlined,
            ),
            buildTextField(
              label: tr(
                'Adresse e-mail',
                'Email address',
                'البريد الإلكتروني',
              ),
              icon: Icons.email_outlined,
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return tr(
                    'L’e-mail est obligatoire',
                    'Email is required',
                    'البريد الإلكتروني إجباري',
                  );
                }

                if (!value.contains('@')) {
                  return tr(
                    'Adresse e-mail invalide',
                    'Invalid email address',
                    'البريد الإلكتروني غير صالح',
                  );
                }

                return null;
              },
            ),
            buildTextField(
              label: tr(
                'Téléphone',
                'Phone number',
                'رقم الهاتف',
              ),
              icon: Icons.phone_outlined,
              controller: telephoneController,
              keyboardType: TextInputType.phone,
            ),
            buildTextField(
              label: tr('Adresse', 'Address', 'العنوان'),
              icon: Icons.location_on_outlined,
              controller: adresseController,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return tr(
                    'L’adresse est obligatoire',
                    'Address is required',
                    'العنوان إجباري',
                  );
                }
                return null;
              },
            ),
            buildCityDropdown(),
            buildSaveButton(),
          ],
        ),
      ),
    );
  }

  Widget buildAccountCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildSectionTitle(
            tr('Compte', 'Account', 'الحساب'),
            Icons.manage_accounts_outlined,
          ),
          buildLogoutButton(),
        ],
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
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primary,
                  ),
                )
              : RefreshIndicator(
                  onRefresh: loadProfile,
                  color: AppColors.primary,
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverAppBar(
                        expandedHeight: 125,
                        pinned: true,
                        elevation: 0,
                        backgroundColor: AppColors.primary,
                        surfaceTintColor: Colors.transparent,
                        foregroundColor: Colors.white,
                        centerTitle: true,
                        title: Text(
                          tr('Mon profil', 'My profile', 'ملفي الشخصي'),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                        ),
                        actions: [
                          IconButton(
                            onPressed: isLoading ? null : loadProfile,
                            icon: const Icon(Icons.refresh),
                            tooltip: tr(
                              'Actualiser',
                              'Refresh',
                              'تحديث',
                            ),
                          ),
                        ],
                        flexibleSpace: FlexibleSpaceBar(
                          background: Container(
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Color(0xFF0F5C37),
                                  Color(0xFF1B7F4D),
                                ],
                              ),
                              borderRadius: BorderRadius.vertical(
                                bottom: Radius.circular(25),
                              ),
                            ),
                            child: SafeArea(
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: 15,
                                  ),
                                  child: Text(
                                    tr(
                                      'Gérez les informations de votre association',
                                      'Manage your association information',
                                      'قم بإدارة معلومات جمعيتك',
                                    ),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.85),
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(
                            bottom: Radius.circular(25),
                          ),
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(17, 20, 17, 30),
                        sliver: SliverList(
                          delegate: SliverChildListDelegate([
                            buildLogo(),
                            const SizedBox(height: 17),
                            buildVerificationCard(),
                            const SizedBox(height: 22),
                            buildFormCard(),
                            const SizedBox(height: 18),
                            buildAccountCard(),
                          ]),
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
