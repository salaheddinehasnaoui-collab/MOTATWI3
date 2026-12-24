import 'package:flutter/material.dart';

import '../../models/user_model.dart';
import '../../theme/app_colors.dart';
import '../common/custom_card.dart';
import '../common/status_badge.dart';

class AdminUserCard extends StatelessWidget {
  final UserModel user;
  final VoidCallback? onTap;
  final VoidCallback? onActivate;
  final VoidCallback? onDeactivate;
  final VoidCallback? onDelete;
  final String? roleLabel;
  final String? activeLabel;
  final String? inactiveLabel;
  final String? activateLabel;
  final String? deactivateLabel;
  final String? detailsLabel;
  final String? deleteLabel;
  final String? nameFallback;
  final String? emailFallback;
  final Color? roleColor;
  final IconData? roleIcon;
  final bool isUpdating;

  const AdminUserCard({
    super.key,
    required this.user,
    this.onTap,
    this.onActivate,
    this.onDeactivate,
    this.onDelete,
    this.roleLabel,
    this.activeLabel,
    this.inactiveLabel,
    this.activateLabel,
    this.deactivateLabel,
    this.detailsLabel,
    this.deleteLabel,
    this.nameFallback,
    this.emailFallback,
    this.roleColor,
    this.roleIcon,
    this.isUpdating = false,
  });

  @override
  Widget build(BuildContext context) {
    final fullName = user.fullName.isNotEmpty
        ? user.fullName
        : user.email.isNotEmpty
        ? user.email
        : nameFallback ?? '';
    final itemColor = roleColor ?? AppColors.primary;

    return CustomCard(
      margin: const EdgeInsets.only(bottom: 12),
      onTap: onTap,
      child: Row(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: itemColor.withValues(alpha: 0.12),
            child: roleIcon == null
                ? Text(
                    fullName.isNotEmpty ? fullName[0].toUpperCase() : '?',
                    style: TextStyle(
                      color: itemColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  )
                : Icon(roleIcon, color: itemColor),
          ),
          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user.email.isNotEmpty ? user.email : emailFallback ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    StatusBadge(
                      status: user.role,
                      label: roleLabel ?? user.role,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      user.isActive
                          ? activeLabel ?? 'Actif'
                          : inactiveLabel ?? 'Inactif',
                      style: TextStyle(
                        color: user.isActive
                            ? AppColors.success
                            : AppColors.error,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          if (isUpdating)
            const Padding(
              padding: EdgeInsets.all(12),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              ),
            )
          else ...[
            if (detailsLabel != null && onTap != null)
              TextButton(onPressed: onTap, child: Text(detailsLabel!)),
            if (onActivate != null || onDeactivate != null || onDelete != null)
              PopupMenuButton<String>(
                onSelected: (value) {
                  switch (value) {
                    case 'activate':
                      onActivate?.call();
                      break;
                    case 'deactivate':
                      onDeactivate?.call();
                      break;
                    case 'delete':
                      onDelete?.call();
                      break;
                  }
                },
                itemBuilder: (context) => [
                  if (!user.isActive && onActivate != null)
                    PopupMenuItem(
                      value: 'activate',
                      child: Text(activateLabel ?? 'Activer'),
                    ),
                  if (user.isActive && onDeactivate != null)
                    PopupMenuItem(
                      value: 'deactivate',
                      child: Text(deactivateLabel ?? 'Désactiver'),
                    ),
                  if (onDelete != null)
                    PopupMenuItem(
                      value: 'delete',
                      child: Text(
                        deleteLabel ?? 'Supprimer',
                        style: const TextStyle(color: AppColors.error),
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
