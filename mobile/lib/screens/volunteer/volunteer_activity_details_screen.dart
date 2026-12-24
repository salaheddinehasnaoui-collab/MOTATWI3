import 'package:flutter/material.dart';

import '../../models/activity_model.dart';
import '../../services/api_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/volunteer/volunteer_activity_details_widgets.dart';
import 'volunteer_favorites_screen.dart';

class VolunteerActivityDetailsScreen extends StatefulWidget {
  final String activityId;
  final String selectedLanguage;
  final Map<String, dynamic>? initialActivity;

  const VolunteerActivityDetailsScreen({
    super.key,
    required this.activityId,
    this.selectedLanguage = 'Français',
    this.initialActivity,
  });

  @override
  State<VolunteerActivityDetailsScreen> createState() =>
      _VolunteerActivityDetailsScreenState();
}

class _VolunteerActivityDetailsScreenState
    extends State<VolunteerActivityDetailsScreen> {
  ActivityModel? activity;

  bool isLoading = true;
  bool isApplying = false;
  bool isFavorite = false;
  bool isFavoriteLoading = false;

  String? errorMessage;

  bool get isArabic => widget.selectedLanguage == 'العربية';
  bool get isEnglish => widget.selectedLanguage == 'English';

  String tr(String fr, String en, String ar) {
    if (isArabic) return ar;
    if (isEnglish) return en;
    return fr;
  }

  @override
  void initState() {
    super.initState();

    if (widget.initialActivity != null) {
      activity = ActivityModel.fromJson(widget.initialActivity!);
    }

    loadDetails();
    loadFavoriteStatus();
  }

  Future<void> loadDetails() async {
    if (mounted) {
      setState(() {
        isLoading = activity == null;
        errorMessage = null;
      });
    }

    try {
      final result = await ApiService.get('activities/${widget.activityId}');

      if (!mounted) return;

      if (result['success'] == true) {
        final data = result['data'];

        dynamic activityData;

        if (data is Map && data['activity'] is Map) {
          activityData = data['activity'];
        } else if (data is Map && data['id'] != null) {
          activityData = data;
        }

        if (activityData is Map) {
          setState(() {
            activity = ActivityModel.fromJson(
              Map<String, dynamic>.from(activityData),
            );
            isLoading = false;
          });
        } else {
          setState(() {
            isLoading = false;
            errorMessage = tr(
              'Réponse invalide du serveur.',
              'Invalid server response.',
              'استجابة غير صالحة من الخادم.',
            );
          });
        }
      } else {
        setState(() {
          isLoading = false;
          errorMessage =
              result['message']?.toString() ??
              tr(
                'Impossible de charger les détails.',
                'Unable to load details.',
                'تعذر تحميل التفاصيل.',
              );
        });
      }
    } catch (e) {
      debugPrint('Activity details error: $e');

      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = tr(
          'Une erreur est survenue.',
          'An error occurred.',
          'حدث خطأ.',
        );
      });
    }
  }

  Future<void> loadFavoriteStatus() async {
    try {
      final result = await ApiService.get('volunteer/favorites');

      if (!mounted || result['success'] != true) return;

      final data = result['data'];
      final favorites = data is Map ? data['favorites'] : null;

      List<dynamic> items = [];

      if (favorites is Map && favorites['data'] is List) {
        items = favorites['data'];
      } else if (favorites is List) {
        items = favorites;
      }

      final exists = items.any((item) {
        if (item is! Map) return false;

        final favoriteActivity = item['activity'];

        final id = favoriteActivity is Map
            ? favoriteActivity['id']
            : item['activity_id'];

        return id?.toString() == widget.activityId;
      });

      if (mounted) {
        setState(() => isFavorite = exists);
      }
    } catch (e) {
      debugPrint('Favorite status error: $e');
    }
  }

  Future<void> toggleFavorite() async {
    if (isFavoriteLoading) return;

    setState(() => isFavoriteLoading = true);

    try {
      final result = isFavorite
          ? await ApiService.delete('volunteer/favorites/${widget.activityId}')
          : await ApiService.post(
              'volunteer/favorites/${widget.activityId}',
              {},
            );

      if (!mounted) return;

      setState(() => isFavoriteLoading = false);

      if (result['success'] == true) {
        setState(() => isFavorite = !isFavorite);

        favoritesRefreshNotifier.value++;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isFavorite
                  ? tr(
                      'Ajouté aux favoris.',
                      'Added to favorites.',
                      'تمت الإضافة إلى المفضلة.',
                    )
                  : tr(
                      'Supprimé des favoris.',
                      'Removed from favorites.',
                      'تمت الإزالة من المفضلة.',
                    ),
            ),
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result['message']?.toString() ??
                  tr(
                    'Impossible de modifier les favoris.',
                    'Unable to update favorites.',
                    'تعذر تحديث المفضلة.',
                  ),
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } catch (e) {
      debugPrint('Toggle favorite error: $e');

      if (!mounted) return;

      setState(() => isFavoriteLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr('Une erreur est survenue.', 'An error occurred.', 'حدث خطأ.'),
          ),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  String getText(dynamic value, {String? fallback}) {
    if (value == null || value.toString().trim().isEmpty) {
      return fallback ?? tr('Non précisé', 'Not specified', 'غير محدد');
    }

    return value.toString();
  }

  String formatDate(DateTime? date) {
    if (date == null) {
      return tr('Non précisée', 'Not specified', 'غير محدد');
    }

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  String formatTime(dynamic value) {
    if (value == null || value.toString().isEmpty) {
      return '--:--';
    }

    final date = DateTime.tryParse(value.toString());

    if (date != null) {
      return '${date.hour.toString().padLeft(2, '0')}:'
          '${date.minute.toString().padLeft(2, '0')}';
    }

    final text = value.toString();

    if (text.length >= 5 && text.contains(':')) {
      return text.substring(0, 5);
    }

    return text;
  }

  String get cityName {
    return activity?.localizedCityName(widget.selectedLanguage) ?? '';
  }

  String get categoryName {
    return activity?.localizedCategoryName(widget.selectedLanguage) ?? '';
  }

  int get totalPlaces => activity?.nombrePlaces ?? 0;

  int get remainingPlaces {
    if (activity == null) return 0;

    final explicit = activity!.placesRestantes;

    if (explicit != null) return explicit;

    final accepted = activity!.acceptedApplicationsCount ?? 0;

    return totalPlaces - accepted;
  }

  bool get isFull => remainingPlaces <= 0;

  String get activityStatus {
    switch (activity?.statut.toLowerCase()) {
      case 'published':
        return tr('Publiée', 'Published', 'منشورة');
      case 'full':
        return tr('Complet', 'Full', 'مكتمل');
      case 'completed':
        return tr('Terminée', 'Completed', 'منتهية');
      case 'cancelled':
        return tr('Annulée', 'Cancelled', 'ملغاة');
      case 'draft':
        return tr('Brouillon', 'Draft', 'مسودة');
      default:
        return tr('Activité', 'Activity', 'نشاط');
    }
  }

  Color get statusColor {
    switch (activity?.statut.toLowerCase()) {
      case 'published':
        return AppColors.success;
      case 'full':
        return AppColors.warning;
      case 'completed':
        return AppColors.info;
      case 'cancelled':
        return AppColors.error;
      default:
        return AppColors.secondaryText;
    }
  }

  Future<void> applyForActivity() async {
    if (isApplying || isFull) return;

    final messageController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          tr(
            'Postuler à cette activité',
            'Apply for this activity',
            'التقدم لهذا النشاط',
          ),
        ),
        content: TextField(
          controller: messageController,
          maxLines: 4,
          maxLength: 2000,
          decoration: InputDecoration(
            hintText: tr(
              'Votre message (facultatif)',
              'Your message (optional)',
              'رسالتك (اختياري)',
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(tr('Annuler', 'Cancel', 'إلغاء')),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: Text(tr('Confirmer', 'Confirm', 'تأكيد')),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) {
      messageController.dispose();
      return;
    }

    setState(() => isApplying = true);

    try {
      final result = await ApiService.post(
        'activities/${widget.activityId}/apply',
        {'message': messageController.text.trim()},
      );

      messageController.dispose();

      if (!mounted) return;

      setState(() => isApplying = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result['success'] == true
                ? tr(
                    'Candidature envoyée avec succès.',
                    'Application submitted successfully.',
                    'تم إرسال طلبك بنجاح.',
                  )
                : (result['message']?.toString() ??
                      tr(
                        'Impossible d’envoyer votre candidature.',
                        'Unable to submit your application.',
                        'تعذر إرسال طلبك.',
                      )),
          ),
          backgroundColor: result['success'] == true
              ? AppColors.primary
              : AppColors.error,
        ),
      );

      if (result['success'] == true) {
        await loadDetails();
      }
    } catch (e) {
      debugPrint('Apply activity error: $e');

      messageController.dispose();

      if (!mounted) return;

      setState(() => isApplying = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr('Une erreur est survenue.', 'An error occurred.', 'حدث خطأ.'),
          ),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Widget buildDetails() {
    final currentActivity = activity!;

    final address = currentActivity.adresse?.trim() ?? '';

    final date = formatDate(currentActivity.dateDebut);

    final time = formatTime(
      currentActivity.heureDebut ??
          currentActivity.dateDebut?.toIso8601String(),
    );

    final title = getText(
      currentActivity.titre,
      fallback: tr('Activité', 'Activity', 'نشاط'),
    );

    final description = getText(
      currentActivity.description,
      fallback: tr(
        'Aucune description disponible.',
        'No description available.',
        'لا يوجد وصف متاح.',
      ),
    );

    final progress = totalPlaces <= 0
        ? 0.0
        : (remainingPlaces / totalPlaces).clamp(0.0, 1.0);

    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: loadDetails,
            color: AppColors.primary,
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                ActivityDetailsHero(
                  activity: currentActivity,
                  isFavorite: isFavorite,
                  isFavoriteLoading: isFavoriteLoading,
                  onBack: () => Navigator.pop(context),
                  onFavorite: toggleFavorite,
                ),
                Transform.translate(
                  offset: const Offset(0, -18),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                    decoration: const BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(24),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 13,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Text(
                              activityStatus,
                              style: TextStyle(
                                color: statusColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                        if (categoryName.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Text(
                            categoryName,
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 15),
                        Wrap(
                          spacing: 14,
                          runSpacing: 10,
                          children: [
                            ActivityDetailsMetaItem(
                              icon: Icons.calendar_today_outlined,
                              text: date,
                            ),
                            ActivityDetailsMetaItem(
                              icon: Icons.access_time,
                              text: time,
                            ),
                            if (cityName.isNotEmpty)
                              ActivityDetailsMetaItem(
                                icon: Icons.location_on_outlined,
                                text: cityName,
                              ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        const Divider(color: AppColors.divider),
                        const SizedBox(height: 16),
                        Text(
                          tr('Description', 'Description', 'الوصف'),
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 9),
                        Text(
                          description,
                          style: const TextStyle(
                            fontSize: 14,
                            height: 1.55,
                            color: AppColors.secondaryText,
                          ),
                        ),
                        const SizedBox(height: 24),
                        ActivityPlacesCard(
                          title: tr(
                            'Places disponibles',
                            'Available places',
                            'الأماكن المتاحة',
                          ),
                          remainingPlaces: remainingPlaces,
                          totalPlaces: totalPlaces,
                          progress: progress,
                        ),
                        if (address.isNotEmpty) ...[
                          const SizedBox(height: 20),
                          Text(
                            tr('Adresse', 'Address', 'العنوان'),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ActivityAddressCard(address: address),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        ActivityApplyButton(
          isApplying: isApplying,
          isFull: isFull,
          label: tr('Je m’inscris', 'Apply now', 'سجل الآن'),
          fullLabel: tr('Complet', 'Full', 'مكتمل'),
          onPressed: applyForActivity,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        textTheme: Theme.of(context).textTheme
            .apply(fontFamily: isArabic ? 'Cairo' : 'Inter'),
      ),
      child: Directionality(
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                )
              : errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 55,
                          color: AppColors.error,
                        ),
                        const SizedBox(height: 12),
                        Text(errorMessage!, textAlign: TextAlign.center),
                        const SizedBox(height: 15),
                        ElevatedButton.icon(
                          onPressed: loadDetails,
                          icon: const Icon(Icons.refresh),
                          label: Text(
                            tr('Réessayer', 'Retry', 'إعادة المحاولة'),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : activity == null
              ? Center(
                  child: Text(
                    tr(
                      'Activité introuvable.',
                      'Activity not found.',
                      'النشاط غير موجود.',
                    ),
                  ),
                )
              : buildDetails(),
        ),
      ),
    );
  }
}
