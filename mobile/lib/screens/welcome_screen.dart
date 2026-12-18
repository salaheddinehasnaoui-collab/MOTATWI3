import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'login_screen.dart';

class WelcomeScreen extends StatefulWidget {
  final String selectedLanguage;

  const WelcomeScreen({
    super.key,
    this.selectedLanguage = 'Français',
  });

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  late String selectedLanguage;

  bool get isArabic => selectedLanguage == 'العربية';
  String get currentFont => isArabic ? 'Cairo' : 'Inter';

  @override
  void initState() {
    super.initState();
    selectedLanguage = widget.selectedLanguage;
  }

  String tr(String fr, String en, String ar) {
    if (selectedLanguage == 'English') return en;
    if (isArabic) return ar;
    return fr;
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        textTheme: Theme.of(context).textTheme.apply(fontFamily: currentFont),
      ),
      child: Directionality(
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: Scaffold(
          backgroundColor: AppColors.primaryDark,
          body: LayoutBuilder(
            builder: (context, constraints) {
              final height = constraints.maxHeight;
              final width = constraints.maxWidth;

              return Stack(
                fit: StackFit.expand,
                children: [
                  // Keep the original welcome image.
                  Image.asset(
                    'assets/images/welcome_volunteers.png',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                        ),
                        child: Center(
                          child: Icon(
                            Icons.volunteer_activism_rounded,
                            size: 92,
                            color: Colors.white,
                          ),
                        ),
                      );
                    },
                  ),

                  // Darker overlay keeps the text readable on the same photo.
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.38),
                          Colors.black.withValues(alpha: 0.08),
                          AppColors.primaryDark.withValues(alpha: 0.88),
                        ],
                        stops: const [0.0, 0.42, 1.0],
                      ),
                    ),
                  ),

                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(22, 14, 22, 24),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 13,
                                  vertical: 9,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(30),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.3),
                                  ),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.volunteer_activism_rounded,
                                      color: Colors.white,
                                      size: 19,
                                    ),
                                    SizedBox(width: 7),
                                    Text(
                                      'MOTATWI3',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 1.1,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(30),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.16),
                                      blurRadius: 14,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: selectedLanguage,
                                    borderRadius: BorderRadius.circular(16),
                                    icon: const Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      color: AppColors.primary,
                                    ),
                                    style: TextStyle(
                                      color: AppColors.primaryDark,
                                      fontFamily: currentFont,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    items: ['Français', 'English', 'العربية']
                                        .map(
                                          (language) => DropdownMenuItem<String>(
                                            value: language,
                                            child: Text(language),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (value) {
                                      if (value == null) return;
                                      setState(() => selectedLanguage = value);
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: width > 600 ? 520 : double.infinity,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Container(
                                  alignment: Alignment.center,
                                  width: 54,
                                  height: 5,
                                  decoration: BoxDecoration(
                                    color: AppColors.accent,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                ),
                                const SizedBox(height: 22),
                                Text(
                                  tr(
                                    'Ensemble, faisons la différence.',
                                    'Together, let’s make a difference.',
                                    'معاً، نصنع الفرق.',
                                  ),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontFamily: currentFont,
                                    fontSize: isArabic ? 30 : 29,
                                    height: 1.3,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.4,
                                    shadows: const [
                                      Shadow(
                                        color: Colors.black38,
                                        blurRadius: 16,
                                        offset: Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  tr(
                                    'Rejoignez une communauté qui agit pour un avenir meilleur.',
                                    'Join a community working towards a better future.',
                                    'انضم إلى مجتمع يعمل من أجل مستقبل أفضل.',
                                  ),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.9),
                                    fontFamily: currentFont,
                                    fontSize: isArabic ? 16 : 15,
                                    height: 1.8,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 34),
                                SizedBox(
                                  height: 60,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: AppColors.accentGradient,
                                      borderRadius: BorderRadius.circular(19),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(alpha: 0.2),
                                          blurRadius: 18,
                                          offset: const Offset(0, 8),
                                        ),
                                      ],
                                    ),
                                    child: ElevatedButton(
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => LoginScreen(
                                              selectedLanguage: selectedLanguage,
                                            ),
                                          ),
                                        );
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.transparent,
                                        foregroundColor: Colors.white,
                                        shadowColor: Colors.transparent,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(19),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            tr('Commencer', 'Get Started', 'ابدأ الآن'),
                                            style: TextStyle(
                                              fontFamily: currentFont,
                                              fontSize: 17,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Icon(
                                            isArabic
                                                ? Icons.arrow_back_rounded
                                                : Icons.arrow_forward_rounded,
                                            size: 21,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 26),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    _buildDot(true),
                                    _buildDot(false),
                                    _buildDot(false),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: height < 650 ? 12 : 28),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildDot(bool active) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: active ? 24 : 7,
      height: 7,
      decoration: BoxDecoration(
        color: active ? AppColors.accent : Colors.white.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }
}
