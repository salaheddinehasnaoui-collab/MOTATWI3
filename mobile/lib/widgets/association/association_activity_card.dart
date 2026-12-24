import 'package:flutter/material.dart';

import '../../models/activity_model.dart';
import '../../theme/app_colors.dart';
import '../common/custom_card.dart';
import '../common/status_badge.dart';

class AssociationActivityCard extends StatelessWidget {
  final ActivityModel activity;
  final String language;
  final String? title;
  final String? categoryName;
  final String? locationText;
  final String? startDateText;
  final String? endDateText;
  final String applicationsText;
  final String placesText;
  final String statusLabel;
  final String viewApplicationsLabel;
  final String editLabel;
  final String deleteLabel;
  final String cancelLabel;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onCancel;
  final VoidCallback? onViewApplications;

  const AssociationActivityCard({
    super.key,
    required this.activity,
    this.language = 'Français',
    this.title,
    this.categoryName,
    this.locationText,
    this.startDateText,
    this.endDateText,
    this.applicationsText = 'Candidatures',
    this.placesText = 'Places',
    this.statusLabel = '',
    this.viewApplicationsLabel = 'Candidatures',
    this.editLabel = 'Modifier',
    this.deleteLabel = 'Supprimer',
    this.cancelLabel = 'Annuler',
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.onCancel,
    this.onViewApplications,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl = activity.imageUrl;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return CustomCard(
      padding: EdgeInsets.zero,
      margin: const EdgeInsets.only(bottom: 14),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(18),
                ),
                child: imageUrl != null
                    ? Image.network(
                        imageUrl,
                        height: 185,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, progress) {
                          return progress == null
                              ? child
                              : _placeholder(height: 185);
                        },
                        errorBuilder: (context, error, stackTrace) {
                          return _placeholder(height: 185);
                        },
                      )
                    : _placeholder(height: 185),
              ),
              if (categoryName != null && categoryName!.isNotEmpty)
                Positioned(
                  top: 12,
                  left: isRtl ? null : 12,
                  right: isRtl ? 12 : null,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.category_outlined,
                          size: 15,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          categoryName!,
                          style: const TextStyle(
                            color: AppColors.darkGreen,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title ?? activity.titre,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    StatusBadge(
                      status: activity.statut,
                      label: statusLabel.isEmpty ? null : statusLabel,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (locationText != null && locationText!.isNotEmpty) ...[
                  _info(Icons.location_on_outlined, locationText!),
                  const SizedBox(height: 7),
                ],
                if (startDateText != null && startDateText!.isNotEmpty) ...[
                  _info(Icons.calendar_today_outlined, startDateText!),
                  const SizedBox(height: 7),
                ],
                if (endDateText != null && endDateText!.isNotEmpty) ...[
                  _info(Icons.event_available_outlined, endDateText!),
                  const SizedBox(height: 7),
                ],
                _info(
                  Icons.people_outline,
                  '${activity.applicationsCount ?? 0} $applicationsText',
                ),
                const SizedBox(height: 7),
                _info(
                  Icons.event_seat_outlined,
                  '${activity.nombrePlaces} $placesText',
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (onViewApplications != null)
                      OutlinedButton.icon(
                        onPressed: onViewApplications,
                        icon: const Icon(Icons.people_outline, size: 17),
                        label: Text(viewApplicationsLabel),
                      ),
                    if (onEdit != null)
                      IconButton(
                        onPressed: onEdit,
                        tooltip: editLabel,
                        icon: const Icon(
                          Icons.edit_outlined,
                          color: AppColors.primary,
                        ),
                      ),
                    if (onDelete != null)
                      IconButton(
                        onPressed: onDelete,
                        tooltip: deleteLabel,
                        icon: const Icon(
                          Icons.delete_outline,
                          color: AppColors.error,
                        ),
                      ),
                    if (onCancel != null)
                      IconButton(
                        onPressed: onCancel,
                        tooltip: cancelLabel,
                        icon: const Icon(
                          Icons.cancel_outlined,
                          color: AppColors.error,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholder({double height = 150}) {
    return Container(
      height: height,
      width: double.infinity,
      color: AppColors.primaryLight,
      child: const Icon(
        Icons.volunteer_activism_outlined,
        size: 45,
        color: AppColors.primary,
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
              fontSize: 13,
              color: AppColors.secondaryText,
            ),
          ),
        ),
      ],
    );
  }
}
