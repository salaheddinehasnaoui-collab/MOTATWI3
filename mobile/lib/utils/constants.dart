import 'package:flutter/material.dart';

class AppConstants {
  AppConstants._();

  static const String appName = 'MOTATWI3';

  // Languages
  static const String defaultLanguage = 'fr';
  static const List<String> supportedLanguages = ['fr', 'en', 'ar'];

  // Roles
  static const String roleVolunteer = 'volunteer';
  static const String roleAssociation = 'association';
  static const String roleAdmin = 'admin';

  // Association statuses
  static const String associationPending = 'pending';
  static const String associationVerified = 'verified';
  static const String associationRejected = 'rejected';

  // Activity statuses
  static const String activityDraft = 'draft';
  static const String activityPublished = 'published';
  static const String activityFull = 'full';
  static const String activityCompleted = 'completed';
  static const String activityCancelled = 'cancelled';

  // Application statuses
  static const String applicationPending = 'pending';
  static const String applicationAccepted = 'accepted';
  static const String applicationRejected = 'rejected';
  static const String applicationCancelled = 'cancelled';

  // Skill levels
  static const String skillBeginner = 'beginner';
  static const String skillIntermediate = 'intermediate';
  static const String skillAdvanced = 'advanced';

  // UI
  static const double defaultPadding = 16;
  static const double defaultRadius = 18;
  static const double buttonHeight = 52;
  static const double cardSpacing = 14;

  static const Duration animationDuration =
      Duration(milliseconds: 250);
}

class AppRoutes {
  AppRoutes._();

  static const String welcome = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String roleSelection = '/role-selection';
}

class AppLanguages {
  AppLanguages._();

  static const Map<String, String> names = {
    'fr': 'Français',
    'en': 'English',
    'ar': 'العربية',
  };

  static const Map<String, Locale> locales = {
    'fr': Locale('fr'),
    'en': Locale('en'),
    'ar': Locale('ar'),
  };
}