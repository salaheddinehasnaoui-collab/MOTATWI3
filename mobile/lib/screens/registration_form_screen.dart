
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../services/api_service.dart';

class RegistrationFormScreen extends StatefulWidget {
  final String selectedLanguage;
  final String selectedRole;

  const RegistrationFormScreen({
    super.key,
    required this.selectedLanguage,
    required this.selectedRole,
  });

  @override
  State<RegistrationFormScreen> createState() =>
      _RegistrationFormScreenState();
}

class _RegistrationFormScreenState extends State<RegistrationFormScreen> {
  static const Color green = Color(0xFF087B50);
  static const Color darkGreen = Color(0xFF07563C);
  static const Color paleGreen = Color(0xFFEAF5EF);
  static const Color orange = Color(0xFFE58A36);

  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final prenomController = TextEditingController();
  final representativeFirstNameController = TextEditingController();
  final representativeLastNameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  List<Map<String, dynamic>> cities = [];
  int? selectedCityId;

  bool isLoadingCities = false;
  bool obscurePassword = true;
  bool obscureConfirmPassword = true;
  bool isLoading = false;

  String? citiesError;

  bool get isArabic => widget.selectedLanguage == 'العربية';
  bool get isAssociation => widget.selectedRole == 'association';
  String get currentFont => isArabic ? 'Cairo' : 'Inter';

  String get apiLanguage {
    switch (widget.selectedLanguage) {
      case 'English':
        return 'en';
      case 'العربية':
        return 'ar';
      default:
        return 'fr';
    }
  }

  String translate(String fr, String en, String ar) {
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
    loadCities();
  }

