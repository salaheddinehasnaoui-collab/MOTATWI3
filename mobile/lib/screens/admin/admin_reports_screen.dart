
import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/common/custom_card.dart';
import 'admin_report_details_screen.dart';

class AdminReportsScreen extends StatefulWidget {
  final String selectedLanguage;

  const AdminReportsScreen({
    super.key,
    this.selectedLanguage = 'Français',
  });

  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen> {
  String selectedFilter = 'all';

  List<Map<String, dynamic>> reports = [];

  bool isLoading = true;
  bool isLoadingMore = false;
  bool hasError = false;

  int currentPage = 1;
  int lastPage = 1;
  int totalReports = 0;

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

  @override
  void initState() {
    super.initState();
    loadReports();
  }

  Future<void> loadReports({bool nextPage = false}) async {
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
        reports = [];
      });
    }

    final page = nextPage ? currentPage + 1 : 1;
    final response = await ApiService.get('admin/reports?page=$page');

    if (!mounted) return;

    if (response['success'] == true) {
      final data = asMap(response['data']);
      final paginator = asMap(data['reports']);
      final list = asList(paginator['data']);
      final newReports = list.map((item) => asMap(item)).toList();

      setState(() {
        if (nextPage) {
          reports.addAll(newReports);
        } else {
          reports = newReports;
        }

        currentPage =
            int.tryParse(paginator['current_page']?.toString() ?? '') ?? page;
        lastPage =
            int.tryParse(paginator['last_page']?.toString() ?? '') ??
                currentPage;
        totalReports =
            int.tryParse(paginator['total']?.toString() ?? '') ??
                reports.length;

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
              'Impossible de récupérer les signalements.',
              'Unable to load reports.',
              'تعذر تحميل التبليغات.',
            ),
        error: true,
      );
    }
  }

  List<Map<String, dynamic>> get filteredReports {
    if (selectedFilter == 'all') return reports;

    return reports.where((report) {
      return report['statut']?.toString() == selectedFilter;
    }).toList();
  }

  int countStatus(String status) {
    return reports.where((report) {
      return report['statut']?.toString() == status;
    }).length;
  }

  String statusLabel(String? status) {
    switch (status) {
      case 'pending':
        return tr('En attente', 'Pending', 'قيد الانتظار');
      case 'reviewed':
        return tr('Examinés', 'Reviewed', 'تمت المراجعة');
      case 'resolved':
        return tr('Résolus', 'Resolved', 'تم الحل');
      case 'rejected':
        return tr('Refusés', 'Rejected', 'مرفوض');
      default:
        return tr('Non défini', 'Undefined', 'غير محدد');
    }
  }

  Color statusColor(String? status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'reviewed':
        return Colors.blue;
      case 'resolved':
        return AppColors.primary;
      case 'rejected':
        return AppColors.error;
      default:
        return AppColors.secondaryText;
    }
  }

  String formatDate(dynamic value) {
    if (value == null || value.toString().isEmpty) {
      return tr('Non renseignée', 'Not specified', 'غير محدد');
    }

    final date = DateTime.tryParse(value.toString());
    if (date == null) return value.toString();

    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  String reporterName(Map<String, dynamic> report) {
    final reporter = asMap(report['reporter']);
    final name = [
      reporter['prenom']?.toString() ?? '',
      reporter['nom']?.toString() ?? '',
    ].where((part) => part.isNotEmpty).join(' ');

    return name.isEmpty
        ? tr('Utilisateur inconnu', 'Unknown user', 'مستخدم غير معروف')
        : name;
  }

  String targetName(Map<String, dynamic> report) {
    final activity = asMap(report['activity']);
    final association = asMap(report['association']);

    if (activity.isNotEmpty) {
      return activity['titre']?.toString() ??
          tr('Activité', 'Activity', 'نشاط');
    }

    if (association.isNotEmpty) {
      return association['nom']?.toString() ??
          tr('Association', 'Association', 'جمعية');
    }

    return tr('Objet non disponible', 'Target unavailable', 'العنصر غير متوفر');
  }

  String targetType(Map<String, dynamic> report) {
    return asMap(report['activity']).isNotEmpty
        ? tr('Activité', 'Activity', 'نشاط')
        : tr('Association', 'Association', 'جمعية');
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

  Future<void> openDetails(Map<String, dynamic> report) async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AdminReportDetailsScreen(
          report: report,
          selectedLanguage: widget.selectedLanguage,
        ),
      ),
    );

    if (updated == true && mounted) {
      await loadReports();
    }
  }

  Widget _header() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 52, 20, 24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0F5C37), Color(0xFF1B7F4D)],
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
              Icons.flag_outlined,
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
                  tr('Gestion des signalements', 'Report management', 'إدارة التبليغات'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  tr(
                    'Consultez et traitez les signalements',
                    'View and manage user reports',
                    'اطلع على تبليغات المستخدمين وقم بمعالجتها',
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
            onPressed: isLoading ? null : () => loadReports(),
            tooltip: tr('Actualiser', 'Refresh', 'تحديث'),
            icon: const Icon(Icons.refresh, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _statCard(String title, int value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 13),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade100),
          boxShadow: AppColors.softShadow,
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 21),
            const SizedBox(height: 7),
            Text(
              value.toString(),
              style: const TextStyle(
                fontSize: 20,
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
          color: selected ? AppColors.primary : Colors.grey.shade200,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        labelStyle: TextStyle(
          color: selected ? Colors.white : AppColors.darkGreen,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
        onSelected: (_) => setState(() => selectedFilter = value),
      ),
    );
  }

  Widget _reportCard(Map<String, dynamic> report) {
    final status = report['statut']?.toString();
    final color = statusColor(status);

    return CustomCard(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(15),
      backgroundColor: Colors.white,
      showBorder: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${tr('Signalement', 'Report', 'تبليغ')} #${report['id'] ?? '-'}',
                  style: const TextStyle(
                    color: AppColors.darkGreen,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  statusLabel(status),
                  style: TextStyle(
                    color: color,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              const Icon(
                Icons.person_outline,
                size: 17,
                color: AppColors.primary,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  reporterName(report),
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              const Icon(
                Icons.flag_outlined,
                size: 17,
                color: AppColors.primary,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  report['motif']?.toString() ?? '-',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.darkGreen,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              Icon(
                asMap(report['activity']).isNotEmpty
                    ? Icons.event_outlined
                    : Icons.apartment_outlined,
                size: 17,
                color: AppColors.primary,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  '${targetType(report)} : ${targetName(report)}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 15,
                color: AppColors.primary,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  formatDate(report['created_at']),
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 11,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () => openDetails(report),
                icon: const Icon(Icons.visibility_outlined, size: 16),
                label: Text(
                  tr('Détails', 'Details', 'التفاصيل'),
                  style: const TextStyle(fontSize: 12),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _errorView() {
    return Column(
      children: [
        _header(),
        Expanded(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: AppColors.error,
                    size: 43,
                  ),
                  const SizedBox(height: 13),
                  Text(
                    tr(
                      'Impossible de charger les signalements.',
                      'Unable to load reports.',
                      'تعذر تحميل التبليغات.',
                    ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.secondaryText),
                  ),
                  const SizedBox(height: 15),
                  ElevatedButton.icon(
                    onPressed: () => loadReports(),
                    icon: const Icon(Icons.refresh),
                    label: Text(tr('Réessayer', 'Retry', 'إعادة المحاولة')),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = filteredReports;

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
                  child: CircularProgressIndicator(color: AppColors.primary),
                )
              : hasError && reports.isEmpty
                  ? _errorView()
                  : Column(
                      children: [
                        _header(),
                        Expanded(
                          child: RefreshIndicator(
                            onRefresh: loadReports,
                            color: AppColors.primary,
                            child: CustomScrollView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              slivers: [
                                SliverPadding(
                                  padding: const EdgeInsets.fromLTRB(
                                    15,
                                    17,
                                    15,
                                    12,
                                  ),
                                  sliver: SliverToBoxAdapter(
                                    child: Row(
                                      children: [
                                        _statCard(
                                          tr('Total', 'Total', 'المجموع'),
                                          totalReports,
                                          Icons.flag_outlined,
                                          AppColors.primary,
                                        ),
                                        const SizedBox(width: 8),
                                        _statCard(
                                          tr('En attente', 'Pending', 'قيد الانتظار'),
                                          countStatus('pending'),
                                          Icons.pending_actions_outlined,
                                          Colors.orange,
                                        ),
                                        const SizedBox(width: 8),
                                        _statCard(
                                          tr('Résolus', 'Resolved', 'تم الحل'),
                                          countStatus('resolved'),
                                          Icons.check_circle_outline,
                                          AppColors.primary,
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
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 15,
                                      ),
                                      children: [
                                        _filterChip(
                                          'all',
                                          tr('Tous', 'All', 'الكل'),
                                        ),
                                        _filterChip(
                                          'pending',
                                          tr('En attente', 'Pending', 'قيد الانتظار'),
                                        ),
                                        _filterChip(
                                          'reviewed',
                                          tr('Examinés', 'Reviewed', 'تمت المراجعة'),
                                        ),
                                        _filterChip(
                                          'resolved',
                                          tr('Résolus', 'Resolved', 'تم الحل'),
                                        ),
                                        _filterChip(
                                          'rejected',
                                          tr('Refusés', 'Rejected', 'مرفوض'),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                SliverPadding(
                                  padding: const EdgeInsets.fromLTRB(
                                    15,
                                    15,
                                    15,
                                    8,
                                  ),
                                  sliver: SliverToBoxAdapter(
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            tr(
                                              'Liste des signalements',
                                              'Reports list',
                                              'قائمة التبليغات',
                                            ),
                                            style: const TextStyle(
                                              color: AppColors.darkGreen,
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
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
                                  ),
                                ),
                                if (filtered.isEmpty)
                                  SliverFillRemaining(
                                    hasScrollBody: false,
                                    child: Center(
                                      child: Padding(
                                        padding: const EdgeInsets.all(25),
                                        child: Text(
                                          tr(
                                            'Aucun signalement trouvé.',
                                            'No reports found.',
                                            'لم يتم العثور على تبليغات.',
                                          ),
                                          style: const TextStyle(
                                            color: AppColors.secondaryText,
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                                else
                                  SliverPadding(
                                    padding: const EdgeInsets.fromLTRB(
                                      15,
                                      8,
                                      15,
                                      12,
                                    ),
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
                                                          loadReports(nextPage: true);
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

                                          return _reportCard(filtered[index]);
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
                    ),
        ),
      ),
    );
  }
}
