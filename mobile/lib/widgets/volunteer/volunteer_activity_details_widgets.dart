import 'package:flutter/material.dart';

import '../../models/activity_model.dart';
import '../../theme/app_colors.dart';
import '../common/custom_card.dart';

class ActivityDetailsHero extends StatelessWidget {
  final ActivityModel activity;
  final bool isFavorite;
  final bool isFavoriteLoading;
  final VoidCallback onBack;
  final VoidCallback onFavorite;

  const ActivityDetailsHero({
    super.key,
    required this.activity,
    required this.isFavorite,
    required this.isFavoriteLoading,
    required this.onBack,
    required this.onFavorite,
  });

  Widget _placeholder() {
    return Container(
      color: AppColors.primaryLight,
      child: const Center(
        child: Icon(
          Icons.volunteer_activism_outlined,
          size: 75,
          color: AppColors.primary,
        ),
      ),
    );
  }

  Widget _roundButton({
    required IconData icon,
    required VoidCallback onTap,
    Color iconColor = AppColors.darkGreen,
    bool loading = false,
  }) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 3,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: loading ? null : onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: loading
                ? const SizedBox(
                    height: 19,
                    width: 19,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primary,
                    ),
                  )
                : Icon(icon, color: iconColor, size: 23),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final url = activity.imageUrl;

    return SizedBox(
      height: 270,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (url != null)
            Image.network(
              url,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _placeholder(),
            )
          else
            _placeholder(),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x55000000),
                  Colors.transparent,
                  Color(0x22000000),
                ],
              ),
            ),
          ),
          Positioned(
            top: 18,
            left: 18,
            child: _roundButton(
              icon: Icons.arrow_back,
              onTap: onBack,
            ),
          ),
          Positioned(
            top: 18,
            right: 18,
            child: _roundButton(
              icon: isFavorite
                  ? Icons.favorite
                  : Icons.favorite_border,
              iconColor:
                  isFavorite ? Colors.red : AppColors.darkGreen,
              onTap: onFavorite,
              loading: isFavoriteLoading,
            ),
          ),
        ],
      ),
    );
  }
}

class ActivityDetailsMetaItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const ActivityDetailsMetaItem({
    super.key,
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 17,
          color: AppColors.secondaryText,
        ),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            text,
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class ActivityPlacesCard extends StatelessWidget {
  final String title;
  final int remainingPlaces;
  final int totalPlaces;
  final double progress;

  const ActivityPlacesCard({
    super.key,
    required this.title,
    required this.remainingPlaces,
    required this.totalPlaces,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final safeRemaining = remainingPlaces < 0 ? 0 : remainingPlaces;

    return CustomCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Row(
                children: [
                  const Icon(
                    Icons.people_alt_outlined,
                    color: AppColors.secondaryText,
                    size: 18,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    '$safeRemaining / $totalPlaces',
                    style: const TextStyle(
                      color: AppColors.darkGreen,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              minHeight: 7,
              value: progress,
              backgroundColor: AppColors.border,
              valueColor: const AlwaysStoppedAnimation(
                AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ActivityAddressCard extends StatelessWidget {
  final String address;

  const ActivityAddressCard({
    super.key,
    required this.address,
  });

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          const Icon(
            Icons.location_on_outlined,
            color: AppColors.primary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              address,
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ActivityApplyButton extends StatelessWidget {
  final bool isApplying;
  final bool isFull;
  final String label;
  final String fullLabel;
  final VoidCallback onPressed;

  const ActivityApplyButton({
    super.key,
    required this.isApplying,
    required this.isFull,
    required this.label,
    required this.fullLabel,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 12,
            offset: Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: (isApplying || isFull) ? null : onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              disabledBackgroundColor: AppColors.disabled,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            child: isApplying
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        isFull ? fullLabel : label,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (!isFull) ...[
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward, size: 19),
                      ],
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}