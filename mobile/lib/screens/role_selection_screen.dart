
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
  static const Color green = Color(0xFF087B50);
  static const Color darkGreen = Color(0xFF07563C);
  static const Color paleGreen = Color(0xFFEAF5EF);
  static const Color orange = Color(0xFFE58A36);
  static const Color paleOrange = Color(0xFFFFF1E5);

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
          backgroundColor: const Color(0xFFFCFDFC),
          appBar: AppBar(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            toolbarHeight: 65,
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
                'Créer un compte',
                'Create an account',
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
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(22, 15, 22, 25),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: 8),

                            // Logo
                            Center(
                              child: Container(
                                height: 76,
                                width: 76,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: green.withValues(alpha: 0.10),
                                      blurRadius: 18,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.volunteer_activism_rounded,
                                  color: green,
                                  size: 46,
                                ),
                              ),
                            ),

                            const SizedBox(height: 7),

                            const Text(
                              'MOTATWI3',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: green,
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.8,
                              ),
                            ),

                            const SizedBox(height: 27),

                            Text(
                              translate(
                                'Rejoignez notre communauté',
                                'Join our community',
                                'انضم إلى مجتمعنا',
                              ),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 23,
                                height: 1.35,
                                fontWeight: FontWeight.w900,
                                color: darkGreen,
                              ),
                            ),

                            const SizedBox(height: 10),

                            Text(
                              translate(
                                'Choisissez le type de compte que vous souhaitez créer.',
                                'Choose the type of account you want to create.',
                                'اختر نوع الحساب الذي تريد إنشاءه.',
                              ),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 13,
                                height: 1.7,
                                color: Color(0xFF78827D),
                              ),
                            ),

                            const SizedBox(height: 29),

                            // Volunteer card
                            _buildRoleCard(
                              role: 'volunteer',
                              icon: Icons.volunteer_activism_rounded,
                              title: translate(
                                'Bénévole',
                                'Volunteer',
                                'متطوع',
                              ),
                              subtitle: translate(
                                'Je veux aider et participer.',
                                'I want to help and participate.',
                                'أريد المساعدة والمشاركة.',
                              ),
                              description: translate(
                                'Participez à des actions solidaires et contribuez positivement à votre communauté.',
                                'Take part in volunteering activities and make a positive impact in your community.',
                                'شارك في الأنشطة التطوعية وساهم بشكل إيجابي في مجتمعك.',
                              ),
                              features: [
                                translate(
                                  'Découvrir les activités',
                                  'Discover activities',
                                  'اكتشاف الأنشطة',
                                ),
                                translate(
                                  'Rejoindre des missions',
                                  'Join volunteering missions',
                                  'الانضمام إلى المبادرات',
                                ),
                              ],
                            ),

                            const SizedBox(height: 17),

                            // Association card
                            _buildRoleCard(
                              role: 'association',
                              icon: Icons.groups_rounded,
                              title: translate(
                                'Association',
                                'Association',
                                'جمعية',
                              ),
                              subtitle: translate(
                                'Je représente une association.',
                                'I represent an association.',
                                'أنا أمثل جمعية.',
                              ),
                              description: translate(
                                'Organisez vos activités, publiez vos missions et mobilisez des bénévoles.',
                                'Organize activities, publish missions and connect with volunteers.',
                                'نظّم أنشطتك وانشر المبادرات واستقطب المتطوعين.',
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

                            const SizedBox(height: 23),

                            // Information
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: paleGreen,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.info_outline_rounded,
                                    color: green,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      translate(
                                        'Vous pourrez compléter votre profil après la création du compte.',
                                        'You can complete your profile after creating your account.',
                                        'يمكنك إكمال ملفك الشخصي بعد إنشاء الحساب.',
                                      ),
                                      style: const TextStyle(
                                        color: darkGreen,
                                        fontSize: 11,
                                        height: 1.6,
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
                  ),
                ),

                // Bottom button
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(22, 15, 22, 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      top: BorderSide(
                        color: const Color(0xFFE7ECE9).withValues(alpha: 0.9),
                      ),
                    ),
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton(
                          onPressed: selectedRole == null
                              ? null
                              : continueRegistration,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: green,
                            disabledBackgroundColor: AppColors.disabled,
                            foregroundColor: Colors.white,
                            elevation: selectedRole == null ? 0 : 3,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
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
    required String subtitle,
    required String description,
    required List<String> features,
  }) {
    final isSelected = selectedRole == role;
    final isAssociation = role == 'association';

    final tint = isAssociation ? orange : green;
    final tintBg = isAssociation ? paleOrange : paleGreen;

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
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isSelected ? tintBg : Colors.white,
          borderRadius: BorderRadius.circular(21),
          border: Border.all(
            color: isSelected ? tint : const Color(0xFFE7ECE9),
            width: isSelected ? 1.8 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: isSelected ? 0.055 : 0.025,
              ),
              blurRadius: 15,
              offset: const Offset(0, 5),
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
                        ? tint.withValues(alpha: 0.16)
                        : tintBg,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    icon,
                    color: tint,
                    size: 28,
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
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color: darkGreen,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: tint,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 7),

                Icon(
                  isSelected
                      ? Icons.check_circle_rounded
                      : Icons.circle_outlined,
                  color: isSelected ? tint : const Color(0xFFC8D0CB),
                  size: 23,
                ),
              ],
            ),

            const SizedBox(height: 15),

            Text(
              description,
              style: const TextStyle(
                fontSize: 12,
                height: 1.6,
                color: Color(0xFF78827D),
              ),
            ),

            const SizedBox(height: 15),

            Container(
              height: 1,
              color: const Color(0xFFE8EEEA),
            ),

            const SizedBox(height: 13),

            ...features.map(
              (feature) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle_rounded,
                      size: 16,
                      color: tint,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        feature,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF65716B),
                          fontWeight: FontWeight.w500,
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
