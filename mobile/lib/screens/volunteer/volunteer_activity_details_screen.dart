
import 'package:flutter/material.dart';
import 'volunteer_favorites_screen.dart';
import '../../services/api_service.dart';
import '../../theme/app_colors.dart';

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
  Map<String, dynamic>? activity;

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
    activity = widget.initialActivity;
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
      final result =
          await ApiService.get('activities/${widget.activityId}');

      if (!mounted) return;

      if (result['success'] == true) {
        final data = result['data'];

        if (data is Map && data['activity'] is Map) {
          setState(() {
            activity = Map<String, dynamic>.from(data['activity']);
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
          errorMessage = result['message']?.toString() ??
              tr(
                'Impossible de charger les détails.',
                'Unable to load details.',
                'تعذر تحميل التفاصيل.',
              );
        });
      }
    } catch (_) {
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
    } catch (_) {
      // Keep the favorite button usable even if status cannot be loaded.
    }
  }

  Future<void> toggleFavorite() async {
    if (isFavoriteLoading) return;

    setState(() => isFavoriteLoading = true);

    try {
      final result = isFavorite
          ? await ApiService.delete(
              'volunteer/favorites/${widget.activityId}',
            )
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
    } catch (_) {
      if (!mounted) return;

      setState(() => isFavoriteLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(
              'Une erreur est survenue.',
              'An error occurred.',
              'حدث خطأ.',
            ),
          ),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  String getText(dynamic value, [String? fallback]) {
    if (value == null || value.toString().trim().isEmpty) {
      return fallback ??
          tr('Non précisé', 'Not specified', 'غير محدد');
    }
    return value.toString();
  }

  String getRelatedName(dynamic value) {
    if (value is! Map) return '';

    String? name;

    if (isArabic) {
      name = value['nom_ar']?.toString();
    } else if (isEnglish) {
      name = value['nom_en']?.toString();
    } else {
      name = value['nom_fr']?.toString();
    }

    name ??= value['nom_fr']?.toString();
    name ??= value['nom_en']?.toString();
    name ??= value['nom_ar']?.toString();
    name ??= value['name']?.toString();
    name ??= value['nom']?.toString();

    return name ?? '';
  }

  String formatDate(dynamic value) {
    if (value == null) {
      return tr('Non précisée', 'Not specified', 'غير محدد');
    }

    final date = DateTime.tryParse(value.toString());
    if (date == null) return value.toString();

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

  String? imageUrl() {
    if (activity == null) return null;

    dynamic value =
        activity!['image_url'] ?? activity!['image'];

    if (value is Map) {
      value = value['url'] ?? value['path'];
    }

    if (value == null) return null;

    final url = value.toString().trim();
    final uri = Uri.tryParse(url);

    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      return null;
    }

    return url;
  }

  int get totalPlaces {
    return int.tryParse(
          activity?['nombre_places']?.toString() ?? '0',
        ) ??
        0;
  }

  int get remainingPlaces {
    final explicit = int.tryParse(
      activity?['places_restantes']?.toString() ?? '',
    );

    if (explicit != null) return explicit;

    final accepted = int.tryParse(
          activity?['accepted_applications_count']?.toString() ?? '0',
        ) ??
        0;

    return totalPlaces - accepted;
  }

  String get activityStatus {
    final status = activity?['statut']?.toString().toLowerCase();

    switch (status) {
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

  Future<void> applyForActivity() async {
    if (isApplying || remainingPlaces <= 0) return;

    final messageController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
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
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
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

      final data = result['data'];

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result['success'] == true
                ? (data is Map
                    ? getText(
                        data['message'],
                        tr(
                          'Candidature envoyée avec succès.',
                          'Application submitted successfully.',
                          'تم إرسال طلبك بنجاح.',
                        ),
                      )
                    : tr(
                        'Candidature envoyée avec succès.',
                        'Application submitted successfully.',
                        'تم إرسال طلبك بنجاح.',
                      ))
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
    } catch (_) {
      messageController.dispose();

      if (!mounted) return;

      setState(() => isApplying = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(
              'Une erreur est survenue.',
              'An error occurred.',
              'حدث خطأ.',
            ),
          ),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Widget imagePlaceholder() {
    return Container(
      color: const Color(0xFFE4F3EA),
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

  Widget buildHeroImage() {
    final url = imageUrl();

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
              errorBuilder: (_, __, ___) => imagePlaceholder(),
            )
          else
            imagePlaceholder(),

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
              onTap: () => Navigator.pop(context),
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
              onTap: toggleFavorite,
              loading: isFavoriteLoading,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildMetaItem(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 17, color: AppColors.secondaryText),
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

  Widget buildDetails() {
    final data = activity!;

    final city = getRelatedName(data['city']);
    final address = getText(
      data['adresse'],
      tr(
        'Lieu non précisé',
        'Location not specified',
        'المكان غير محدد',
      ),
    );

    final date = formatDate(data['date_debut']);
    final time = formatTime(
      data['heure_debut'] ?? data['date_debut'],
    );

    final title = getText(
      data['titre'],
      tr('Activité', 'Activity', 'نشاط'),
    );

    final description = getText(
      data['description'],
      tr(
        'Aucune description disponible.',
        'No description available.',
        'لا يوجد وصف متاح.',
      ),
    );

    final full = remainingPlaces <= 0;

    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: loadDetails,
            color: AppColors.primary,
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                buildHeroImage(),

                Transform.translate(
                  offset: const Offset(0, -18),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(
                      20, 18, 20, 24,
                    ),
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
                              color: const Color(0xFFDDF5E7),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Text(
                              activityStatus,
                              style: const TextStyle(
                                color: Color(0xFF16834A),
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF172B22),
                          ),
                        ),

                        const SizedBox(height: 15),

                        Wrap(
                          spacing: 14,
                          runSpacing: 10,
                          children: [
                            buildMetaItem(
                              Icons.calendar_today_outlined,
                              date,
                            ),
                            buildMetaItem(
                              Icons.access_time,
                              time,
                            ),
                            buildMetaItem(
                              Icons.location_on_outlined,
                              city.isNotEmpty ? city : address,
                            ),
                          ],
                        ),

                        const SizedBox(height: 18),
                        const Divider(color: Color(0xFFE8ECE9)),
                        const SizedBox(height: 16),

                        Text(
                          tr('Description', 'Description', 'الوصف'),
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF172B22),
                          ),
                        ),

                        const SizedBox(height: 9),

                        Text(
                          description,
                          style: const TextStyle(
                            fontSize: 14,
                            height: 1.55,
                            color: Color(0xFF4B5563),
                          ),
                        ),

                        const SizedBox(height: 24),

                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              tr(
                                'Places disponibles',
                                'Available places',
                                'الأماكن المتاحة',
                              ),
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF172B22),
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
                                  '$remainingPlaces / $totalPlaces',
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

                        const SizedBox(height: 10),

                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: LinearProgressIndicator(
                            minHeight: 7,
                            value: totalPlaces <= 0
                                ? 0
                                : (remainingPlaces / totalPlaces)
                                    .clamp(0.0, 1.0),
                            backgroundColor:
                                const Color(0xFFE3EAE5),
                            valueColor:
                                const AlwaysStoppedAnimation(
                              AppColors.primary,
                            ),
                          ),
                        ),

                        if (address != 'Non précisé' &&
                            address != 'Not specified' &&
                            address != 'غير محدد' &&
                            address != 'Lieu non précisé' &&
                            address != 'Location not specified' &&
                            address != 'المكان غير محدد') ...[
                          const SizedBox(height: 22),
                          Text(
                            tr('Adresse', 'Address', 'العنوان'),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF172B22),
                            ),
                          ),
                          const SizedBox(height: 7),
                          buildMetaItem(
                            Icons.location_on_outlined,
                            address,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
          decoration: const BoxDecoration(
            color: Colors.white,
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
                onPressed:
                    (isApplying || full) ? null : applyForActivity,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey.shade400,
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
                            full
                                ? tr('Complet', 'Full', 'مكتمل')
                                : tr(
                                    'Je m’inscris',
                                    'Apply now',
                                    'سجل الآن',
                                  ),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (!full) ...[
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.arrow_forward,
                              size: 19,
                            ),
                          ],
                        ],
                      ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        textTheme: Theme.of(context).textTheme.apply(
              fontFamily: isArabic ? 'Cairo' : 'Inter',
            ),
      ),
      child: Directionality(
        textDirection:
            isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primary,
                  ),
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
                            Text(
                              errorMessage!,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 15),
                            ElevatedButton.icon(
                              onPressed: loadDetails,
                              icon: const Icon(Icons.refresh),
                              label: Text(
                                tr(
                                  'Réessayer',
                                  'Retry',
                                  'إعادة المحاولة',
                                ),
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
