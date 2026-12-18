
import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../../theme/app_colors.dart';

class VolunteerFavoritesScreen extends StatefulWidget {
  final String selectedLanguage;

  const VolunteerFavoritesScreen({
    super.key,
    this.selectedLanguage = 'Français',
  });

  @override
  State<VolunteerFavoritesScreen> createState() =>
      _VolunteerFavoritesScreenState();
}

class _VolunteerFavoritesScreenState
    extends State<VolunteerFavoritesScreen> {
  bool isLoading = true;
  String? errorMessage;

  List<dynamic> favorites = [];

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
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    final response = await ApiService.get('volunteer/favorites');

    if (!mounted) return;

    if (response['success'] == true) {
      final data = response['data'];
      List<dynamic> result = [];

      if (data is Map && data['favorites'] is Map) {
        final paginator = data['favorites'];

        if (paginator['data'] is List) {
          result = paginator['data'];
        }
      } else if (data is Map && data['favorites'] is List) {
        result = data['favorites'];
      }

      setState(() {
        favorites = result;
        isLoading = false;
      });
    } else {
      setState(() {
        errorMessage = response['message'] ??
            tr(
              'Impossible de charger les favoris.',
              'Unable to load favorites.',
              'تعذر تحميل المفضلة.',
            );
        isLoading = false;
      });
    }
  }

  Future<void> removeFavorite(
      Map<String, dynamic> favorite,
      ) async {
    final activity = favorite['activity'];

    if (activity is! Map || activity['id'] == null) {
      showMessage(
        tr(
          'Activité introuvable.',
          'Activity not found.',
          'لم يتم العثور على النشاط.',
        ),
      );
      return;
    }

    final activityId = activity['id'];

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            tr(
              'Supprimer des favoris',
              'Remove from favorites',
              'حذف من المفضلة',
            ),
          ),
          content: Text(
            tr(
              'Voulez-vous supprimer cette activité de vos favoris ?',
              'Do you want to remove this activity from your favorites?',
              'هل تريد حذف هذا النشاط من المفضلة؟',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, false),
              child: Text(
                tr('Annuler', 'Cancel', 'إلغاء'),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
              ),
              onPressed: () =>
                  Navigator.pop(dialogContext, true),
              child: Text(
                tr('Supprimer', 'Remove', 'حذف'),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    final response = await ApiService.delete(
      'volunteer/favorites/$activityId',
    );

    if (!mounted) return;

    if (response['success'] == true) {
      showMessage(
        response['data']?['message'] ??
            tr(
              'Activité supprimée des favoris.',
              'Activity removed from favorites.',
              'تم حذف النشاط من المفضلة.',
            ),
      );

      await loadFavorites();
    } else {
      showMessage(
        response['message'] ??
            tr(
              'Impossible de supprimer ce favori.',
              'Unable to remove this favorite.',
              'تعذر حذف هذا النشاط من المفضلة.',
            ),
      );
    }
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String formatDate(dynamic value) {
    if (value == null) {
      return tr('Non précisée', 'Not specified', 'غير محدد');
    }

    try {
      final date = DateTime.parse(value.toString()).toLocal();

      final day = date.day.toString().padLeft(2, '0');
      final month = date.month.toString().padLeft(2, '0');

      return '$day/$month/${date.year}';
    } catch (_) {
      return value.toString();
    }
  }

  Widget buildFavoriteCard(dynamic item) {
    if (item is! Map) return const SizedBox.shrink();

    final favorite = Map<String, dynamic>.from(item);

    final activity = favorite['activity'] is Map
        ? Map<String, dynamic>.from(favorite['activity'])
        : <String, dynamic>{};

    final title = activity['titre'] ??
        tr(
          'Activité sans titre',
          'Untitled activity',
          'نشاط بدون عنوان',
        );

    final description = activity['description'] ??
        tr(
          'Aucune description disponible.',
          'No description available.',
          'لا يوجد وصف متاح.',
        );

    final address = activity['adresse'] ??
        tr(
          'Adresse non précisée',
          'Address not specified',
          'العنوان غير محدد',
        );

    final startDate = activity['date_debut'];
    final endDate = activity['date_fin'];

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: AppColors.card,
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.volunteer_activism,
                    color: AppColors.primary,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title.toString(),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkGreen,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: tr(
                    'Supprimer des favoris',
                    'Remove from favorites',
                    'حذف من المفضلة',
                  ),
                  onPressed: () => removeFavorite(favorite),
                  icon: const Icon(
                    Icons.favorite,
                    color: AppColors.error,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              description.toString(),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.secondaryText,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 14),
            const Divider(),
            const SizedBox(height: 8),
            _infoRow(
              icon: Icons.calendar_today,
              text:
              '${tr('Début', 'Start', 'البداية')} : ${formatDate(startDate)}',
            ),
            const SizedBox(height: 8),
            _infoRow(
              icon: Icons.event,
              text:
              '${tr('Fin', 'End', 'النهاية')} : ${formatDate(endDate)}',
            ),
            const SizedBox(height: 8),
            _infoRow(
              icon: Icons.location_on_outlined,
              text: address.toString(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow({
    required IconData icon,
    required String text,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: 17,
          color: AppColors.primary,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.secondaryText,
            ),
          ),
        ),
      ],
    );
  }

  Widget buildEmptyState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 130),
        const Icon(
          Icons.favorite_border,
          size: 70,
          color: AppColors.secondaryText,
        ),
        const SizedBox(height: 18),
        Center(
          child: Text(
            tr(
              'Vous n’avez pas encore de favoris.',
              'You do not have any favorites yet.',
              'ليست لديك أنشطة في المفضلة بعد.',
            ),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              color: AppColors.secondaryText,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(
            tr(
              'Ajoutez vos activités préférées ici.',
              'Add your favorite activities here.',
              'أضف أنشطتك المفضلة هنا.',
            ),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.secondaryText,
            ),
          ),
        ),
      ],
    );
  }

  Widget buildErrorState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 130),
        const Icon(
          Icons.cloud_off,
          size: 55,
          color: AppColors.secondaryText,
        ),
        const SizedBox(height: 16),
        Center(
          child: Text(
            errorMessage ??
                tr(
                  'Une erreur est survenue.',
                  'An error occurred.',
                  'حدث خطأ.',
                ),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: ElevatedButton.icon(
            onPressed: loadFavorites,
            icon: const Icon(Icons.refresh),
            label: Text(
              tr('Réessayer', 'Try again', 'إعادة المحاولة'),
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
          fontFamily: widget.selectedLanguage == 'العربية' ? 'Cairo' : 'Inter',
        ),
        primaryTextTheme: Theme.of(context).primaryTextTheme.apply(
          fontFamily: widget.selectedLanguage == 'العربية' ? 'Cairo' : 'Inter',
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
            : RefreshIndicator(
          onRefresh: loadFavorites,
          color: AppColors.primary,
          child: errorMessage != null
              ? buildErrorState()
              : favorites.isEmpty
              ? buildEmptyState()
              : ListView(
            physics:
            const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      tr(
                        'Mes favoris',
                        'My favorites',
                        'مفضلتي',
                      ),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkGreen,
                      ),
                    ),
                  ),
                  Text(
                    '${favorites.length} ${tr('activité(s)', 'activity(ies)', 'نشاط')}',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ...favorites.map(buildFavoriteCard),
            ],
          ),
        ),
      ),
    ),
    );
  }
}
