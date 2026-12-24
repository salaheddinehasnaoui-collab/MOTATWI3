
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

class VolunteerSkillChip extends StatelessWidget {
  final String skillName;
  final String? level;
  final VoidCallback? onRemove;

  const VolunteerSkillChip({
    super.key,
    required this.skillName,
    this.level,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 9,
      ),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.workspace_premium_outlined,
            size: 16,
            color: AppColors.primary,
          ),
          const SizedBox(width: 6),
          Text(
            skillName,
            style: const TextStyle(
              color: AppColors.primaryDark,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (level != null && level!.isNotEmpty) ...[
            const SizedBox(width: 5),
            Text(
              '• $level',
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 10,
              ),
            ),
          ],
          if (onRemove != null) ...[
            const SizedBox(width: 7),
            InkWell(
              onTap: onRemove,
              child: const Icon(
                Icons.close,
                size: 16,
                color: AppColors.error,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
