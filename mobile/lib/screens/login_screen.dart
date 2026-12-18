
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

  Future<void> login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      isLoading = true;
    });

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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result['message']?.toString() ??
                  translate(
                    'Une erreur est survenue.',
                    'An error occurred.',
                    'حدث خطأ.',
                  ),
            ),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      final data = result['data'];

      if (data is! Map || data['user'] is! Map) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              translate(
                'Réponse invalide du serveur.',
                'Invalid server response.',
                'استجابة غير صالحة من الخادم.',
              ),
            ),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      final user = Map<String, dynamic>.from(data['user']);
      final role = user['role']?.toString().toLowerCase().trim();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            translate(
              'Connexion réussie.',
              'Login successful.',
              'تم تسجيل الدخول بنجاح.',
            ),
          ),
          backgroundColor: AppColors.primary,
          duration: const Duration(seconds: 1),
        ),
      );

      await Future.delayed(const Duration(milliseconds: 500));

      if (!mounted) return;

      switch (role) {
        case 'volunteer':
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (_) => VolunteerHomeScreen(
                selectedLanguage: widget.selectedLanguage,
              ),
            ),
                (route) => false,
          );
          break;

        case 'association':
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (_) => AssociationDashboardScreen(
                selectedLanguage: widget.selectedLanguage,
              ),
            ),
                (route) => false,
          );
          break;

        case 'admin':
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (_) => AdminDashboardScreen(
                selectedLanguage: widget.selectedLanguage,
              ),
            ),
                (route) => false,
          );
          break;

        default:
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                translate(
                  'Type de compte non reconnu.',
                  'Unrecognized account type.',
                  'نوع الحساب غير معروف.',
                ),
              ),
              backgroundColor: AppColors.error,
            ),
          );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            translate(
              'Impossible de se connecter au serveur.',
              'Unable to connect to the server.',
              'تعذر الاتصال بالخادم.',
            ),
          ),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  InputDecoration buildInputDecoration({
    required String label,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(
        icon,
        color: AppColors.primary,
      ),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 19,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: AppColors.border,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: AppColors.border,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: AppColors.primary,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: AppColors.error,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: AppColors.error,
          width: 1.5,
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
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 21,
              ),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 25,
                  vertical: 12,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 450),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 8),

                        // Logo
                        Center(
                          child: Container(
                            height: 88,
                            width: 88,
                            decoration: BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              borderRadius: BorderRadius.circular(27),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withValues(
                                    alpha: 0.20,
                                  ),
                                  blurRadius: 22,
                                  offset: const Offset(0, 9),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.volunteer_activism_rounded,
                              size: 45,
                              color: Colors.white,
                            ),
                          ),
                        ),

                        const SizedBox(height: 27),

                        Text(
                          translate(
                            'Bienvenue sur MOTATWI3',
                            'Welcome to MOTATWI3',
                            'مرحبا بك في MOTATWI3',
                          ),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.w800,
                            color: AppColors.darkGreen,
                            letterSpacing: -0.5,
                          ),
                        ),

                        const SizedBox(height: 10),

                        Text(
                          translate(
                            'Connectez-vous à votre compte',
                            'Sign in to your account',
                            'سجل الدخول إلى حسابك',
                          ),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 15,
                          ),
                        ),

                        const SizedBox(height: 35),

                        // Email
                        Text(
                          translate(
                            'Adresse e-mail',
                            'Email address',
                            'البريد الإلكتروني',
                          ),
                          style: const TextStyle(
                            color: AppColors.darkGreen,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),

                        const SizedBox(height: 10),

                        TextFormField(
                          controller: emailController,
                          keyboardType: TextInputType.emailAddress,
                          textDirection: TextDirection.ltr,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.email],
                          decoration: buildInputDecoration(
                            label: translate(
                              'Votre adresse e-mail',
                              'Your email address',
                              'أدخل بريدك الإلكتروني',
                            ),
                            icon: Icons.email_outlined,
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

                        const SizedBox(height: 22),

                        // Password
                        Text(
                          translate(
                            'Mot de passe',
                            'Password',
                            'كلمة المرور',
                          ),
                          style: const TextStyle(
                            color: AppColors.darkGreen,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),

                        const SizedBox(height: 10),

                        TextFormField(
                          controller: passwordController,
                          obscureText: obscurePassword,
                          textDirection: TextDirection.ltr,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.password],
                          onFieldSubmitted: (_) {
                            if (!isLoading) login();
                          },
                          decoration: buildInputDecoration(
                            label: translate(
                              'Votre mot de passe',
                              'Your password',
                              'أدخل كلمة المرور',
                            ),
                            icon: Icons.lock_outline_rounded,
                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(() {
                                  obscurePassword = !obscurePassword;
                                });
                              },
                              icon: Icon(
                                obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: AppColors.secondaryText,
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

                        const SizedBox(height: 10),

                        Align(
                          alignment: isArabic
                              ? Alignment.centerLeft
                              : Alignment.centerRight,
                          child: TextButton(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    translate(
                                      'Fonctionnalité bientôt disponible.',
                                      'Feature coming soon.',
                                      'هذه الميزة ستكون متاحة قريباً.',
                                    ),
                                  ),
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
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 17),

                        // Login button
                        SizedBox(
                          height: 56,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              borderRadius: BorderRadius.circular(17),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withValues(
                                    alpha: 0.22,
                                  ),
                                  blurRadius: 15,
                                  offset: const Offset(0, 7),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              onPressed: isLoading ? null : login,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                disabledBackgroundColor:
                                AppColors.disabled.withValues(
                                  alpha: 0.6,
                                ),
                                foregroundColor: Colors.white,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(17),
                                ),
                              ),
                              child: isLoading
                                  ? const SizedBox(
                                height: 23,
                                width: 23,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.3,
                                ),
                              )
                                  : Row(
                                mainAxisAlignment:
                                MainAxisAlignment.center,
                                children: [
                                  Text(
                                    translate(
                                      'Se connecter',
                                      'Sign in',
                                      'تسجيل الدخول',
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

                        const SizedBox(height: 30),

                        // Registration link
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                translate(
                                  'Vous n’avez pas de compte ?',
                                  'Don’t have an account?',
                                  'ليس لديك حساب؟',
                                ),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: AppColors.secondaryText,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => RoleSelectionScreen(
                                      selectedLanguage:
                                      widget.selectedLanguage,
                                    ),
                                  ),
                                );
                              },
                              child: Text(
                                translate(
                                  'Créer un compte',
                                  'Create account',
                                  'إنشاء حساب',
                                ),
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 15),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
