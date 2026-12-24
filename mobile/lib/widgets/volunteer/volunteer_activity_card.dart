import 'package:flutter/material.dart';

import '../../models/activity_model.dart';
import '../../theme/app_colors.dart';
import '../common/custom_card.dart';
import '../common/status_badge.dart';

class VolunteerActivityCard extends StatelessWidget {
  final ActivityModel activity;
  final String language;
  final VoidCallback? onTap;
  final VoidCallback? onFavorite;
  final bool isFavorite;
  final String? associationName;

  const VolunteerActivityCard({
    super.key,
    required this.activity,
    this.language = 'Français',
    this.onTap,
    this.onFavorite,
    this.isFavorite = false,
    this.associationName,
  });

  String get _city => activity.localizedCityName(language);

  @override
  Widget build(BuildContext context) {
    final imageUrl = activity.imageUrl;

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
                        height: 165,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _imagePlaceholder();
                        },
                      )
                    : _imagePlaceholder(),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: IconButton(
                  onPressed: onFavorite,
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white.withValues(alpha: 0.95),
                  ),
                  icon: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: isFavorite
                        ? AppColors.error
                        : AppColors.primary,
                  ),
                ),
              ),
              Positioned(
                top: 12,
                left: 12,
                child: StatusBadge(status: activity.statut),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity.titre,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (associationName != null) ...[
                  const SizedBox(height: 7),
                  _infoRow(Icons.business_outlined, associationName!),
                ],
                const SizedBox(height: 10),
                Wrap(
                  spacing: 14,
                  runSpacing: 8,
                  children: [
                    if (_city.isNotEmpty)
                      _infoRow(Icons.location_on_outlined, _city),
                    if (activity.formattedDate.isNotEmpty)
                      _infoRow(
                        Icons.calendar_today_outlined,
                        activity.formattedDate,
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.people_outline,
                      color: AppColors.primary,
                      size: 18,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        '${activity.nombrePlaces} places',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_ios,
                      size: 14,
                      color: AppColors.primary,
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

  Widget _imagePlaceholder() {
    return Container(
      height: 165,
      width: double.infinity,
      color: AppColors.primaryLight,
      child: const Icon(
        Icons.volunteer_activism_outlined,
        size: 48,
        color: AppColors.primary,
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: AppColors.icon),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            text,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
}