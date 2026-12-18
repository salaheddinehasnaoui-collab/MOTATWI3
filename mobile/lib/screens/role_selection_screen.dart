
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'registration_form_screen.dart';

class RoleSelectionScreen extends StatefulWidget {
  final String selectedLanguage;

  const RoleSelectionScreen({
    super.key,
    required this.selectedLanguage,
  });

  @override
  State<RoleSelectionScreen> createState() =>
      _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  String? selectedRole;

  bool get isArabic => widget.selectedLanguage == 'العربية';

  String get currentFont => isArabic ? 'Cairo' : 'Inter';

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

  void continueRegistration() {
    if (selectedRole == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RegistrationFormScreen(
          selectedLanguage: widget.selectedLanguage,
          selectedRole: selectedRole!,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
          backgroundColor: AppColors.background,
          appBar: AppBar(
          foregroundColor: Colors.white,
            backgroundColor: AppColors.primary,
            elevation: 0,
            scrolledUnderElevation: 0,
            leading: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 21,
              ),
            ),
            title: Text(
              translate(
                'Créer un compte',
                'Create an account',
                'إنشاء حساب',
              ),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            centerTitle: true,
          ),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 25),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 500),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Header icon
                          Center(
                            child: Container(
                              height: 76,
                              width: 76,
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight,
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: const Icon(
                                Icons.people_alt_rounded,
                                color: AppColors.primary,
                                size: 39,
                              ),
                            ),
                          ),

                          const SizedBox(height: 25),

                          Text(
                            translate(
                              'Rejoignez MOTATWI3',
                              'Join MOTATWI3',
                              'انضم إلى MOTATWI3',
                            ),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.w800,
                              color: AppColors.darkGreen,
                              letterSpacing: -0.4,
                            ),
                          ),

                          const SizedBox(height: 12),

                          Text(
                            translate(
                              'Choisissez le type de compte que vous souhaitez créer.',
                              'Choose the type of account you want to create.',
                              'اختر نوع الحساب الذي تريد إنشاءه.',
                            ),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 14,
                              height: 1.6,
                              color: AppColors.secondaryText,
                            ),
                          ),

                          const SizedBox(height: 32),

                          // Volunteer
                          _buildRoleCard(
                            role: 'volunteer',
                            icon: Icons.volunteer_activism_rounded,
                            title: translate(
                              'Bénévole',
                              'Volunteer',
                              'متطوع',
                            ),
                            description: translate(
                              'Je souhaite participer aux activités bénévoles et aider ma communauté.',
                              'I want to participate in volunteering activities and help my community.',
                              'أريد المشاركة في الأنشطة التطوعية ومساعدة مجتمعي.',
                            ),
                            features: [
                              translate(
                                'Découvrir les activités',
                                'Discover activities',
                                'اكتشاف الأنشطة',
                              ),
                              translate(
                                'Participer aux missions',
                                'Join volunteering missions',
                                'المشاركة في المبادرات',
                              ),
                            ],
                          ),

                          const SizedBox(height: 18),

                          // Association
                          _buildRoleCard(
                            role: 'association',
                            icon: Icons.groups_rounded,
                            title: translate(
                              'Association',
                              'Association',
                              'جمعية',
                            ),
                            description: translate(
                              'Je représente une association et souhaite organiser des activités.',
                              'I represent an association and want to organize activities.',
                              'أمثل جمعية وأريد تنظيم الأنشطة التطوعية.',
                            ),
                            features: [
                              translate(
                                'Publier des activités',
                                'Publish activities',
                                'نشر الأنشطة',
                              ),
                              translate(
                                'Gérer les bénévoles',
                                'Manage volunteers',
                                'إدارة المتطوعين',
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.info_outline_rounded,
                                size: 17,
                                color: AppColors.secondaryText,
                              ),
                              const SizedBox(width: 7),
                              Flexible(
                                child: Text(
                                  translate(
                                    'Vous pourrez compléter votre profil après.',
                                    'You can complete your profile later.',
                                    'يمكنك إكمال ملفك الشخصي لاحقاً.',
                                  ),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: AppColors.secondaryText,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Bottom button
                Container(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    border: Border(
                      top: BorderSide(
                        color: AppColors.border.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 500),
                    child: SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: selectedRole == null
                            ? null
                            : continueRegistration,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          disabledBackgroundColor: AppColors.disabled,
                          foregroundColor: Colors.white,
                          elevation: selectedRole == null ? 0 : 3,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              translate(
                                'Continuer',
                                'Continue',
                                'متابعة',
                              ),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Icon(
                              isArabic
                                  ? Icons.arrow_back_rounded
                                  : Icons.arrow_forward_rounded,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoleCard({
    required String role,
    required IconData icon,
    required String title,
    required String description,
    required List<String> features,
  }) {
    final isSelected = selectedRole == role;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedRole = role;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeInOut,
        width: double.infinity,
        padding: const EdgeInsets.all(19),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryLight
              : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: isSelected ? 0.06 : 0.025,
              ),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 54,
                  width: 54,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary.withValues(alpha: 0.13)
                        : AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    icon,
                    size: 29,
                    color: AppColors.primary,
                  ),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.darkGreen,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        description,
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.5,
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                Icon(
                  isSelected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.disabled,
                  size: 23,
                ),
              ],
            ),

            const SizedBox(height: 17),

            const Divider(
              color: AppColors.divider,
              height: 1,
            ),

            const SizedBox(height: 14),

            ...features.map(
                  (feature) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      size: 16,
                      color: AppColors.success,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        feature,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
