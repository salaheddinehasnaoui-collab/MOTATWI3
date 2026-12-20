
import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../../theme/app_colors.dart';

class AdminActivitiesScreen extends StatefulWidget {
  final String selectedLanguage;

  const AdminActivitiesScreen({
    super.key,
    this.selectedLanguage = 'Français',
  });

  @override
  State<AdminActivitiesScreen> createState() =>
      _AdminActivitiesScreenState();
}

class _AdminActivitiesScreenState extends State<AdminActivitiesScreen> {
  String selectedFilter = 'all';

  List<Map<String, dynamic>> activities = [];

  bool isLoading = true;
  bool isLoadingMore = false;
  bool hasError = false;

  int currentPage = 1;
  int lastPage = 1;
  int totalActivities = 0;

  bool get isArabic => widget.selectedLanguage == 'العربية';
  bool get isEnglish => widget.selectedLanguage == 'English';

  String tr(String fr, String en, String ar) {
    if (isArabic) return ar;
    if (isEnglish) return en;
    return fr;
  }

  Map<String, dynamic> asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return {};
  }

  List<dynamic> asList(dynamic value) {
    if (value is List) return value;
    return [];
  }

  String? getActivityImageUrl(Map<String, dynamic> activity) {
    final raw = (
      activity['image_url'] ?? activity['image']
    )?.toString().trim();

    if (raw == null || raw.isEmpty) return null;

    final uri = Uri.tryParse(raw);

    if (uri == null ||
        !uri.hasScheme ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      return null;
    }

    return raw;
  }

  Widget _imagePlaceholder({double height = 190}) {
    return Container(
      width: double.infinity,
      height: height,
      color: AppColors.primary.withValues(alpha: 0.08),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.volunteer_activism_outlined,
            size: 48,
            color: AppColors.primary.withValues(alpha: 0.65),
          ),
          const SizedBox(height: 8),
          Text(
            tr(
              'Image non disponible',
              'Image not available',
              'الصورة غير متوفرة',
            ),
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _activityImage(
    Map<String, dynamic> activity, {
    double height = 190,
  }) {
    final imageUrl = getActivityImageUrl(activity);

    if (imageUrl == null) {
      return _imagePlaceholder(height: height);
    }

    return Image.network(
      imageUrl,
      width: double.infinity,
      height: height,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;

        return Container(
          height: height,
          width: double.infinity,
          color: AppColors.primary.withValues(alpha: 0.06),
          child: const Center(
            child: CircularProgressIndicator(
              color: AppColors.primary,
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return _imagePlaceholder(height: height);
      },
    );
  }

  String statusLabel(dynamic status) {
    switch (status?.toString()) {
      case 'published':
        return tr('Publiée', 'Published', 'منشورة');
      case 'draft':
        return tr('Brouillon', 'Draft', 'مسودة');
      case 'full':
        return tr('Complète', 'Full', 'مكتملة العدد');
      case 'completed':
        return tr('Terminée', 'Completed', 'منتهية');
      case 'cancelled':
        return tr('Annulée', 'Cancelled', 'ملغاة');
      default:
        return tr('Non défini', 'Undefined', 'غير محدد');
    }
  }

  Color getStatusColor(dynamic status) {
    switch (status?.toString()) {
      case 'published':
        return AppColors.primary;
      case 'completed':
        return Colors.blue;
      case 'cancelled':
        return AppColors.error;
      case 'full':
        return Colors.deepOrange;
      default:
        return AppColors.accent;
    }
  }

  String formatDate(dynamic value) {
    if (value == null || value.toString().isEmpty) {
      return tr('Non renseignée', 'Not specified', 'غير محدد');
    }

    final date = DateTime.tryParse(value.toString());
    if (date == null) return value.toString();

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  String getActivityTitle(Map<String, dynamic> activity) {
    return activity['titre']?.toString() ??
        activity['title']?.toString() ??
        tr('Activité sans titre', 'Untitled activity', 'نشاط بدون عنوان');
  }

  String getAssociationName(Map<String, dynamic> activity) {
    final association = asMap(activity['association']);

    return association['nom']?.toString() ??
        tr(
          'Association non renseignée',
          'Association not specified',
          'الجمعية غير محددة',
        );
  }

  String getCityName(Map<String, dynamic> activity) {
    final city = asMap(activity['city']);

    final key = isArabic
        ? 'nom_ar'
        : isEnglish
            ? 'nom_en'
            : 'nom_fr';

    return city[key]?.toString() ??
        city['nom_fr']?.toString() ??
        tr('Ville non renseignée', 'City not specified', 'المدينة غير محددة');
  }

  String getCategoryName(Map<String, dynamic> activity) {
    final category = asMap(activity['category']);

    final key = isArabic
        ? 'nom_ar'
        : isEnglish
            ? 'nom_en'
            : 'nom_fr';

    return category[key]?.toString() ??
        category['nom_fr']?.toString() ??
        tr(
          'Catégorie non renseignée',
          'Category not specified',
          'الفئة غير محددة',
        );
  }

  String getActivityDate(Map<String, dynamic> activity) {
    return formatDate(activity['date_debut']);
  }

  bool isTerminalActivity(Map<String, dynamic> activity) {
    final status = activity['statut']?.toString();
    return status == 'completed' || status == 'cancelled';
  }

  @override
  void initState() {
    super.initState();
    loadActivities();
  }

  Future<void> loadActivities({bool nextPage = false}) async {
    if (!mounted) return;

    if (nextPage) {
      if (isLoadingMore || currentPage >= lastPage) return;

      setState(() => isLoadingMore = true);
    } else {
      setState(() {
        isLoading = true;
        hasError = false;
        currentPage = 1;
        lastPage = 1;
        activities = [];
      });
    }

    try {
      final page = nextPage ? currentPage + 1 : 1;

      final response = await ApiService.get(
        'admin/activities?page=$page',
      );

      if (!mounted) return;

      if (response['success'] == true) {
        final data = asMap(response['data']);
        final paginator = asMap(data['activities']);
        final list = asList(paginator['data']);

        final newActivities =
            list.map((item) => asMap(item)).toList();

        setState(() {
          if (nextPage) {
            activities.addAll(newActivities);
          } else {
            activities = newActivities;
          }

          currentPage = int.tryParse(
                paginator['current_page']?.toString() ?? '',
              ) ??
              page;

          lastPage = int.tryParse(
                paginator['last_page']?.toString() ?? '',
              ) ??
              currentPage;

          totalActivities = int.tryParse(
                paginator['total']?.toString() ?? '',
              ) ??
              activities.length;

          isLoading = false;
          isLoadingMore = false;
        });
      } else {
        setState(() {
          hasError = true;
          isLoading = false;
          isLoadingMore = false;
        });

        showMessage(
          response['message']?.toString() ??
              tr(
                'Impossible de récupérer les activités.',
                'Unable to load activities.',
                'تعذر تحميل الأنشطة.',
              ),
          error: true,
        );
      }
    } catch (_) {
      if (!mounted) return;

      setState(() {
        hasError = true;
        isLoading = false;
        isLoadingMore = false;
      });
    }
  }

  List<Map<String, dynamic>> get filteredActivities {
    if (selectedFilter == 'all') return activities;

    return activities.where((activity) {
      return activity['statut']?.toString() == selectedFilter;
    }).toList();
  }

  String countStatus(String status) {
    return activities
        .where((activity) => activity['statut']?.toString() == status)
        .length
        .toString();
  }

  void showMessage(String message, {bool error = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? AppColors.error : AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Future<void> confirmStatusChange(
    Map<String, dynamic> activity,
    String newStatus,
  ) async {
    if (isTerminalActivity(activity)) {
      showMessage(
        tr(
          'Cette activité est terminée ou annulée. Son statut ne peut plus être modifié ici.',
          'This activity is completed or cancelled. Its status cannot be changed here.',
          'هذا النشاط منتهٍ أو ملغى، ولا يمكن تغيير حالته من هنا.',
        ),
        error: true,
      );
      return;
    }

    final title = getActivityTitle(activity);
    final newLabel = statusLabel(newStatus);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: Text(
            tr('Modifier le statut', 'Change status', 'تغيير الحالة'),
            style: const TextStyle(
              color: AppColors.darkGreen,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            tr(
              'Voulez-vous changer le statut de "$title" en "$newLabel" ?',
              'Do you want to change the status of "$title" to "$newLabel"?',
              'هل تريد تغيير حالة "$title" إلى "$newLabel"؟',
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
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(tr('Confirmer', 'Confirm', 'تأكيد')),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    await changeStatus(activity, newStatus);
  }

  Future<void> changeStatus(
    Map<String, dynamic> activity,
    String newStatus,
  ) async {
    if (isTerminalActivity(activity)) return;

    final id = activity['id'];
    if (id == null) return;

    try {
      final response = await ApiService.put(
        'admin/activities/$id/status',
        {'statut': newStatus},
      );

      if (!mounted) return;

      if (response['success'] == true) {
        final data = asMap(response['data']);
        final updatedActivity = asMap(data['activity']);

        setState(() {
          final index = activities.indexWhere(
            (item) => item['id'].toString() == id.toString(),
          );

          if (index != -1) {
            activities[index]['statut'] =
                updatedActivity['statut'] ?? newStatus;
          }
        });

        showMessage(
          data['message']?.toString() ??
              tr(
                'Statut modifié : ${statusLabel(newStatus)}',
                'Status updated: ${statusLabel(newStatus)}',
                'تم تحديث الحالة: ${statusLabel(newStatus)}',
              ),
        );
      } else {
        showMessage(
          response['message']?.toString() ??
              tr(
                'Impossible de modifier le statut.',
                'Unable to change status.',
                'تعذر تغيير الحالة.',
              ),
          error: true,
        );
      }
    } catch (_) {
      if (!mounted) return;

      showMessage(
        tr(
          'Une erreur est survenue lors de la modification.',
          'An error occurred while updating.',
          'حدث خطأ أثناء تحديث الحالة.',
        ),
        error: true,
      );
    }
  }

  Future<void> showDetails(Map<String, dynamic> activity) async {
    final id = activity['id'];
    if (id == null) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
    );

    try {
      final response = await ApiService.get('admin/activities/$id');

      if (!mounted) return;

      Navigator.of(context, rootNavigator: true).pop();

      if (response['success'] == true) {
        final data = asMap(response['data']);
        final details = asMap(data['activity']);

        showDetailsDialog(details.isNotEmpty ? details : activity);
      } else {
        showMessage(
          response['message']?.toString() ??
              tr(
                'Impossible de récupérer les détails.',
                'Unable to load details.',
                'تعذر تحميل التفاصيل.',
              ),
          error: true,
        );
      }
    } catch (_) {
      if (!mounted) return;

      Navigator.of(context, rootNavigator: true).pop();

      showMessage(
        tr(
          'Erreur lors du chargement des détails.',
          'Error loading details.',
          'حدث خطأ أثناء تحميل التفاصيل.',
        ),
        error: true,
      );
    }
  }

  void showDetailsDialog(Map<String, dynamic> activity) {
    final association = asMap(activity['association']);
    final applications = asList(activity['applications']);
    final places = activity['nombre_places']?.toString() ?? '-';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: AppColors.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 24,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  children: [
                    SizedBox(
                      height: 175,
                      width: double.infinity,
                      child: _activityImage(activity, height: 175),
                    ),
                    Positioned(
                      top: 10,
                      left: 10,
                      child: IconButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        icon: const Icon(
                          Icons.close,
                          color: Colors.white,
                        ),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.black.withValues(
                            alpha: 0.4,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(19),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          getActivityTitle(activity),
                          style: const TextStyle(
                            color: AppColors.darkGreen,
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _detail(
                          Icons.business_outlined,
                          association['nom']?.toString() ??
                              tr(
                                'Association non renseignée',
                                'Association not specified',
                                'الجمعية غير محددة',
                              ),
                        ),
                        _detail(
                          Icons.category_outlined,
                          getCategoryName(activity),
                        ),
                        _detail(
                          Icons.location_on_outlined,
                          getCityName(activity),
                        ),
                        _detail(
                          Icons.calendar_today_outlined,
                          '${tr('Début', 'Start', 'البداية')} : ${formatDate(activity['date_debut'])}',
                        ),
                        _detail(
                          Icons.event_outlined,
                          '${tr('Fin', 'End', 'النهاية')} : ${formatDate(activity['date_fin'])}',
                        ),
                        _detail(
                          Icons.people_outline,
                          '$places ${tr('places', 'places', 'مقعد')}',
                        ),
                        _detail(
                          Icons.info_outline,
                          statusLabel(activity['statut']),
                          color: getStatusColor(activity['statut']),
                        ),
                        if (applications.isNotEmpty)
                          _detail(
                            Icons.assignment_outlined,
                            '${applications.length} ${tr('candidatures chargées', 'applications loaded', 'ترشيح محمّل')}',
                          ),
                        const SizedBox(height: 8),
                        Text(
                          tr('Adresse', 'Address', 'العنوان'),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkGreen,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          activity['adresse']?.toString() ??
                              tr(
                                'Non renseignée',
                                'Not specified',
                                'غير محدد',
                              ),
                          style: const TextStyle(
                            color: AppColors.secondaryText,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          tr('Description', 'Description', 'الوصف'),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkGreen,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          activity['description']?.toString() ??
                              tr(
                                'Aucune description.',
                                'No description.',
                                'لا يوجد وصف.',
                              ),
                          style: const TextStyle(
                            color: AppColors.secondaryText,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(19, 0, 19, 17),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(tr('Fermer', 'Close', 'إغلاق')),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _detail(
    IconData icon,
    String value, {
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: color ?? AppColors.primary,
            size: 18,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              value,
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

  @override
  Widget build(BuildContext context) {
    final filtered = filteredActivities;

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
          backgroundColor: AppColors.background,
          body: isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primary,
                  ),
                )
              : hasError && activities.isEmpty
                  ? _buildError()
                  : _buildContent(filtered),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 52, 20, 24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0F5C37),
            Color(0xFF1B7F4D),
          ],
        ),
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(25),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.event_note_outlined,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr(
                    'Gestion des activités',
                    'Activity management',
                    'إدارة الأنشطة',
                  ),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  tr(
                    'Consultez et gérez toutes les activités',
                    'View and manage all activities',
                    'اطلع على جميع الأنشطة وقم بإدارتها',
                  ),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: isLoading ? null : () => loadActivities(),
            tooltip: tr('Actualiser', 'Refresh', 'تحديث'),
            icon: const Icon(
              Icons.refresh,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Column(
      children: [
        _buildHeader(),
        Expanded(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.09),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.error_outline,
                      color: AppColors.error,
                      size: 42,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    tr(
                      'Impossible de charger les activités.',
                      'Unable to load activities.',
                      'تعذر تحميل الأنشطة.',
                    ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.darkGreen,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => loadActivities(),
                    icon: const Icon(Icons.refresh),
                    label: Text(
                      tr('Réessayer', 'Retry', 'إعادة المحاولة'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContent(List<Map<String, dynamic>> filtered) {
    return Column(
      children: [
        _buildHeader(),
        Expanded(
          child: RefreshIndicator(
            onRefresh: loadActivities,
            color: AppColors.primary,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _statCard(
                                tr('Total', 'Total', 'المجموع'),
                                totalActivities.toString(),
                                Icons.event_note_outlined,
                              ),
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: _statCard(
                                tr('Publiées', 'Published', 'منشورة'),
                                countStatus('published'),
                                Icons.check_circle_outline,
                              ),
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: _statCard(
                                tr('Terminées', 'Completed', 'منتهية'),
                                countStatus('completed'),
                                Icons.done_all,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 21),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                tr(
                                  'Liste des activités',
                                  'Activities list',
                                  'قائمة الأنشطة',
                                ),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.darkGreen,
                                ),
                              ),
                            ),
                            Text(
                              '${filtered.length} ${tr('résultats', 'results', 'نتيجة')}',
                              style: const TextStyle(
                                color: AppColors.secondaryText,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 43,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: [
                        _filterChip('all', tr('Toutes', 'All', 'الكل')),
                        _filterChip(
                          'published',
                          tr('Publiées', 'Published', 'منشورة'),
                        ),
                        _filterChip(
                          'draft',
                          tr('Brouillons', 'Drafts', 'مسودات'),
                        ),
                        _filterChip(
                          'full',
                          tr('Complètes', 'Full', 'مكتملة العدد'),
                        ),
                        _filterChip(
                          'completed',
                          tr('Terminées', 'Completed', 'منتهية'),
                        ),
                        _filterChip(
                          'cancelled',
                          tr('Annulées', 'Cancelled', 'ملغاة'),
                        ),
                      ],
                    ),
                  ),
                ),
                if (filtered.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(25),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.event_busy_outlined,
                              size: 52,
                              color: AppColors.secondaryText.withValues(
                                alpha: 0.55,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              tr(
                                'Aucune activité trouvée.',
                                'No activities found.',
                                'لم يتم العثور على أنشطة.',
                              ),
                              style: const TextStyle(
                                color: AppColors.secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 15, 16, 10),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          if (index == filtered.length) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 16,
                              ),
                              child: Center(
                                child: isLoadingMore
                                    ? const CircularProgressIndicator(
                                        color: AppColors.primary,
                                      )
                                    : OutlinedButton.icon(
                                        onPressed: () {
                                          loadActivities(nextPage: true);
                                        },
                                        icon: const Icon(
                                          Icons.expand_more,
                                        ),
                                        label: Text(
                                          tr(
                                            'Charger plus',
                                            'Load more',
                                            'تحميل المزيد',
                                          ),
                                        ),
                                      ),
                              ),
                            );
                          }

                          return _activityCard(filtered[index]);
                        },
                        childCount: filtered.length +
                            (currentPage < lastPage ? 1 : 0),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _statCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 7,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.primary, size: 21),
          const SizedBox(height: 7),
          Text(
            value,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: AppColors.darkGreen,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10,
              color: AppColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String value, String label) {
    final selected = selectedFilter == value;

    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        selectedColor: AppColors.primary,
        backgroundColor: Colors.white,
        side: BorderSide(
          color: selected
              ? AppColors.primary
              : Colors.grey.shade200,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        labelStyle: TextStyle(
          color: selected ? Colors.white : AppColors.darkGreen,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
        onSelected: (_) {
          setState(() => selectedFilter = value);
        },
      ),
    );
  }

  Widget _activityCard(Map<String, dynamic> activity) {
    final status = activity['statut'];
    final statusColor = getStatusColor(status);
    final isTerminal = isTerminalActivity(activity);

    return Container(
      margin: const EdgeInsets.only(bottom: 17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(19),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              height: 185,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _activityImage(activity, height: 185),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                      child: Text(
                        statusLabel(status),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          getActivityTitle(activity),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkGreen,
                          ),
                        ),
                      ),
                      const SizedBox(width: 5),
                      PopupMenuButton<String>(
                        tooltip: tr('Options', 'Options', 'خيارات'),
                        icon: const Icon(
                          Icons.more_vert,
                          color: AppColors.secondaryText,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        onSelected: (value) {
                          if (value == 'details') {
                            showDetails(activity);
                          } else {
                            confirmStatusChange(activity, value);
                          }
                        },
                        itemBuilder: (_) => [
                          PopupMenuItem(
                            value: 'details',
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.visibility_outlined,
                                  size: 18,
                                ),
                                const SizedBox(width: 9),
                                Text(
                                  tr(
                                    'Voir les détails',
                                    'View details',
                                    'عرض التفاصيل',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (!isTerminal) ...[
                            PopupMenuItem(
                              value: 'published',
                              child: Text(
                                tr('Publier', 'Publish', 'نشر'),
                              ),
                            ),
                            PopupMenuItem(
                              value: 'draft',
                              child: Text(
                                tr(
                                  'Mettre en brouillon',
                                  'Set as draft',
                                  'تحويل إلى مسودة',
                                ),
                              ),
                            ),
                            PopupMenuItem(
                              value: 'full',
                              child: Text(
                                tr(
                                  'Marquer complète',
                                  'Mark as full',
                                  'وضع علامة مكتملة العدد',
                                ),
                              ),
                            ),
                            PopupMenuItem(
                              value: 'completed',
                              child: Text(
                                tr(
                                  'Marquer terminée',
                                  'Mark as completed',
                                  'وضع علامة منتهية',
                                ),
                              ),
                            ),
                            PopupMenuItem(
                              value: 'cancelled',
                              child: Text(
                                tr(
                                  'Annuler l’activité',
                                  'Cancel activity',
                                  'إلغاء النشاط',
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.business_outlined,
                        size: 15,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          getAssociationName(activity),
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.secondaryText,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 13),
                  Wrap(
                    spacing: 7,
                    runSpacing: 7,
                    children: [
                      _infoChip(
                        Icons.category_outlined,
                        getCategoryName(activity),
                      ),
                      _infoChip(
                        Icons.location_on_outlined,
                        getCityName(activity),
                      ),
                    ],
                  ),
                  const SizedBox(height: 13),
                  Divider(
                    height: 1,
                    color: Colors.grey.shade200,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        size: 16,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          getActivityDate(activity),
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.secondaryText,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.people_outline,
                        size: 16,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${activity['nombre_places'] ?? '-'} ${tr('places', 'places', 'مقعد')}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 43,
                    child: OutlinedButton.icon(
                      onPressed: () => showDetails(activity),
                      icon: const Icon(
                        Icons.visibility_outlined,
                        size: 17,
                      ),
                      label: Text(
                        tr(
                          'Consulter les détails',
                          'View details',
                          'عرض التفاصيل',
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: BorderSide(
                          color: AppColors.primary.withValues(alpha: 0.35),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String label) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 220),
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: AppColors.primary,
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.secondaryText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
