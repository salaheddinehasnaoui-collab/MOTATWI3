
import 'package:flutter/material.dart';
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
  static const Color primary = Color(0xFF237A57);
  static const Color darkGreen = Color(0xFF18563D);
  static const Color accent = Color(0xFFD98A3A);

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
        textTheme: Theme.of(context).textTheme.apply(
              fontFamily: currentFont,
            ),
      ),
      child: Directionality(
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: Scaffold(
          backgroundColor: const Color(0xFFE7F3EC),
          body: LayoutBuilder(
            builder: (context, constraints) {
              final height = constraints.maxHeight;
              final width = constraints.maxWidth;
              final compact = height < 700;

              return Stack(
                fit: StackFit.expand,
                children: [
                  // Background image
                  Image.asset(
                    'assets/images/welcome_volunteers.png',
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                    errorBuilder: (context, error, stackTrace) {
                      return const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0xFFDDEFE5),
                              Color(0xFF237A57),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  // Light overlay at the top
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.center,
                        stops: [0.0, 0.48, 1.0],
                        colors: [
                          Color(0xF2E4F3EA),
                          Color(0xCDE4F3EA),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),

                  // Dark green overlay at the bottom
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.center,
                        end: Alignment.bottomCenter,
                        stops: [0.35, 0.65, 1.0],
                        colors: [
                          Colors.transparent,
                          Color(0xCC18563D),
                          Color(0xFF124B35),
                        ],
                      ),
                    ),
                  ),

                  // Decorative leaves
                  Positioned(
                    top: 30,
                    left: -24,
                    child: Transform.rotate(
                      angle: -0.7,
                      child: Icon(
                        Icons.eco_rounded,
                        size: 100,
                        color: primary.withValues(alpha: 0.16),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 65,
                    right: -28,
                    child: Transform.rotate(
                      angle: 0.7,
                      child: Icon(
                        Icons.eco_rounded,
                        size: 90,
                        color: primary.withValues(alpha: 0.13),
                      ),
                    ),
                  ),

                  SafeArea(
                    child: Stack(
                      children: [
                        // Language selector
                        Positioned(
                          top: 8,
                          right: 16,
                          child: _languagePicker(),
                        ),

                        // Logo and welcome text
                        Positioned(
                          top: compact ? height * 0.07 : height * 0.09,
                          left: 20,
                          right: 20,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Stack(
                                alignment: Alignment.center,
                                children: [
                                  Container(
                                    width: compact ? 76 : 88,
                                    height: compact ? 76 : 88,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: 0.35,
                                      ),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  Icon(
                                    Icons.volunteer_activism_rounded,
                                    size: compact ? 58 : 68,
                                    color: accent,
                                  ),
                                  Positioned(
                                    top: 2,
                                    right: 15,
                                    child: Icon(
                                      Icons.circle,
                                      size: 11,
                                      color: primary,
                                    ),
                                  ),
                                  Positioned(
                                    top: 0,
                                    left: 18,
                                    child: Icon(
                                      Icons.circle,
                                      size: 10,
                                      color: accent,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 5),

                              Text(
                                'MOTATWI3',
                                style: TextStyle(
                                  fontFamily: currentFont,
                                  color: darkGreen,
                                  fontSize: compact ? 27 : 32,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.2,
                                ),
                              ),

                              const SizedBox(height: 5),

                              Text(
                                tr(
                                  'Ensemble pour un Maroc\nplus solidaire',
                                  'Together for a more\nsolidary Morocco',
                                  'معاً من أجل مغرب\nأكثر تضامناً',
                                ),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: currentFont,
                                  color: const Color(0xFF234C3A),
                                  fontSize: compact ? 13 : 15,
                                  fontWeight: FontWeight.w600,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Bottom content
                        Positioned(
                          left: 25,
                          right: 25,
                          bottom: compact ? 12 : 22,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: width > 600 ? 500 : width,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  tr(
                                    'Agir · Partager · Construire',
                                    'Act · Share · Build',
                                    'تحرّك · شارك · ابنِ',
                                  ),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: currentFont,
                                    color: Colors.white,
                                    fontSize: compact ? 14 : 16,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.3,
                                    shadows: const [
                                      Shadow(
                                        color: Colors.black38,
                                        blurRadius: 8,
                                      ),
                                    ],
                                  ),
                                ),

                                SizedBox(height: compact ? 15 : 22),

                                SizedBox(
                                  width: double.infinity,
                                  height: compact ? 50 : 56,
                                  child: ElevatedButton(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => LoginScreen(
                                            selectedLanguage:
                                                selectedLanguage,
                                          ),
                                        ),
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: accent,
                                      foregroundColor: Colors.white,
                                      elevation: 7,
                                      shadowColor: Colors.black45,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(35),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          tr(
                                            'Commencer',
                                            'Get Started',
                                            'ابدأ الآن',
                                          ),
                                          style: TextStyle(
                                            fontFamily: currentFont,
                                            fontSize: 17,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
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

                                SizedBox(height: compact ? 17 : 23),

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
                        ),
                      ],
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

  Widget _languagePicker() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedLanguage,
          borderRadius: BorderRadius.circular(15),
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: primary,
          ),
          style: TextStyle(
            color: darkGreen,
            fontFamily: currentFont,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
          items: const [
            DropdownMenuItem(
              value: 'Français',
              child: Text('Français'),
            ),
            DropdownMenuItem(
              value: 'English',
              child: Text('English'),
            ),
            DropdownMenuItem(
              value: 'العربية',
              child: Text('العربية'),
            ),
          ],
          onChanged: (value) {
            if (value == null) return;
            setState(() {
              selectedLanguage = value;
            });
          },
        ),
      ),
    );
  }

  Widget _buildDot(bool active) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: active ? 23 : 7,
      height: 7,
      decoration: BoxDecoration(
        color: active
            ? accent
            : Colors.white.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }
}
