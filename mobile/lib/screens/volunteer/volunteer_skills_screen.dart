
import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../../theme/app_colors.dart';

class VolunteerSkillsScreen extends StatefulWidget {
  final String selectedLanguage;

  const VolunteerSkillsScreen({
    super.key,
    this.selectedLanguage = 'Français',
  });

  @override
  State<VolunteerSkillsScreen> createState() =>
      _VolunteerSkillsScreenState();
}

class _VolunteerSkillsScreenState extends State<VolunteerSkillsScreen> {
  bool isLoading = true;
  bool isSaving = false;

  final Map<int, String> selectedSkills = {};
  List<Map<String, dynamic>> skills = [];

  bool get isArabic => widget.selectedLanguage == 'العربية';
  bool get isEnglish => widget.selectedLanguage == 'English';

  String getText(String fr, String en, String ar) {
    if (isArabic) return ar;
    if (isEnglish) return en;
    return fr;
  }

  @override
  void initState() {
    super.initState();
    loadSkills();
  }

  Future<void> loadSkills() async {
    if (mounted) {
      setState(() {
        isLoading = true;
      });
    }

    final response = await ApiService.get('volunteer/skills');

    if (!mounted) return;

    if (response['success'] == true) {
      final data = response['data'];

      final List<dynamic> receivedSkills =
          data is Map && data['skills'] is List
              ? data['skills']
              : [];

      final List<Map<String, dynamic>> loadedSkills = [];

      selectedSkills.clear();

      for (final item in receivedSkills) {
        if (item is! Map) continue;

        final skill = Map<String, dynamic>.from(item);
        final id = int.tryParse(skill['id']?.toString() ?? '');

        if (id == null) continue;

        loadedSkills.add(skill);

        final pivot = skill['pivot'];

        final niveau = skill['niveau']?.toString() ??
            (pivot is Map ? pivot['niveau']?.toString() : null);

        final isSelected = skill['selected'] == true ||
            (niveau != null && niveau.isNotEmpty);

        if (isSelected) {
          selectedSkills[id] =
              niveau == null || niveau.isEmpty ? 'beginner' : niveau;
        }
      }

      setState(() {
        skills = loadedSkills;
        isLoading = false;
      });
    } else {
      setState(() {
        isLoading = false;
      });

      showMessage(
        response['message'] ??
            getText(
              'Erreur lors du chargement des compétences.',
              'Error loading skills.',
              'حدث خطأ أثناء تحميل المهارات.',
            ),
      );
    }
  }

  String skillName(Map<String, dynamic> skill) {
    String name;

    if (isArabic) {
      name = skill['nom_ar']?.toString() ??
          skill['ar']?.toString() ??
          '';
    } else if (isEnglish) {
      name = skill['nom_en']?.toString() ??
          skill['en']?.toString() ??
          '';
    } else {
      name = skill['nom_fr']?.toString() ??
          skill['fr']?.toString() ??
          '';
    }

    if (name.isEmpty) {
      name = skill['nom_fr']?.toString() ??
          skill['nom_en']?.toString() ??
          skill['nom_ar']?.toString() ??
          'Skill ${skill['id']}';
    }

    return name;
  }

  void toggleSkill(int id, bool? checked) {
    setState(() {
      if (checked == true) {
        selectedSkills[id] = 'beginner';
      } else {
        selectedSkills.remove(id);
      }
    });
  }

  String levelName(String level) {
    switch (level) {
      case 'beginner':
        return getText('Débutant', 'Beginner', 'مبتدئ');
      case 'intermediate':
        return getText('Intermédiaire', 'Intermediate', 'متوسط');
      case 'advanced':
        return getText('Avancé', 'Advanced', 'متقدم');
      default:
        return level;
    }
  }

