import 'package:flutter/material.dart';

import '../../models/activity_model.dart';
import '../../theme/app_colors.dart';
import '../common/custom_card.dart';
import '../common/status_badge.dart';

class AdminActivityCard extends StatelessWidget {
  final ActivityModel activity;
  final VoidCallback? onTap;
  final VoidCallback? onChangeStatus;
  final VoidCallback? onDelete;

  const AdminActivityCard({
    super.key,
    required this.activity,
    this.onTap,
    this.onChangeStatus,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      margin: const EdgeInsets.only(bottom: 12),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  activity.titre,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              StatusBadge(status: activity.statut),
            ],
          ),
          const SizedBox(height: 12),
          if (activity.adresse != null)
            _info(Icons.location_on_outlined, activity.adresse!),
          const SizedBox(height: 7),
          _info(
            Icons.calendar_today_outlined,
            activity.formattedDate.isEmpty
                ? 'Date non définie'
                : activity.formattedDate,
          ),
          const SizedBox(height: 7),
          _info(
            Icons.people_outline,
            '${activity.applicationsCount ?? 0} candidatures',
          ),
          if (onChangeStatus != null || onDelete != null) ...[
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (onChangeStatus != null)
                  TextButton.icon(
                    onPressed: onChangeStatus,
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Statut'),
                  ),
                if (onDelete != null)
                  IconButton(
                    onPressed: onDelete,
                    icon: const Icon(
                      Icons.delete_outline,
                      color: AppColors.error,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _info(IconData icon, String value) {
    return Row(
      children: [
        Icon(icon, size: 17, color: AppColors.icon),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.secondaryText,
            ),
          ),
        ),
      ],
    );
  }
}