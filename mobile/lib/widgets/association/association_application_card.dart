import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../common/custom_card.dart';
import '../common/status_badge.dart';

class AssociationApplicationCard extends StatelessWidget {
  final String volunteerName;
  final String activityTitle;
  final String status;
  final String? volunteerEmail;
  final String? applicationDate;
  final String? statusLabel;
  final String acceptLabel;
  final String rejectLabel;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;
  final VoidCallback? onTap;

  const AssociationApplicationCard({
    super.key,
    required this.volunteerName,
    required this.activityTitle,
    required this.status,
    this.volunteerEmail,
    this.applicationDate,
    this.statusLabel,
    this.acceptLabel = 'Accepter',
    this.rejectLabel = 'Refuser',
    this.onAccept,
    this.onReject,
    this.onTap,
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
              const CircleAvatar(
                backgroundColor: AppColors.primaryLight,
                child: Icon(Icons.person_outline, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      volunteerName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (volunteerEmail != null)
                      Text(
                        volunteerEmail!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.secondaryText,
                        ),
                      ),
                  ],
                ),
              ),
              StatusBadge(status: status, label: statusLabel),
            ],
          ),
          const Divider(height: 24),
          Text(
            activityTitle,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          if (applicationDate != null) ...[
            const SizedBox(height: 8),
            Text(
              applicationDate!,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.secondaryText,
              ),
            ),
          ],
          if (onAccept != null || onReject != null) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                if (onAccept != null)
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: onAccept,
                      icon: const Icon(Icons.check, size: 17),
                      label: Text(acceptLabel),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                if (onAccept != null && onReject != null)
                  const SizedBox(width: 8),
                if (onReject != null)
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onReject,
                      icon: const Icon(Icons.close, size: 17),
                      label: Text(rejectLabel),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                      ),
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