  @override
  void dispose() {
    nameController.dispose();
    prenomController.dispose();
    representativeFirstNameController.dispose();
    representativeLastNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    addressController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  // Load cities from Laravel API.
  Future<void> loadCities() async {
    if (!mounted) return;

    setState(() {
      isLoadingCities = true;
      citiesError = null;
    });

    try {
      final result = await ApiService.get('cities');

      if (!mounted) return;

      if (result['success'] == true) {
        final data = result['data'];
        final cityList = data is Map ? data['cities'] : null;

        if (cityList is List) {
          final loadedCities = cityList
              .whereType<Map>()
              .map((city) => Map<String, dynamic>.from(city))
              .toList();

          setState(() {
            cities = loadedCities;
            isLoadingCities = false;

            if (cities.isEmpty) {
              citiesError = translate(
                'Aucune ville disponible.',
                'No cities available.',
                'لا توجد مدن متاحة.',
              );
            } else if (selectedCityId != null &&
                !cities.any(
                  (city) =>
                      int.tryParse(city['id'].toString()) ==
                      selectedCityId,
                )) {
              selectedCityId = null;
            }
          });
        } else {
          setState(() {
            isLoadingCities = false;
            citiesError = translate(
              'Format des villes invalide.',
              'Invalid cities response.',
              'بيانات المدن غير صالحة.',
            );
          });
        }
      } else {
        setState(() {
          isLoadingCities = false;
          citiesError = result['message']?.toString() ??
              translate(
                'Impossible de charger les villes.',
                'Could not load cities.',
                'تعذر تحميل المدن.',
              );
        });
      }
    } catch (_) {
      if (!mounted) return;

      setState(() {
        isLoadingCities = false;
        citiesError = translate(
          'Erreur lors du chargement des villes.',
          'Error loading cities.',
          'حدث خطأ أثناء تحميل المدن.',
        );
      });
    }
  }

  String getCityName(Map<String, dynamic> city) {
    if (isArabic) {
      return city['nom_ar']?.toString().isNotEmpty == true
          ? city['nom_ar'].toString()
          : city['nom_fr']?.toString() ?? '';
    }

    if (widget.selectedLanguage == 'English') {
      return city['nom_en']?.toString().isNotEmpty == true
          ? city['nom_en'].toString()
          : city['nom_fr']?.toString() ?? '';
    }

    return city['nom_fr']?.toString() ?? '';
  }

  InputDecoration inputDecoration(
    String label,
    IconData icon, {
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: label,
      hintStyle: const TextStyle(
        color: Color(0xFF89918E),
        fontSize: 13,
      ),
      prefixIcon: Icon(
        icon,
        color: const Color(0xFF657486),
        size: 20,
      ),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: const Color(0xFFF7F9F8),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 16,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: const BorderSide(color: Color(0xFFE7ECE9)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: const BorderSide(color: green, width: 1.4),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
    );
  }

  Widget buildField({
    required String label,
    required IconData icon,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    TextInputAction textInputAction = TextInputAction.next,
    bool isPassword = false,
    bool obscure = false,
    VoidCallback? togglePassword,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        obscureText: obscure,
        textDirection: TextDirection.ltr,
        decoration: inputDecoration(
          label,
          icon,
          suffixIcon: isPassword
              ? IconButton(
                  onPressed: togglePassword,
                  icon: Icon(
                    obscure
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: const Color(0xFF657486),
                    size: 20,
                  ),
                )
              : null,
        ),
        validator: validator ??
            (value) {
              if (value == null || value.trim().isEmpty) {
                return translate(
                  'Ce champ est obligatoire.',
                  'This field is required.',
                  'هذا الحقل مطلوب.',
                );
              }
              return null;
            },
      ),
    );
  }
  Widget buildCityDropdown() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: DropdownButtonFormField<int>(
        initialValue: selectedCityId,
        isExpanded: true,
        decoration: inputDecoration(
          translate('Ville', 'City', 'المدينة'),
          Icons.location_city_outlined,
        ),
        hint: Text(
          translate(
            'Sélectionnez votre ville',
            'Select your city',
            'اختر مدينتك',
          ),
          style: const TextStyle(fontSize: 13),
        ),
        items: cities.map((city) {
          final id = int.tryParse(city['id'].toString());

          return DropdownMenuItem<int>(
            value: id,
            child: Text(
              getCityName(city),
              overflow: TextOverflow.ellipsis,
            ),
          );
        }).where((item) => item.value != null).toList(),
        onChanged: (value) {
          setState(() {
            selectedCityId = value;
          });
        },
        validator: (value) {
          if (value == null) {
            return translate(
              'Veuillez sélectionner une ville.',
              'Please select a city.',
              'يرجى اختيار المدينة.',
            );
          }
          return null;
        },
      ),
    );
  }

  String getServerErrorMessage(Map<String, dynamic> result) {
    final errors = result['errors'];

    if (errors is Map && errors.isNotEmpty) {
      final firstError = errors.values.first;

      if (firstError is List && firstError.isNotEmpty) {
        return firstError.first.toString();
      }

      return firstError.toString();
    }

    return result['message']?.toString() ??
        translate(
          'Une erreur est survenue.',
          'Something went wrong.',
          'حدث خطأ ما.',
        );
  }

  void showMessage(String message, {bool success = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: success ? green : AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  // Volunteer registration.
  Future<void> registerVolunteer() async {
    if (!formKey.currentState!.validate()) return;

    if (selectedCityId == null) {
      showMessage(
        translate(
          'Veuillez sélectionner une ville.',
          'Please select a city.',
          'يرجى اختيار المدينة.',
        ),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final result = await ApiService.post(
        'register',
        {
          'nom': nameController.text.trim(),
          'prenom': prenomController.text.trim(),
          'email': emailController.text.trim(),
          'telephone': phoneController.text.trim(),
          'city_id': selectedCityId,
          'password': passwordController.text,
          'password_confirmation': confirmPasswordController.text,
          'langue': apiLanguage,
        },
      );

      if (!mounted) return;

      if (result['success'] == true) {
        showMessage(
          translate(
            'Votre compte a été créé avec succès !',
            'Your account was created successfully!',
            'تم إنشاء حسابك بنجاح!',
          ),
          success: true,
        );
      } else {
        showMessage(getServerErrorMessage(result));
      }
    } catch (_) {
      if (!mounted) return;

      showMessage(
        translate(
          'Impossible de contacter le serveur.',
          'Unable to contact the server.',
          'تعذر الاتصال بالخادم.',
        ),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  // Association registration.
  Future<void> registerAssociation() async {
    if (!formKey.currentState!.validate()) return;

    if (selectedCityId == null) {
      showMessage(
        translate(
          'Veuillez sélectionner une ville.',
          'Please select a city.',
          'يرجى اختيار المدينة.',
        ),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final result = await ApiService.post(
        'association/register',
        {
          'nom': nameController.text.trim(),
          'prenom_responsable':
              representativeFirstNameController.text.trim(),
          'nom_responsable':
              representativeLastNameController.text.trim(),
          'email': emailController.text.trim(),
          'telephone': phoneController.text.trim(),
          'adresse': addressController.text.trim(),
          'city_id': selectedCityId,
          'password': passwordController.text,
          'password_confirmation': confirmPasswordController.text,
        },
      );

      if (!mounted) return;

      if (result['success'] == true) {
        showMessage(
          translate(
            'Inscription réussie ! Votre association est en attente de vérification.',
            'Registration successful! Your association is waiting for verification.',
            'تم التسجيل بنجاح! جمعيتك في انتظار التحقق.',
          ),
          success: true,
        );
      } else {
        showMessage(getServerErrorMessage(result));
      }
    } catch (_) {
      if (!mounted) return;

      showMessage(
        translate(
          'Impossible de contacter le serveur.',
          'Unable to contact the server.',
          'تعذر الاتصال بالخادم.',
        ),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Widget buildSectionTitle(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w900,
              color: darkGreen,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 13,
              height: 1.5,
              color: Color(0xFF78827D),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildFormSection({
    required String title,
    required Widget child,
    IconData icon = Icons.person_outline_rounded,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 17),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: const Color(0xFFEDF0EE)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 38,
                width: 38,
                decoration: BoxDecoration(
                  color: paleGreen,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: green, size: 20),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: darkGreen,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          child,
        ],
      ),
    );
  }

  Widget buildCitySectionContent() {
    if (isLoadingCities) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: CircularProgressIndicator(color: green),
        ),
      );
    }

    if (citiesError != null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF1EF),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              citiesError!,
              style: const TextStyle(
                color: AppColors.error,
                fontSize: 13,
              ),
            ),
            TextButton.icon(
              onPressed: loadCities,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(
                translate('Réessayer', 'Retry', 'إعادة المحاولة'),
              ),
            ),
          ],
        ),
      );
    }

    return buildCityDropdown();
  }

  Widget buildSubmitButton() {
    final disabled = isLoading ||
        isLoadingCities ||
        citiesError != null ||
        cities.isEmpty;

    return SizedBox(
      width: double.infinity,
      height: 53,
      child: ElevatedButton(
        onPressed: disabled
            ? null
            : () {
                if (isAssociation) {
                  registerAssociation();
                } else {
                  registerVolunteer();
                }
              },
        style: ElevatedButton.styleFrom(
          backgroundColor: green,
          disabledBackgroundColor: AppColors.disabled,
          foregroundColor: Colors.white,
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.2,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    translate(
                      'Créer mon compte',
                      'Create my account',
                      'إنشاء حسابي',
                    ),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 9),
                  Icon(
                    isArabic
                        ? Icons.arrow_back_rounded
                        : Icons.arrow_forward_rounded,
                    size: 20,
                  ),
                ],
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final roleTitle = isAssociation
        ? translate('Association', 'Association', 'جمعية')
        : translate('Bénévole', 'Volunteer', 'متطوع');

    final textTheme = Theme.of(context).textTheme.apply(
          fontFamily: currentFont,
        );

    return Theme(
      data: Theme.of(context).copyWith(
        textTheme: textTheme,
        primaryTextTheme: Theme.of(context).primaryTextTheme.apply(
              fontFamily: currentFont,
            ),
      ),
      child: Directionality(
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: Scaffold(
          backgroundColor: const Color(0xFFFCFDFC),
          appBar: AppBar(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            leading: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: darkGreen,
                size: 19,
              ),
            ),
            title: Text(
              translate(
                'Inscription',
                'Registration',
                'إنشاء حساب',
              ),
              style: const TextStyle(
                color: darkGreen,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            centerTitle: true,
          ),
          body: Stack(
            children: [
              SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(21, 12, 21, 35),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: Form(
                        key: formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: 5),

                            // Logo
                            Center(
                              child: Container(
                                width: 70,
                                height: 70,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: green.withValues(alpha: 0.10),
                                      blurRadius: 17,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.volunteer_activism_rounded,
                                  color: green,
                                  size: 48,
                                ),
                              ),
                            ),

                            const SizedBox(height: 5),

                            const Text(
                              'MOTATWI3',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: green,
                                fontSize: 25,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.7,
                              ),
                            ),

                            const SizedBox(height: 23),

                            // Role indicator
                            Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 15,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: isAssociation
                                      ? const Color(0xFFFFF1E5)
                                      : paleGreen,
                                  borderRadius: BorderRadius.circular(25),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      isAssociation
                                          ? Icons.groups_rounded
                                          : Icons.volunteer_activism_rounded,
                                      size: 17,
                                      color: isAssociation ? orange : green,
                                    ),
                                    const SizedBox(width: 7),
                                    Text(
                                      roleTitle,
                                      style: TextStyle(
                                        color: isAssociation
                                            ? const Color(0xFFB96822)
                                            : darkGreen,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: 20),

                            buildSectionTitle(
                              translate(
                                'Créer votre compte',
                                'Create your account',
                                'أنشئ حسابك',
                              ),
                              translate(
                                'Remplissez les informations ci-dessous pour rejoindre la communauté MOTATWI3.',
                                'Fill in the information below to join the MOTATWI3 community.',
                                'أدخل المعلومات التالية للانضمام إلى مجتمع MOTATWI3.',
                              ),
                            ),

                            // Personal information
                            buildFormSection(
                              title: translate(
                                'Informations personnelles',
                                'Personal information',
                                'المعلومات الشخصية',
                              ),
                              icon: Icons.person_outline_rounded,
                              child: Column(
                                children: [
                                  if (isAssociation) ...[
                                    buildField(
                                      label: translate(
                                        'Nom de l’association',
                                        'Association name',
                                        'اسم الجمعية',
                                      ),
                                      icon: Icons.groups_outlined,
                                      controller: nameController,
                                    ),
                                    buildField(
                                      label: translate(
                                        'Prénom du responsable',
                                        'Representative first name',
                                        'الاسم الشخصي للمسؤول',
                                      ),
                                      icon: Icons.person_outline,
                                      controller:
                                          representativeFirstNameController,
                                    ),
                                    buildField(
                                      label: translate(
                                        'Nom du responsable',
                                        'Representative last name',
                                        'النسب للمسؤول',
                                      ),
                                      icon: Icons.person_outline,
                                      controller:
                                          representativeLastNameController,
                                    ),
                                  ] else ...[
                                    buildField(
                                      label: translate(
                                        'Nom',
                                        'Last name',
                                        'النسب',
                                      ),
                                      icon: Icons.person_outline,
                                      controller: nameController,
                                    ),
                                    buildField(
                                      label: translate(
                                        'Prénom',
                                        'First name',
                                        'الاسم الشخصي',
                                      ),
                                      icon: Icons.person_outline,
                                      controller: prenomController,
                                    ),
                                  ],
                                  buildField(
                                    label: translate(
                                      'Adresse e-mail',
                                      'Email address',
                                      'البريد الإلكتروني',
                                    ),
                                    icon: Icons.mail_outline_rounded,
                                    controller: emailController,
                                    keyboardType: TextInputType.emailAddress,
                                    validator: (value) {
                                      if (value == null ||
                                          value.trim().isEmpty) {
                                        return translate(
                                          'Veuillez saisir votre e-mail.',
                                          'Please enter your email.',
                                          'يرجى إدخال البريد الإلكتروني.',
                                        );
                                      }

                                      if (!RegExp(
                                        r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                                      ).hasMatch(value.trim())) {
                                        return translate(
                                          'Adresse e-mail invalide.',
                                          'Invalid email address.',
                                          'البريد الإلكتروني غير صالح.',
                                        );
                                      }

                                      return null;
                                    },
                                  ),
                                  buildField(
                                    label: translate(
                                      'Téléphone (facultatif)',
                                      'Phone (optional)',
                                      'رقم الهاتف (اختياري)',
                                    ),
                                    icon: Icons.phone_outlined,
                                    controller: phoneController,
                                    keyboardType: TextInputType.phone,
                                    validator: (_) => null,
                                  ),
                                ],
                              ),
                            ),

                            // Location
                            buildFormSection(
                              title: translate(
                                'Localisation',
                                'Location',
                                'الموقع',
                              ),
                              icon: Icons.location_on_outlined,
                              child: Column(
                                children: [
                                  buildCitySectionContent(),
                                  if (isAssociation)
                                    buildField(
                                      label: translate(
                                        'Adresse de l’association',
                                        'Association address',
                                        'عنوان الجمعية',
                                      ),
                                      icon: Icons.location_on_outlined,
                                      controller: addressController,
                                    ),
                                ],
                              ),
                            ),

                            // Security
                            buildFormSection(
                              title: translate(
                                'Sécurité du compte',
                                'Account security',
                                'أمان الحساب',
                              ),
                              icon: Icons.lock_outline_rounded,
                              child: Column(
                                children: [
                                  buildField(
                                    label: translate(
                                      'Mot de passe',
                                      'Password',
                                      'كلمة المرور',
                                    ),
                                    icon: Icons.lock_outline_rounded,
                                    controller: passwordController,
                                    isPassword: true,
                                    obscure: obscurePassword,
                                    togglePassword: () {
                                      setState(() {
                                        obscurePassword = !obscurePassword;
                                      });
                                    },
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return translate(
                                          'Veuillez saisir un mot de passe.',
                                          'Please enter a password.',
                                          'يرجى إدخال كلمة المرور.',
                                        );
                                      }

                                      if (value.length < 8) {
                                        return translate(
                                          '8 caractères minimum.',
                                          'At least 8 characters.',
                                          'يجب أن تتكون من 8 أحرف على الأقل.',
                                        );
                                      }

                                      return null;
                                    },
                                  ),
                                  buildField(
                                    label: translate(
                                      'Confirmer le mot de passe',
                                      'Confirm password',
                                      'تأكيد كلمة المرور',
                                    ),
                                    icon: Icons.lock_outline_rounded,
                                    controller: confirmPasswordController,
                                    isPassword: true,
                                    obscure: obscureConfirmPassword,
                                    togglePassword: () {
                                      setState(() {
                                        obscureConfirmPassword =
                                            !obscureConfirmPassword;
                                      });
                                    },
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return translate(
                                          'Veuillez confirmer le mot de passe.',
                                          'Please confirm your password.',
                                          'يرجى تأكيد كلمة المرور.',
                                        );
                                      }

                                      if (value != passwordController.text) {
                                        return translate(
                                          'Les mots de passe ne correspondent pas.',
                                          'Passwords do not match.',
                                          'كلمتا المرور غير متطابقتين.',
                                        );
                                      }

                                      return null;
                                    },
                                  ),

                                  // Password hint
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: paleGreen,
                                      borderRadius: BorderRadius.circular(13),
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Icon(
                                          Icons.info_outline_rounded,
                                          size: 18,
                                          color: green,
                                        ),
                                        const SizedBox(width: 9),
                                        Expanded(
                                          child: Text(
                                            translate(
                                              'Votre mot de passe doit contenir au moins 8 caractères.',
                                              'Your password must contain at least 8 characters.',
                                              'يجب أن تتكون كلمة المرور من 8 أحرف على الأقل.',
                                            ),
                                            style: const TextStyle(
                                              color: darkGreen,
                                              fontSize: 11,
                                              height: 1.5,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 4),

                            buildSubmitButton(),

                            const SizedBox(height: 17),

                            Text(
                              translate(
                                'En créant votre compte, vous rejoignez la communauté MOTATWI3.',
                                'By creating your account, you join the MOTATWI3 community.',
                                'بإنشاء حسابك، تنضم إلى مجتمع MOTATWI3.',
                              ),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFF7C8580),
                                fontSize: 11,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Decorative leaves
              Positioned(
                bottom: -25,
                left: -20,
                child: IgnorePointer(
                  child: Transform.rotate(
                    angle: -0.5,
                    child: Icon(
                      Icons.eco_rounded,
                      size: 105,
                      color: green.withValues(alpha: 0.08),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: -25,
                right: -20,
                child: IgnorePointer(
                  child: Transform.rotate(
                    angle: 0.5,
                    child: Icon(
                      Icons.eco_rounded,
                      size: 115,
                      color: green.withValues(alpha: 0.11),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
