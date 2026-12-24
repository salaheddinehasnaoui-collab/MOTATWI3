
import 'package:flutter/material.dart';
import '../../models/application_model.dart';
import '../../theme/app_colors.dart';
import '../common/custom_card.dart';
import '../common/status_badge.dart';

class VolunteerApplicationCard extends StatelessWidget {
  final ApplicationModel application;
  final VoidCallback? onTap;
  final VoidCallback? onCancel;
  final String? activityTitle;

  const VolunteerApplicationCard({
    super.key,
    required this.application,
    this.onTap,
    this.onCancel,
    this.activityTitle,
  });

  @override
  Widget build(BuildContext context) {
    final title = activityTitle ??
        application.activity?.titre ??
        'Activity';

    return CustomCard(
      margin: const EdgeInsets.only(bottom: 12),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: AppColors.primaryLight,
                child: Icon(
                  Icons.volunteer_activism,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                    fontSize: 15,
                  ),
                ),
              ),
              StatusBadge(status: application.statut),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 16,
                color: AppColors.icon,
              ),
              const SizedBox(width: 7),
              Text(
                application.formattedDate,
                style: const TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 12,
                ),
              ),
              const Spacer(),
              if (application.isPending && onCancel != null)
                TextButton(
                  onPressed: onCancel,
                  child: const Text(
                    'Cancel request',
                    style: TextStyle(color: AppColors.error),
                  ),
                ),
            ],
          ),
          if (application.isValidated) ...[
            const Divider(color: AppColors.divider),
            const Row(
              children: [
                Icon(
                  Icons.verified,
                  color: AppColors.success,
                  size: 18,
                ),
                SizedBox(width: 7),
                Text(
                  'Attendance validated',
                  style: TextStyle(
                    color: AppColors.success,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
