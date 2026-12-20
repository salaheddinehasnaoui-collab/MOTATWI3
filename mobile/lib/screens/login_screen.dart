
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../services/api_service.dart';
import 'role_selection_screen.dart';
import 'volunteer/volunteer_home_screen.dart';
import 'association/association_dashboard_screen.dart';
import 'admin/admin_dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  final String selectedLanguage;

  const LoginScreen({
    super.key,
    required this.selectedLanguage,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool obscurePassword = true;
  bool isLoading = false;

  static const Color green = Color(0xFF087B50);
  static const Color darkGreen = Color(0xFF07563C);
  static const Color paleGreen = Color(0xFFEAF5EF);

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

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void showMessage(String message, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? AppColors.error : green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      final result = await ApiService.post(
        'login',
        {
          'email': emailController.text.trim(),
          'password': passwordController.text,
        },
      );

      if (!mounted) return;

      if (result['success'] != true) {
        showMessage(
          result['message']?.toString() ??
              translate(
                'Une erreur est survenue.',
                'An error occurred.',
                'حدث خطأ.',
              ),
          error: true,
        );
        return;
      }

      final data = result['data'];

      if (data is! Map || data['user'] is! Map) {
        showMessage(
          translate(
            'Réponse invalide du serveur.',
            'Invalid server response.',
            'استجابة غير صالحة من الخادم.',
          ),
          error: true,
        );
        return;
      }

      final user = Map<String, dynamic>.from(data['user']);
      final role = user['role']?.toString().toLowerCase().trim();

      showMessage(
        translate(
          'Connexion réussie.',
          'Login successful.',
          'تم تسجيل الدخول بنجاح.',
        ),
      );

      await Future.delayed(const Duration(milliseconds: 400));

      if (!mounted) return;

      Widget? destination;

      switch (role) {
        case 'volunteer':
          destination = VolunteerHomeScreen(
            selectedLanguage: widget.selectedLanguage,
          );
          break;

        case 'association':
          destination = AssociationDashboardScreen(
            selectedLanguage: widget.selectedLanguage,
          );
          break;

        case 'admin':
          destination = AdminDashboardScreen(
            selectedLanguage: widget.selectedLanguage,
          );
          break;
      }

      if (destination == null) {
        showMessage(
          translate(
            'Type de compte non reconnu.',
            'Unrecognized account type.',
            'نوع الحساب غير معروف.',
          ),
          error: true,
        );
        return;
      }

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => destination!),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      showMessage(
        translate(
          'Impossible de se connecter au serveur.',
          'Unable to connect to the server.',
          'تعذر الاتصال بالخادم.',
        ),
        error: true,
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  InputDecoration inputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: Color(0xFF7C8490),
        fontSize: 13,
      ),
      prefixIcon: Icon(icon, color: const Color(0xFF657486), size: 20),
      suffixIcon: suffix,
      filled: true,
      fillColor: const Color(0xFFF7F8F8),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 16,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: const BorderSide(color: Color(0xFFE9ECEB)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: const BorderSide(color: green, width: 1.4),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
    );
  }

  void openRegistration() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RoleSelectionScreen(
          selectedLanguage: widget.selectedLanguage,
        ),
      ),
    );
  }

  void googleSignIn() {
    showMessage(
      translate(
        'La connexion Google sera disponible après sa configuration.',
        'Google sign-in will be available after configuration.',
        'سيكون تسجيل الدخول عبر Google متاحاً بعد إعداده.',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme.apply(
          fontFamily: currentFont,
        );

    return Theme(
      data: Theme.of(context).copyWith(textTheme: textTheme),
      child: Directionality(
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: Scaffold(
          backgroundColor: Colors.white,
          body: Stack(
            children: [
              SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(25, 20, 25, 30),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 450),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: 15),

                            // Logo
                            Center(
                              child: Container(
                                width: 86,
                                height: 86,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: green.withValues(alpha: 0.10),
                                      blurRadius: 18,
                                      spreadRadius: 3,
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.volunteer_activism_rounded,
                                  size: 59,
                                  color: Color(0xFF087B50),
                                ),
                              ),
                            ),

                            const SizedBox(height: 5),

                            const Text(
                              'MOTATWI3',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: green,
                                fontSize: 27,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.7,
                              ),
                            ),

                            const SizedBox(height: 34),

                            // Login / Registration tabs
                            Row(
                              children: [
                                Expanded(
                                  child: _buildTab(
                                    title: translate(
                                      'Connexion',
                                      'Login',
                                      'تسجيل الدخول',
                                    ),
                                    active: true,
                                    onTap: () {},
                                  ),
                                ),
                                Expanded(
                                  child: _buildTab(
                                    title: translate(
                                      'Inscription',
                                      'Register',
                                      'إنشاء حساب',
                                    ),
                                    active: false,
                                    onTap: openRegistration,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 28),

                            // Email
                            TextFormField(
                              controller: emailController,
                              keyboardType: TextInputType.emailAddress,
                              textDirection: TextDirection.ltr,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.email],
                              decoration: inputDecoration(
                                hint: translate(
                                  'Email ou téléphone',
                                  'Email or phone',
                                  'البريد الإلكتروني أو الهاتف',
                                ),
                                icon: Icons.mail_outline_rounded,
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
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

                            const SizedBox(height: 13),

                            // Password
                            TextFormField(
                              controller: passwordController,
                              obscureText: obscurePassword,
                              textDirection: TextDirection.ltr,
                              textInputAction: TextInputAction.done,
                              autofillHints: const [AutofillHints.password],
                              onFieldSubmitted: (_) {
                                if (!isLoading) login();
                              },
                              decoration: inputDecoration(
                                hint: translate(
                                  'Mot de passe',
                                  'Password',
                                  'كلمة المرور',
                                ),
                                icon: Icons.lock_outline_rounded,
                                suffix: IconButton(
                                  onPressed: () {
                                    setState(() {
                                      obscurePassword = !obscurePassword;
                                    });
                                  },
                                  icon: Icon(
                                    obscurePassword
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                    color: const Color(0xFF657486),
                                    size: 20,
                                  ),
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return translate(
                                    'Veuillez saisir votre mot de passe.',
                                    'Please enter your password.',
                                    'يرجى إدخال كلمة المرور.',
                                  );
                                }
                                return null;
                              },
                            ),

                            const SizedBox(height: 3),

                            Align(
                              alignment: isArabic
                                  ? Alignment.centerLeft
                                  : Alignment.centerRight,
                              child: TextButton(
                                onPressed: () {
                                  showMessage(
                                    translate(
                                      'Fonctionnalité bientôt disponible.',
                                      'Feature coming soon.',
                                      'هذه الميزة ستكون متاحة قريباً.',
                                    ),
                                  );
                                },
                                child: Text(
                                  translate(
                                    'Mot de passe oublié ?',
                                    'Forgot password?',
                                    'نسيت كلمة المرور؟',
                                  ),
                                  style: const TextStyle(
                                    color: green,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 9),

                            // Login button
                            SizedBox(
                              height: 51,
                              child: ElevatedButton(
                                onPressed: isLoading ? null : login,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: green,
                                  foregroundColor: Colors.white,
                                  elevation: 3,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                ),
                                child: isLoading
                                    ? const SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Text(
                                        translate(
                                          'Se connecter',
                                          'Sign in',
                                          'تسجيل الدخول',
                                        ),
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                              ),
                            ),

                            const SizedBox(height: 20),

                            // OR divider
                            Row(
                              children: [
                                const Expanded(
                                  child: Divider(color: Color(0xFFD9DEDC)),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                  ),
                                  child: Text(
                                    translate('OU', 'OR', 'أو'),
                                    style: const TextStyle(
                                      color: Color(0xFF6E7773),
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                const Expanded(
                                  child: Divider(color: Color(0xFFD9DEDC)),
                                ),
                              ],
                            ),

                            const SizedBox(height: 16),

                            // Google only
                            SizedBox(
                              height: 48,
                              child: OutlinedButton(
                                onPressed: googleSignIn,
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  side: const BorderSide(
                                    color: Color(0xFFE9ECEB),
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Text(
                                      'G',
                                      style: TextStyle(
                                        fontSize: 23,
                                        fontWeight: FontWeight.w900,
                                        color: Color(0xFF4285F4),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      translate(
                                        'Continuer avec Google',
                                        'Continue with Google',
                                        'المتابعة باستخدام Google',
                                      ),
                                      style: const TextStyle(
                                        color: Color(0xFF303943),
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: 24),

                            // Create account
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Flexible(
                                  child: Text(
                                    translate(
                                      'Pas encore de compte ?',
                                      'Don’t have an account?',
                                      'ليس لديك حساب؟',
                                    ),
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Color(0xFF68736E),
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: openRegistration,
                                  child: Text(
                                    translate(
                                      'S’inscrire',
                                      'Register',
                                      'سجل الآن',
                                    ),
                                    style: const TextStyle(
                                      color: darkGreen,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      decoration: TextDecoration.underline,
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
                ),
              ),

              // Bottom decorative leaves
              Positioned(
                bottom: -22,
                left: -18,
                child: IgnorePointer(
                  child: Transform.rotate(
                    angle: -0.45,
                    child: Icon(
                      Icons.eco_rounded,
                      size: 115,
                      color: green.withValues(alpha: 0.12),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: -25,
                right: -15,
                child: IgnorePointer(
                  child: Transform.rotate(
                    angle: 0.45,
                    child: Icon(
                      Icons.eco_rounded,
                      size: 125,
                      color: green.withValues(alpha: 0.16),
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

  Widget _buildTab({
    required String title,
    required bool active,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: active ? green : const Color(0xFFE7EBE9),
              width: active ? 2.5 : 1,
            ),
          ),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: active ? darkGreen : const Color(0xFF6C747A),
            fontSize: 14,
            fontWeight: active ? FontWeight.w800 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
