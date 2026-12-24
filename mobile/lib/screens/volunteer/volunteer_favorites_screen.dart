
import 'package:flutter/material.dart';

import '../../models/favorite_model.dart';
import '../../services/api_service.dart';
import '../../widgets/common/confirmation_dialog.dart';
import '../../widgets/common/custom_card.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/common/empty_state_widget.dart';
import '../../widgets/common/loading_widget.dart';
import 'volunteer_activity_details_screen.dart';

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
  List<FavoriteModel> favorites = [];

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

    if (current is Map && current['data'] != null) {
      current = current['data'];
    }

    if (current is Map && current['favorites'] != null) {
      current = current['favorites'];
    }

    if (current is Map && current['data'] is List) {
      return current['data'];
    }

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
          favorites = result
              .whereType<Map>()
              .map(
                (favorite) =>
                    FavoriteModel.fromJson(Map<String, dynamic>.from(favorite)),
              )
              .toList();
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage =
              response['message']?.toString() ??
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
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  // فتح تفاصيل النشاط انطلاقاً من المفضلة.
  void openActivityDetails(FavoriteModel favorite) {
    final activityId = favorite.activity?.id ?? favorite.activityId;

    if (activityId == null) {
      showMessage(
        tr(
          'Activité introuvable.',
          'Activity not found.',
          'لم يتم العثور على النشاط.',
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VolunteerActivityDetailsScreen(
          activityId: activityId.toString(),
          selectedLanguage: widget.selectedLanguage,
        ),
      ),
    );
  }

  Future<void> removeFavorite(FavoriteModel favorite) async {
    final activityId = favorite.activity?.id ?? favorite.activityId;

    if (activityId == null) {
      showMessage(
        tr(
          'Activité introuvable.',
          'Activity not found.',
          'لم يتم العثور على النشاط.',
        ),
      );
      return;
    }

    final confirmed = await ConfirmationDialog.show(
      context: context,
      title: tr(
        'Supprimer des favoris',
        'Remove from favorites',
        'حذف من المفضلة',
      ),
      message: tr(
        'Voulez-vous supprimer cette activité de vos favoris ?',
        'Do you want to remove this activity from your favorites?',
        'هل تريد حذف هذا النشاط من المفضلة؟',
      ),
      confirmText: tr('Supprimer', 'Remove', 'حذف'),
      cancelText: tr('Annuler', 'Cancel', 'إلغاء'),
      isDestructive: true,
      icon: Icons.favorite_border,
    );

    if (confirmed != true || !mounted) return;

    try {
      final response = await ApiService.delete(
        'volunteer/favorites/$activityId',
      );

      if (!mounted) return;

      if (response['success'] == true) {
        showMessage(
          tr(
            'Activité supprimée des favoris.',
            'Activity removed from favorites.',
            'تم حذف النشاط من المفضلة.',
          ),
        );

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
      showMessage(
        tr('Une erreur est survenue.', 'An error occurred.', 'حدث خطأ.'),
      );
    }
  }

  String formatDate(DateTime? value) {
    if (value == null) {
      return tr('Non précisée', 'Not specified', 'غير محدد');
    }

    final date = value.toLocal();
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/${date.year}';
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
          colors: [Color(0xFF0F5C37), Color(0xFF1B7F4D)],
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
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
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
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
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

  Widget favoriteCard(FavoriteModel favorite) {
    final activity = favorite.activity;
    final localizedTitle =
        activity?.localizedTitle(widget.selectedLanguage) ?? '';
    final localizedDescription =
        activity?.localizedDescription(widget.selectedLanguage) ?? '';

    final title = localizedTitle.isNotEmpty
        ? localizedTitle
        : tr('Activité sans titre', 'Untitled activity', 'نشاط بدون عنوان');

    final description = localizedDescription.isNotEmpty
        ? localizedDescription
        : tr(
            'Aucune description disponible.',
            'No description available.',
            'لا يوجد وصف متاح.',
          );

    final address =
        activity?.adresse ??
        tr('Adresse non précisée', 'Address not specified', 'العنوان غير محدد');

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => openActivityDetails(favorite),
      child: CustomCard(
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.only(bottom: 15),
        borderRadius: 19,
        showBorder: true,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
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
              style: const TextStyle(color: _grey, fontSize: 13, height: 1.5),
            ),
            const SizedBox(height: 15),
            const Divider(color: Color(0xFFEEF1EE)),
            const SizedBox(height: 10),
            _infoRow(
              Icons.calendar_today_outlined,
              '${tr('Début', 'Start', 'البداية')} : ${formatDate(activity?.dateDebut)}',
            ),
            const SizedBox(height: 11),
            _infoRow(
              Icons.event_outlined,
              '${tr('Fin', 'End', 'النهاية')} : ${formatDate(activity?.dateFin)}',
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
    return EmptyStateWidget(
      title: tr(
        'Aucun favori pour le moment',
        'No favorites yet',
        'لا توجد مفضلات حاليا',
      ),
      message: tr(
        'Ajoutez vos activités préférées pour les retrouver facilement ici.',
        'Add your favorite activities to find them easily here.',
        'أضف أنشطتك المفضلة لتجدها هنا بسهولة.',
      ),
      icon: Icons.favorite_border_rounded,
    );
  }

  Widget errorState() {
    return Padding(
      padding: const EdgeInsets.all(25),
      child: AppErrorWidget(
        message:
            errorMessage ??
            tr('Une erreur est survenue.', 'An error occurred.', 'حدث خطأ.'),
        retryText: tr('Réessayer', 'Retry', 'إعادة المحاولة'),
        onRetry: loadFavorites,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        textTheme: Theme.of(context).textTheme
            .apply(fontFamily: isArabic ? 'Cairo' : 'Inter'),
        primaryTextTheme: Theme.of(context).primaryTextTheme
            .apply(fontFamily: isArabic ? 'Cairo' : 'Inter'),
      ),
      child: Directionality(
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: Scaffold(
          backgroundColor: _background,
          body: isLoading
              ? LoadingWidget(
                  message: tr(
                    'Chargement des favoris...',
                    'Loading favorites...',
                    'جاري تحميل المفضلة...',
                  ),
                  fullScreen: true,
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
