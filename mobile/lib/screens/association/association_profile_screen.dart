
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

  // ============================================================
  // LOGOUT
  // ============================================================

  Future<void> confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            tr(
              'Déconnexion',
              'Log out',
              'تسجيل الخروج',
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
                tr(
                  'Déconnexion',
                  'Log out',
                  'تسجيل الخروج',
                ),
              ),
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
      // Inform the backend that the user is logging out.
      await ApiService.post('logout', {});
    } catch (e) {
      debugPrint('Logout API error: $e');
    }

    // Clear the local authentication token.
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
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: AppColors.primary),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(
              color: AppColors.primary,
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }

  Widget buildVerificationCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: verificationColor.withOpacity(0.10),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: verificationColor.withOpacity(0.3),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            verificationIcon,
            color: verificationColor,
            size: 27,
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
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  verificationDescription,
                  style: const TextStyle(
                    fontSize: 13,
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
    return Center(
      child: Column(
        children: [
          CircleAvatar(
            radius: 48,
            backgroundColor:
            AppColors.primary.withOpacity(0.12),
            backgroundImage:
            logoUrl != null && logoUrl!.isNotEmpty
                ? NetworkImage(logoUrl!)
                : null,
            child: logoUrl == null || logoUrl!.isEmpty
                ? const Icon(
              Icons.business,
              size: 43,
              color: AppColors.primary,
            )
                : null,
          ),
          const SizedBox(height: 12),
          Text(
            nomController.text.isEmpty
                ? tr(
              'Mon association',
              'My association',
              'جمعيتي',
            )
                : nomController.text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 19,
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
              fontSize: 13,
            ),
          ),
        ],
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
            : const Icon(Icons.logout),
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
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.error,
          side: const BorderSide(color: AppColors.error),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
        ),
      ),
    );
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
      textDirection:
      isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          foregroundColor: Colors.white,
          title: Text(
            tr('Mon profil', 'My profile', 'ملفي الشخصي'),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: AppColors.primary,
          elevation: 0,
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
        ),
        body: isLoading
            ? const Center(
          child: CircularProgressIndicator(
            color: AppColors.primary,
          ),
        )
            : RefreshIndicator(
          onRefresh: loadProfile,
          color: AppColors.primary,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(18),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildLogo(),
                  const SizedBox(height: 24),

                  buildVerificationCard(),
                  const SizedBox(height: 25),

                  Text(
                    tr(
                      'Informations générales',
                      'General information',
                      'المعلومات العامة',
                    ),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkGreen,
                    ),
                  ),
                  const SizedBox(height: 16),

                  buildTextField(
                    label: tr(
                      'Nom de l’association',
                      'Association name',
                      'اسم الجمعية',
                    ),
                    icon: Icons.business_outlined,
                    controller: nomController,
                    validator: (value) {
                      if (value == null ||
                          value.trim().isEmpty) {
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
                    label: tr(
                      'Description',
                      'Description',
                      'الوصف',
                    ),
                    icon: Icons.description_outlined,
                    controller: descriptionController,
                    maxLines: 4,
                  ),

                  const SizedBox(height: 4),
                  Text(
                    tr(
                      'Coordonnées',
                      'Contact information',
                      'معلومات الاتصال',
                    ),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkGreen,
                    ),
                  ),
                  const SizedBox(height: 16),

                  buildTextField(
                    label: tr(
                      'Adresse e-mail',
                      'Email address',
                      'البريد الإلكتروني',
                    ),
                    icon: Icons.email_outlined,
                    controller: emailController,
                    keyboardType:
                    TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null ||
                          value.trim().isEmpty) {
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
                    label: tr(
                      'Adresse',
                      'Address',
                      'العنوان',
                    ),
                    icon: Icons.location_on_outlined,
                    controller: adresseController,
                    validator: (value) {
                      if (value == null ||
                          value.trim().isEmpty) {
                        return tr(
                          'L’adresse est obligatoire',
                          'Address is required',
                          'العنوان إجباري',
                        );
                      }
                      return null;
                    },
                  ),

                  Padding(
                    padding:
                    const EdgeInsets.only(bottom: 20),
                    child: DropdownButtonFormField<int>(
                      value: cities.any(
                            (city) =>
                        int.tryParse(
                          city['id'].toString(),
                        ) ==
                            selectedCityId,
                      )
                          ? selectedCityId
                          : null,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: tr(
                          'Ville',
                          'City',
                          'المدينة',
                        ),
                        prefixIcon: const Icon(
                          Icons.location_city,
                          color: AppColors.primary,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius:
                          BorderRadius.circular(13),
                        ),
                      ),
                      items: cities.map((city) {
                        final id = int.tryParse(
                          city['id'].toString(),
                        );

                        if (id == null) return null;

                        return DropdownMenuItem<int>(
                          value: id,
                          child: Text(cityName(city)),
                        );
                      }).whereType<DropdownMenuItem<int>>()
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedCityId = value;
                        });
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
                  ),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed:
                      isSaving ? null : saveProfile,
                      icon: isSaving
                          ? const SizedBox(
                        width: 19,
                        height: 19,
                        child:
                        CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                          : const Icon(Icons.save_outlined),
                      label: Text(
                        isSaving
                            ? tr(
                          'Enregistrement...',
                          'Saving...',
                          'جارٍ الحفظ...',
                        )
                            : tr(
                          'Enregistrer les modifications',
                          'Save changes',
                          'حفظ التغييرات',
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(13),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),
                  const Divider(),
                  const SizedBox(height: 15),

                  Text(
                    tr(
                      'Compte',
                      'Account',
                      'الحساب',
                    ),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkGreen,
                    ),
                  ),
                  const SizedBox(height: 14),

                  buildLogoutButton(),

                  const SizedBox(height: 25),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
    );
  }
}
