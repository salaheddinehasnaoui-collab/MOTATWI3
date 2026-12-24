import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'app_localizations.dart';

class StatusHelper {
  StatusHelper._();

  static String getLabel(
    String status, {
    String language = 'fr',
  }) {
    final loc = AppLocalizations(
      AppLocalizations.normalizeLanguage(language),
    );

    final normalized = status.toLowerCase().trim();

    switch (normalized) {
      case 'pending':
        return loc.tr('pending');

      case 'verified':
      case 'accepted':
        return normalized == 'verified'
            ? loc.tr('verified')
            : loc.tr('accept');

      case 'rejected':
        return loc.tr('rejected');

      case 'published':
        return loc.tr('published');

      case 'draft':
        return loc.tr('draft');

      case 'full':
        return loc.tr('full');

      case 'completed':
        return loc.tr('completed');

      case 'cancelled':
        return loc.tr('cancelled');

      case 'active':
        return loc.tr('active');

      case 'inactive':
        return loc.tr('inactive');

      default:
        return status;
    }
  }

  static Color getColor(String status) {
    switch (status.toLowerCase().trim()) {
      case 'published':
      case 'verified':
      case 'accepted':
      case 'completed':
      case 'active':
        return AppColors.success;

      case 'pending':
      case 'draft':
        return AppColors.warning;

      case 'rejected':
      case 'cancelled':
      case 'inactive':
        return AppColors.error;

      case 'full':
        return AppColors.info;

      default:
        return AppColors.secondaryText;
    }
  }

  static Color getBackgroundColor(String status) {
    switch (status.toLowerCase().trim()) {
      case 'published':
      case 'verified':
      case 'accepted':
      case 'completed':
      case 'active':
        return AppColors.successLight;

      case 'pending':
      case 'draft':
        return AppColors.warningLight;

      case 'rejected':
      case 'cancelled':
      case 'inactive':
        return AppColors.errorLight;

      case 'full':
        return AppColors.infoLight;

      default:
        return AppColors.inputBackground;
    }
  }

  static bool isSuccessful(String status) {
    return [
      'published',
      'verified',
      'accepted',
      'completed',
      'active',
    ].contains(status.toLowerCase().trim());
  }

  static bool isPending(String status) {
    return status.toLowerCase().trim() == 'pending';
  }

  static bool isRejected(String status) {
    return [
      'rejected',
      'cancelled',
    ].contains(status.toLowerCase().trim());
  }
}