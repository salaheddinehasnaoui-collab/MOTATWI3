import 'package:flutter/material.dart';

import '../../models/activity_model.dart';

const Color _green = Color(0xFF237A57);
const Color _greenLight = Color(0xFFE8F4EC);
const Color _textDark = Color(0xFF18563D);
const Color _textGrey = Color(0xFF6B7280);

class VolunteerActivityListCard extends StatelessWidget {
  final ActivityModel activity;
  final String language;
  final VoidCallback? onTap;

  const VolunteerActivityListCard({
    super.key,
    required this.activity,
    required this.language,
    this.onTap,
  });

  bool get isArabic => language == 'العربية';

  String tr(String fr, String en, String ar) {
    if (language == 'العربية') return ar;
    if (language == 'English') return en;
    return fr;
  }

  String get categoryName =>
      activity.localizedCategoryName(language);

  String get cityName =>
      activity.localizedCityName(language);

  String get activityTitle => activity.titre.isNotEmpty
      ? activity.titre
      : tr('Activité', 'Activity', 'نشاط');

  String get activityDate {
    if (activity.dateDebut == null) {
      return tr(
        'Date non disponible',
        'Date unavailable',
        'التاريخ غير متوفر',
      );
    }

    return activity.formattedDate;
  }

  IconData get categoryIcon {
    final value = categoryName.toLowerCase();

    if (value.contains('environnement') ||
        value.contains('environment') ||
        value.contains('nettoyage') ||
        value.contains('cleaning') ||
        value.contains('nature') ||
        value.contains('بيئة')) {
      return Icons.eco_outlined;
    }

    if (value.contains('education') ||
        value.contains('éducation') ||
        value.contains('تعليم')) {
      return Icons.menu_book_outlined;
    }

    if (value.contains('santé') ||
        value.contains('sante') ||
        value.contains('health') ||
        value.contains('صحة')) {
      return Icons.health_and_safety_outlined;
    }

    if (value.contains('social') || value.contains('اجتماعي')) {
      return Icons.volunteer_activism_outlined;
    }

    return Icons.favorite_border;
  }

  Widget _imagePlaceholder({double iconSize = 55}) {
    return Container(
      color: _greenLight,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.volunteer_activism_outlined,
              size: iconSize,
              color: _green.withAlpha(150),
            ),
            const SizedBox(height: 8),
            const Text(
              'MOTATWI3',
              style: TextStyle(
                color: _green,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _activityImage() {
    final url = activity.imageUrl;

    return SizedBox(
      width: double.infinity,
      height: 185,
      child: url == null
          ? _imagePlaceholder()
          : Image.network(
              url,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _imagePlaceholder(),
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;

                return Container(
                  color: _greenLight,
                  child: const Center(
                    child: CircularProgressIndicator(
                      color: _green,
                      strokeWidth: 2,
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        children: [
          Icon(icon, size: 17, color: _green),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: _textGrey,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  _activityImage(),
                  if (categoryName.isNotEmpty)
                    Positioned(
                      top: 13,
                      left: isArabic ? null : 13,
                      right: isArabic ? 13 : null,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(240),
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              categoryIcon,
                              size: 15,
                              color: _green,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              categoryName,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: _textDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 15, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      activityTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        height: 1.35,
                        fontWeight: FontWeight.bold,
                        color: _textDark,
                      ),
                    ),
                    const SizedBox(height: 13),
                    if (cityName.isNotEmpty)
                      _infoRow(
                        Icons.location_on_outlined,
                        cityName,
                      ),
                    _infoRow(
                      Icons.calendar_today_outlined,
                      activityDate,
                    ),
                    _infoRow(
                      Icons.people_outline_rounded,
                      tr(
                        '${activity.nombrePlaces} places',
                        '${activity.nombrePlaces} places',
                        '${activity.nombrePlaces} أماكن',
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      height: 1,
                      color: const Color(0xFFF0F2EF),
                    ),
                    const SizedBox(height: 13),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            tr(
                              'Découvrir cette activité',
                              'Discover this activity',
                              'اكتشف هذا النشاط',
                            ),
                            style: const TextStyle(
                              color: _green,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(7),
                          decoration: const BoxDecoration(
                            color: _greenLight,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isArabic
                                ? Icons.arrow_back_rounded
                                : Icons.arrow_forward_rounded,
                            color: _green,
                            size: 18,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}