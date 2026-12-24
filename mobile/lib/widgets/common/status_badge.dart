
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  final String? label;

  const StatusBadge({
    super.key,
    required this.status,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    final normalized = status.toLowerCase().trim();

    Color background;
    Color foreground;
    IconData icon;

    switch (normalized) {
      case 'accepted':
      case 'verified':
      case 'published':
      case 'completed':
      case 'validated':
        background = AppColors.successLight;
        foreground = AppColors.success;
        icon = Icons.check_circle_outline;
        break;

      case 'rejected':
      case 'cancelled':
      case 'canceled':
        background = AppColors.errorLight;
        foreground = AppColors.error;
        icon = Icons.cancel_outlined;
        break;

      case 'pending':
      case 'draft':
      case 'full':
        background = AppColors.warningLight;
        foreground = AppColors.warning;
        icon = Icons.access_time;
        break;

      default:
        background = AppColors.infoLight;
        foreground = AppColors.info;
        icon = Icons.info_outline;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: foreground),
          const SizedBox(width: 5),
          Text(
            label ?? status,
            style: TextStyle(
              color: foreground,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