  Future<void> saveSkills() async {
    setState(() {
      isSaving = true;
    });

    final List<Map<String, dynamic>> skillsToSend =
        selectedSkills.entries.map((entry) {
      return {
        'skill_id': entry.key,
        'niveau': entry.value,
      };
    }).toList();

    final response = await ApiService.put(
      'volunteer/skills',
      {
        'skills': skillsToSend,
      },
    );

    if (!mounted) return;

    setState(() {
      isSaving = false;
    });

    if (response['success'] == true) {
      showMessage(
        response['data']?['message'] ??
            getText(
              'Compétences enregistrées avec succès.',
              'Skills saved successfully.',
              'تم حفظ المهارات بنجاح.',
            ),
        success: true,
      );

      await loadSkills();
    } else {
      showMessage(
        response['message'] ??
            getText(
              'Erreur lors de la sauvegarde.',
              'Error saving skills.',
              'حدث خطأ أثناء حفظ المهارات.',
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

  Widget _buildHeader() {
    final safeAreaTop = MediaQuery.of(context).padding.top;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        22,
        safeAreaTop + 16,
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.22),
                  ),
                ),
                child: Text(
                  getText(
                    'MON ESPACE',
                    'MY SPACE',
                    'مساحتي',
                  ),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: isLoading ? null : loadSkills,
                tooltip: getText('Actualiser', 'Refresh', 'تحديث'),
                icon: const Icon(
                  Icons.refresh_rounded,
                  color: Colors.white,
                  size: 23,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      getText(
                        'Mes compétences',
                        'My skills',
                        'مهاراتي',
                      ),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      getText(
                        'Mettez en valeur vos talents et vos expériences.',
                        'Showcase your talents and experience.',
                        'أبرز مهاراتك وخبراتك.',
                      ),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(17),
                ),
                child: const Icon(
                  Icons.workspace_premium_rounded,
                  color: Colors.white,
                  size: 27,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildSkillCard(Map<String, dynamic> skill) {
    final int? id = int.tryParse(skill['id'].toString());

    if (id == null) return const SizedBox.shrink();

    final bool isSelected = selectedSkills.containsKey(id);

    return Card(
      surfaceTintColor: Colors.white,
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 1,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            CheckboxListTile(
              value: isSelected,
              activeColor: AppColors.primary,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(
                skillName(skill),
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkGreen,
                  fontSize: 15,
                ),
              ),
              onChanged:
                  isSaving ? null : (value) => toggleSkill(id, value),
            ),
            if (isSelected)
              Padding(
                padding: const EdgeInsets.only(
                  left: 12,
                  right: 12,
                  bottom: 8,
                ),
                child: DropdownButtonFormField<String>(
                  value: selectedSkills[id],
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: getText(
                      'Votre niveau',
                      'Your level',
                      'مستواك',
                    ),
                    prefixIcon: const Icon(
                      Icons.trending_up,
                      color: AppColors.primary,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: 'beginner',
                      child: Text(levelName('beginner')),
                    ),
                    DropdownMenuItem(
                      value: 'intermediate',
                      child: Text(levelName('intermediate')),
                    ),
                    DropdownMenuItem(
                      value: 'advanced',
                      child: Text(levelName('advanced')),
                    ),
                  ],
                  onChanged: isSaving
                      ? null
                      : (value) {
                          if (value != null) {
                            setState(() {
                              selectedSkills[id] = value;
                            });
                          }
                        },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppColors.softShadow,
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline,
            color: AppColors.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              getText(
                'Sélectionnez vos compétences et indiquez votre niveau.',
                'Select your skills and choose your level.',
                'اختر مهاراتك وحدد مستواك في كل مهارة.',
              ),
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.secondaryText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.workspace_premium_outlined,
              size: 60,
              color: AppColors.secondaryText,
            ),
            const SizedBox(height: 15),
            Text(
              getText(
                'Aucune compétence disponible.',
                'No skills available.',
                'لا توجد مهارات متاحة.',
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 15),
            ElevatedButton.icon(
              onPressed: loadSkills,
              icon: const Icon(Icons.refresh),
              label: Text(
                getText('Réessayer', 'Retry', 'إعادة المحاولة'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        textTheme: Theme.of(context).textTheme.apply(
              fontFamily:
                  isArabic ? 'Cairo' : 'Inter',
            ),
        primaryTextTheme: Theme.of(context).primaryTextTheme.apply(
              fontFamily:
                  isArabic ? 'Cairo' : 'Inter',
            ),
      ),
      child: Directionality(
        textDirection:
            isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      )
                    : skills.isEmpty
                        ? _buildEmptyState()
                        : Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  16,
                                  16,
                                  12,
                                ),
                                child: _buildInfoCard(),
                              ),
                              Expanded(
                                child: RefreshIndicator(
                                  color: AppColors.primary,
                                  onRefresh: loadSkills,
                                  child: ListView.builder(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                    ),
                                    itemCount: skills.length,
                                    itemBuilder: (context, index) {
                                      return buildSkillCard(
                                        skills[index],
                                      );
                                    },
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  10,
                                  16,
                                  16,
                                ),
                                child: SizedBox(
                                  width: double.infinity,
                                  height: 52,
                                  child: ElevatedButton(
                                    onPressed:
                                        isSaving ? null : saveSkills,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(14),
                                      ),
                                    ),
                                    child: isSaving
                                        ? const SizedBox(
                                            width: 22,
                                            height: 22,
                                            child:
                                                CircularProgressIndicator(
                                              color: Colors.white,
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : Text(
                                            getText(
                                              'Enregistrer',
                                              'Save',
                                              'حفظ',
                                            ),
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                            ],
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
