
import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../../theme/app_colors.dart';

const Color _green = Color(0xFF168653);
const Color _darkGreen = Color(0xFF0F5C37);
const Color _lightGreen = Color(0xFFE8F4EC);
const Color _background = Color(0xFFF7F8F4);
const Color _grey = Color(0xFF6B7280);

// إشعار لتحديث المفضلة من صفحة تفاصيل النشاط.
final ValueNotifier<int> favoritesRefreshNotifier = ValueNotifier<int>(0);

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

class _VolunteerFavoritesScreenState extends State<VolunteerFavoritesScreen> {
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
    favoritesRefreshNotifier.addListener(_onFavoritesChanged);
    loadFavorites();
  }

  @override
  void dispose() {
    favoritesRefreshNotifier.removeListener(_onFavoritesChanged);
    super.dispose();
  }

  void _onFavoritesChanged() {
    if (mounted) loadFavorites();
  }

  List<dynamic> _extractFavorites(dynamic response) {
    dynamic current = response;

    // بعض الاستجابات كتكون داخل data.
    if (current is Map && current['data'] != null) {
      current = current['data'];
    }

    // شكل: data.favorites.data
    if (current is Map && current['favorites'] != null) {
      current = current['favorites'];
    }

    // Pagination: {data: [...]}
    if (current is Map && current['data'] is List) {
      return current['data'];
    }

    // List مباشرة.
    if (current is List) return current;

    return [];
  }

  Future<void> loadFavorites() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await ApiService.get('volunteer/favorites');

      if (!mounted) return;

      if (response['success'] == true) {
        final result = _extractFavorites(response);

        setState(() {
          favorites = result;
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = response['message']?.toString() ??
              tr(
                'Impossible de charger les favoris.',
                'Unable to load favorites.',
                'تعذر تحميل المفضلة.',
              );
          isLoading = false;
        });
      }
    } catch (_) {
      if (!mounted) return;

      setState(() {
        errorMessage = tr(
          'Impossible de contacter le serveur.',
          'Unable to contact the server.',
          'تعذر الاتصال بالخادم.',
        );
        isLoading = false;
      });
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

  Map<String, dynamic> _activityFromFavorite(dynamic favorite) {
    if (favorite is! Map) return {};

    final activity = favorite['activity'];

    if (activity is Map) {
      return Map<String, dynamic>.from(activity);
    }

    // دعم الحالات اللي كتكون فيها بيانات النشاط مباشرة.
    return Map<String, dynamic>.from(favorite);
  }

  Future<void> removeFavorite(Map<String, dynamic> favorite) async {
    final activity = _activityFromFavorite(favorite);
    final activityId = activity['id'] ?? favorite['activity_id'];

    if (activityId == null) {
      showMessage(tr(
        'Activité introuvable.',
        'Activity not found.',
        'لم يتم العثور على النشاط.',
      ));
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: Text(
          tr(
            'Supprimer des favoris',
            'Remove from favorites',
            'حذف من المفضلة',
          ),
          style: const TextStyle(
            color: _darkGreen,
            fontWeight: FontWeight.bold,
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
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(tr('Annuler', 'Cancel', 'إلغاء')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(tr('Supprimer', 'Remove', 'حذف')),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      final response = await ApiService.delete(
        'volunteer/favorites/$activityId',
      );

      if (!mounted) return;

      if (response['success'] == true) {
        showMessage(tr(
          'Activité supprimée des favoris.',
          'Activity removed from favorites.',
          'تم حذف النشاط من المفضلة.',
        ));

        await loadFavorites();
      } else {
        showMessage(
          response['message']?.toString() ??
              tr(
                'Impossible de supprimer ce favori.',
                'Unable to remove this favorite.',
                'تعذر حذف هذا النشاط من المفضلة.',
              ),
        );
      }
    } catch (_) {
      showMessage(tr(
        'Une erreur est survenue.',
        'An error occurred.',
        'حدث خطأ.',
      ));
    }
  }

  String localized(dynamic activity, String field) {
    if (activity is! Map) return '';

    String? value;

    if (isArabic) {
      value = activity['${field}_ar']?.toString();
    } else if (isEnglish) {
      value = activity['${field}_en']?.toString();
    } else {
      value = activity['${field}_fr']?.toString();
    }

    value ??= activity[field]?.toString();
    value ??= activity['${field}_fr']?.toString();
    value ??= activity['${field}_en']?.toString();
    value ??= activity['${field}_ar']?.toString();

    return value ?? '';
  }

  String formatDate(dynamic value) {
    if (value == null) {
      return tr('Non précisée', 'Not specified', 'غير محدد');
    }

    try {
      final date = DateTime.parse(value.toString()).toLocal();
      return '${date.day.toString().padLeft(2, '0')}/'
          '${date.month.toString().padLeft(2, '0')}/${date.year}';
    } catch (_) {
      return value.toString();
    }
  }

  Widget header() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.of(context).padding.top + 8,
        20,
        27,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0F5C37),
            Color(0xFF1B7F4D),
          ],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr('Mes favoris', 'My Favorites', 'مفضلتي'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  tr(
                    'Retrouvez les activités qui vous intéressent.',
                    'Find the activities you are interested in.',
                    'اعثر على الأنشطة التي تهمك.',
                  ),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(25),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.favorite_rounded,
              color: Colors.white,
              size: 25,
            ),
          ),
        ],
      ),
    );
  }

  Widget sectionTitle() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Expanded(
            child: Text(
              tr(
                'Vos activités enregistrées',
                'Your saved activities',
                'الأنشطة المحفوظة',
              ),
              style: const TextStyle(
                color: _darkGreen,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: _lightGreen,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${favorites.length} ${tr('activité(s)', 'saved', 'نشاط')}',
              style: const TextStyle(
                color: _darkGreen,
                fontWeight: FontWeight.bold,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget favoriteCard(dynamic item) {
    if (item is! Map) return const SizedBox.shrink();

    final favorite = Map<String, dynamic>.from(item);
    final activity = _activityFromFavorite(favorite);

    final title = localized(activity, 'titre').isNotEmpty
        ? localized(activity, 'titre')
        : tr('Activité sans titre', 'Untitled activity', 'نشاط بدون عنوان');

    final description = localized(activity, 'description').isNotEmpty
        ? localized(activity, 'description')
        : tr(
            'Aucune description disponible.',
            'No description available.',
            'لا يوجد وصف متاح.',
          );

    final address = activity['adresse']?.toString() ??
        tr('Adresse non précisée', 'Address not specified', 'العنوان غير محدد');

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: const Color(0xFFEFF2EF)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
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
                    color: _lightGreen,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.volunteer_activism_outlined,
                    color: _green,
                    size: 25,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _darkGreen,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => removeFavorite(favorite),
                  tooltip: tr(
                    'Supprimer des favoris',
                    'Remove favorite',
                    'حذف من المفضلة',
                  ),
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xFFFFEEEE),
                  ),
                  icon: const Icon(
                    Icons.favorite_rounded,
                    color: Color(0xFFE05252),
                    size: 20,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 13),
            Text(
              description,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: _grey,
                fontSize: 13,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 15),
            const Divider(color: Color(0xFFEEF1EE)),
            const SizedBox(height: 10),
            _infoRow(
              Icons.calendar_today_outlined,
              '${tr('Début', 'Start', 'البداية')} : ${formatDate(activity['date_debut'])}',
            ),
            const SizedBox(height: 11),
            _infoRow(
              Icons.event_outlined,
              '${tr('Fin', 'End', 'النهاية')} : ${formatDate(activity['date_fin'])}',
            ),
            const SizedBox(height: 11),
            _infoRow(Icons.location_on_outlined, address),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Container(
          width: 31,
          height: 31,
          decoration: const BoxDecoration(
            color: _lightGreen,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: _green, size: 16),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: _grey,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget emptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 65, horizontal: 20),
      child: Column(
        children: [
          Container(
            width: 95,
            height: 95,
            decoration: const BoxDecoration(
              color: _lightGreen,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.favorite_border_rounded,
              color: _green,
              size: 43,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            tr(
              'Aucun favori pour le moment',
              'No favorites yet',
              'لا توجد مفضلات حاليا',
            ),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: _darkGreen,
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            tr(
              'Ajoutez vos activités préférées pour les retrouver facilement ici.',
              'Add your favorite activities to find them easily here.',
              'أضف أنشطتك المفضلة لتجدها هنا بسهولة.',
            ),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: _grey,
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget errorState() {
    return Padding(
      padding: const EdgeInsets.all(25),
      child: Column(
        children: [
          const SizedBox(height: 45),
          const Icon(Icons.cloud_off_outlined, size: 55, color: _grey),
          const SizedBox(height: 15),
          Text(
            errorMessage ??
                tr(
                  'Une erreur est survenue.',
                  'An error occurred.',
                  'حدث خطأ.',
                ),
            textAlign: TextAlign.center,
            style: const TextStyle(color: _grey),
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: loadFavorites,
            icon: const Icon(Icons.refresh),
            label: Text(tr('Réessayer', 'Retry', 'إعادة المحاولة')),
            style: ElevatedButton.styleFrom(
              backgroundColor: _green,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        textTheme: Theme.of(context).textTheme.apply(
          fontFamily: isArabic ? 'Cairo' : 'Inter',
        ),
        primaryTextTheme: Theme.of(context).primaryTextTheme.apply(
          fontFamily: isArabic ? 'Cairo' : 'Inter',
        ),
      ),
      child: Directionality(
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: Scaffold(
          backgroundColor: _background,
          body: isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: _green),
                )
              : RefreshIndicator(
                  onRefresh: loadFavorites,
                  color: _green,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    children: [
                      header(),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 22, 18, 25),
                        child: errorMessage != null
                            ? errorState()
                            : favorites.isEmpty
                                ? emptyState()
                                : Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      sectionTitle(),
                                      ...favorites.map(favoriteCard),
                                    ],
                                  ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
