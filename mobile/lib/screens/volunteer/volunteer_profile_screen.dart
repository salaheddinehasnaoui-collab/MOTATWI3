
import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../../theme/app_colors.dart';
import '../welcome_screen.dart';
import 'volunteer_skills_screen.dart';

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
  final _formKey = GlobalKey<FormState>();

  final TextEditingController bioController = TextEditingController();
  final TextEditingController availabilityController =
  TextEditingController();

  bool isLoading = true;
  bool isSaving = false;
  bool isLoggingOut = false;

  String? errorMessage;

  Map<String, dynamic> user = {};
  Map<String, dynamic> profile = {};

  List<dynamic> cities = [];

  int? selectedCityId;
  DateTime? selectedBirthDate;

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
    bioController.dispose();
    availabilityController.dispose();
    super.dispose();
  }

  Future<void> loadProfile() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    final responses = await Future.wait([
      ApiService.get('volunteer/profile'),
      ApiService.get('cities'),
    ]);

    if (!mounted) return;

    final profileResponse = responses[0];
    final citiesResponse = responses[1];

    if (profileResponse['success'] != true) {
      setState(() {
        errorMessage = profileResponse['message'] ??
            tr(
              'Impossible de charger votre profil.',
              'Unable to load your profile.',
              'تعذر تحميل ملفك الشخصي.',
            );
        isLoading = false;
      });
      return;
    }

    final data = profileResponse['data'];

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

    final receivedUser = data['user'];
    final receivedProfile = data['profile'];

    final newUser = receivedUser is Map
        ? Map<String, dynamic>.from(receivedUser)
        : <String, dynamic>{};

    final newProfile = receivedProfile is Map
        ? Map<String, dynamic>.from(receivedProfile)
        : <String, dynamic>{};

    List<dynamic> newCities = [];

    if (citiesResponse['success'] == true) {
      final cityData = citiesResponse['data'];

      if (cityData is List) {
        newCities = cityData;
      } else if (cityData is Map) {
        if (cityData['cities'] is List) {
          newCities = cityData['cities'];
        } else if (cityData['cities'] is Map) {
          final paginator = cityData['cities'];
          if (paginator['data'] is List) {
            newCities = paginator['data'];
          }
        } else if (cityData['data'] is List) {
          newCities = cityData['data'];
        }
      }
    }

    final cityId = int.tryParse(
      newProfile['city_id']?.toString() ?? '',
    );

    final availableCityIds = newCities
        .whereType<Map>()
        .map((city) => int.tryParse(city['id'].toString()))
        .whereType<int>()
        .toSet();

    setState(() {
      user = newUser;
      profile = newProfile;
      cities = newCities;

      selectedCityId =
      cityId != null && availableCityIds.contains(cityId)
          ? cityId
          : null;

      bioController.text = newProfile['bio']?.toString() ?? '';

      availabilityController.text =
          newProfile['disponibilite']?.toString() ?? '';

      selectedBirthDate = _parseDate(
        newProfile['date_naissance'],
      );

      isLoading = false;
    });
  }

  DateTime? _parseDate(dynamic value) {
    if (value == null || value.toString().isEmpty) return null;

    try {
      return DateTime.parse(value.toString());
    } catch (_) {
      return null;
    }
  }

  String get fullName {
    final prenom = user['prenom']?.toString() ?? '';
    final nom = user['nom']?.toString() ?? '';

    final name = '$prenom $nom'.trim();

    return name.isEmpty
        ? tr('Bénévole', 'Volunteer', 'متطوع')
        : name;
  }

  String get email {
    return user['email']?.toString() ??
        tr('Non renseigné', 'Not provided', 'غير محدد');
  }

  String get phone {
    return user['telephone']?.toString() ??
        user['phone']?.toString() ??
        tr('Non renseigné', 'Not provided', 'غير محدد');
  }

  String getCityName(dynamic city) {
    if (city is! Map) return '';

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
        city['nom']?.toString() ??
        '';
  }

  String formatDate(DateTime? date) {
    if (date == null) {
      return tr(
        'Non renseignée',
        'Not provided',
        'غير محدد',
      );
    }

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  Future<void> selectBirthDate() async {
    final now = DateTime.now();

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedBirthDate ??
          DateTime(now.year - 18, now.month, now.day),
      firstDate: DateTime(1920),
      lastDate: DateTime(now.year, now.month, now.day),
      helpText: tr(
        'Sélectionner votre date de naissance',
        'Select your date of birth',
        'اختر تاريخ ميلادك',
      ),
      cancelText: tr('Annuler', 'Cancel', 'إلغاء'),
      confirmText: tr('Confirmer', 'Confirm', 'تأكيد'),
    );

    if (pickedDate != null && mounted) {
      setState(() {
        selectedBirthDate = pickedDate;
      });
    }
  }

  Future<void> saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      isSaving = true;
    });

    final response = await ApiService.put(
      'volunteer/profile',
      {
        'city_id': selectedCityId,
        'date_naissance': selectedBirthDate == null
            ? null
            : '${selectedBirthDate!.year}-'
            '${selectedBirthDate!.month.toString().padLeft(2, '0')}-'
            '${selectedBirthDate!.day.toString().padLeft(2, '0')}',
        'bio': bioController.text.trim(),
        'disponibilite': availabilityController.text.trim(),
      },
    );

    if (!mounted) return;

    setState(() {
      isSaving = false;
    });

    if (response['success'] == true) {
      showMessage(
        response['data']?['message'] ??
            tr(
              'Profil mis à jour avec succès.',
              'Profile updated successfully.',
              'تم تحديث الملف الشخصي بنجاح.',
            ),
        success: true,
      );

      await loadProfile();
    } else {
      showMessage(
        response['message'] ??
            tr(
              'Impossible de modifier le profil.',
              'Unable to update profile.',
              'تعذر تحديث الملف الشخصي.',
            ),
      );
    }
  }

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

  Widget buildSkillsButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton.icon(
        onPressed: openSkillsScreen,
        icon: const Icon(Icons.workspace_premium_outlined),
        label: Text(
          tr(
            'Gérer mes compétences',
            'Manage my skills',
            'إدارة مهاراتي',
          ),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: const BorderSide(
            color: AppColors.primary,
            width: 1.3,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Future<void> logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          tr('Déconnexion', 'Logout', 'تسجيل الخروج'),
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
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(
              tr('Annuler', 'Cancel', 'إلغاء'),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              tr('Déconnexion', 'Logout', 'تسجيل الخروج'),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      isLoggingOut = true;
    });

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
      setState(() {
        isLoggingOut = false;
      });

      showMessage(
        response['message'] ??
            tr(
              'Impossible de se déconnecter.',
              'Unable to log out.',
              'تعذر تسجيل الخروج.',
            ),
      );
    }
  }

  void showMessage(String message, {bool success = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
        success ? AppColors.primary : AppColors.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget sectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14, top: 22),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.darkGreen,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget infoCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor:
            AppColors.primary.withValues(alpha: 0.10),
            child: Icon(
              icon,
              color: AppColors.primary,
              size: 20,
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
                    color: AppColors.secondaryText,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.darkGreen,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildProfileHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: 25,
        horizontal: 18,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 43,
            backgroundColor:
            AppColors.primary.withValues(alpha: 0.12),
            child: Text(
              fullName.isNotEmpty
                  ? fullName[0].toUpperCase()
                  : 'B',
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 13),
          Text(
            fullName,
            style: const TextStyle(
              color: AppColors.darkGreen,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            email,
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              tr('Bénévole', 'Volunteer', 'متطوع'),
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildPersonalInformation() {
    return Column(
      children: [
        infoCard(
          icon: Icons.person_outline,
          title: tr('Nom complet', 'Full name', 'الاسم الكامل'),
          value: fullName,
        ),
        infoCard(
          icon: Icons.email_outlined,
          title: tr('Adresse e-mail', 'Email address', 'البريد الإلكتروني'),
          value: email,
        ),
        infoCard(
          icon: Icons.phone_outlined,
          title: tr('Téléphone', 'Phone', 'الهاتف'),
          value: phone,
        ),
      ],
    );
  }

  Widget buildEditForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DropdownButtonFormField<int>(
            value: selectedCityId,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: tr('Ville', 'City', 'المدينة'),
              prefixIcon: const Icon(Icons.location_city),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            hint: Text(
              tr(
                'Sélectionner votre ville',
                'Select your city',
                'اختر مدينتك',
              ),
            ),
            items: cities.whereType<Map>().map((city) {
              final id = int.tryParse(city['id'].toString());
              final name = getCityName(city);

              if (id == null) return null;

              return DropdownMenuItem<int>(
                value: id,
                child: Text(
                  name.isEmpty ? 'Ville $id' : name,
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).whereType<DropdownMenuItem<int>>().toList(),
            onChanged: (value) {
              setState(() {
                selectedCityId = value;
              });
            },
          ),

          const SizedBox(height: 16),

          InkWell(
            onTap: selectBirthDate,
            borderRadius: BorderRadius.circular(12),
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: tr(
                  'Date de naissance',
                  'Date of birth',
                  'تاريخ الميلاد',
                ),
                prefixIcon: const Icon(Icons.calendar_month),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              child: Text(
                formatDate(selectedBirthDate),
                style: TextStyle(
                  color: selectedBirthDate == null
                      ? AppColors.secondaryText
                      : AppColors.darkGreen,
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          TextFormField(
            controller: availabilityController,
            maxLength: 255,
            decoration: InputDecoration(
              labelText: tr(
                'Disponibilité',
                'Availability',
                'التوفر',
              ),
              hintText: tr(
                'Ex: Week-ends, après-midi...',
                'Ex: Weekends, afternoons...',
                'مثال: عطلة نهاية الأسبوع، بعد الظهر...',
              ),
              prefixIcon: const Icon(Icons.access_time),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),

          const SizedBox(height: 12),

          TextFormField(
            controller: bioController,
            maxLength: 1000,
            minLines: 4,
            maxLines: 6,
            decoration: InputDecoration(
              labelText: tr(
                'À propos de moi',
                'About me',
                'نبذة عني',
              ),
              hintText: tr(
                'Présentez-vous en quelques mots...',
                'Introduce yourself in a few words...',
                'قدم نفسك في بضع كلمات...',
              ),
              alignLabelWithHint: true,
              prefixIcon: const Padding(
                padding: EdgeInsets.only(bottom: 65),
                child: Icon(Icons.edit_note),
              ),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),

          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: isSaving ? null : saveProfile,
              icon: isSaving
                  ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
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
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton.icon(
        onPressed: isLoggingOut ? null : logout,
        icon: isLoggingOut
            ? const SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        )
            : const Icon(Icons.logout),
        label: Text(
          tr('Se déconnecter', 'Log out', 'تسجيل الخروج'),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.error,
          side: const BorderSide(color: AppColors.error),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget buildContent() {
    return RefreshIndicator(
      onRefresh: loadProfile,
      color: AppColors.primary,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          buildProfileHeader(),

          sectionTitle(
            tr(
              'Informations personnelles',
              'Personal information',
              'المعلومات الشخصية',
            ),
            Icons.person_outline,
          ),

          buildPersonalInformation(),

          sectionTitle(
            tr(
              'Modifier mon profil',
              'Edit my profile',
              'تعديل ملفي الشخصي',
            ),
            Icons.edit_outlined,
          ),

          if (cities.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                tr(
                  'Impossible de charger la liste des villes. '
                      'Vous pouvez modifier les autres informations.',
                  'Unable to load cities. You can still edit other information.',
                  'تعذر تحميل المدن. يمكنك تعديل المعلومات الأخرى.',
                ),
                style: const TextStyle(
                  color: AppColors.error,
                  fontSize: 12,
                ),
              ),
            ),

          buildEditForm(),

          sectionTitle(
            tr('Mes compétences', 'My skills', 'مهاراتي'),
            Icons.workspace_premium_outlined,
          ),

          buildSkillsButton(),

          const SizedBox(height: 25),

          buildLogoutButton(),

          const SizedBox(height: 25),
        ],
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
        body: isLoading
            ? const Center(
          child: CircularProgressIndicator(
            color: AppColors.primary,
          ),
        )
            : errorMessage != null
            ? Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.cloud_off,
                  size: 55,
                  color: AppColors.secondaryText,
                ),
                const SizedBox(height: 15),
                Text(
                  errorMessage!,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 15),
                ElevatedButton.icon(
                  onPressed: loadProfile,
                  icon: const Icon(Icons.refresh),
                  label: Text(
                    tr('Réessayer', 'Retry', 'إعادة المحاولة'),
                  ),
                ),
              ],
            ),
          ),
        )
            : buildContent(),
      ),
    ),
    );
  }
}
