
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:pdfx/pdfx.dart';

import '../../services/api_service.dart';
import '../../theme/app_colors.dart';

class AdminAssociationsScreen extends StatefulWidget {
  final String selectedLanguage;

  const AdminAssociationsScreen({
    super.key,
    this.selectedLanguage = 'Français',
  });

  @override
  State<AdminAssociationsScreen> createState() =>
      _AdminAssociationsScreenState();
}

class _AdminAssociationsScreenState
    extends State<AdminAssociationsScreen> {
  String selectedFilter = 'all';

  List<Map<String, dynamic>> associations = [];

  final Set<String> updatingIds = {};
  final Set<String> loadingDocumentIds = {};

  bool isLoading = true;
  bool isLoadingMore = false;
  bool hasError = false;

  int currentPage = 1;
  int lastPage = 1;
  int totalAssociations = 0;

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
    return value is List ? value : [];
  }

  String cityName(Map<String, dynamic> city) {
    final key = isArabic
        ? 'nom_ar'
        : isEnglish
        ? 'nom_en'
        : 'nom_fr';

    return city[key]?.toString() ??
        city['nom_fr']?.toString() ??
        tr('Ville non renseignée', 'City not specified', 'المدينة غير محددة');
  }

  String statusLabel(dynamic status) {
    switch (status?.toString()) {
      case 'pending':
        return tr('En attente', 'Pending', 'قيد الانتظار');
      case 'verified':
        return tr('Vérifiée', 'Verified', 'تم التحقق');
      case 'rejected':
        return tr('Rejetée', 'Rejected', 'مرفوضة');
      default:
        return tr('Non défini', 'Undefined', 'غير محدد');
    }
  }

  Color statusColor(dynamic status) {
    switch (status?.toString()) {
      case 'verified':
        return AppColors.primary;
      case 'rejected':
        return AppColors.error;
      default:
        return AppColors.accent;
    }
  }

  @override
  void initState() {
    super.initState();
    loadAssociations();
  }

  Future<void> loadAssociations({bool nextPage = false}) async {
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
        associations = [];
      });
    }

    try {
      final page = nextPage ? currentPage + 1 : 1;

      final response = await ApiService.get(
        'admin/associations?page=$page',
      );

      if (!mounted) return;

      if (response['success'] == true) {
        final data = asMap(response['data']);
        final paginator = asMap(data['associations']);
        final list = asList(paginator['data']);

        final newAssociations =
        list.map((item) => asMap(item)).toList();

        setState(() {
          if (nextPage) {
            associations.addAll(newAssociations);
          } else {
            associations = newAssociations;
          }

          currentPage = int.tryParse(
            paginator['current_page']?.toString() ?? '',
          ) ??
              page;

          lastPage = int.tryParse(
            paginator['last_page']?.toString() ?? '',
          ) ??
              currentPage;

          totalAssociations = int.tryParse(
            paginator['total']?.toString() ?? '',
          ) ??
              associations.length;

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
                'Impossible de récupérer les associations.',
                'Unable to load associations.',
                'تعذر تحميل الجمعيات.',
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

      showMessage(
        tr(
          'Une erreur est survenue lors du chargement.',
          'An error occurred while loading.',
          'حدث خطأ أثناء التحميل.',
        ),
        error: true,
      );
    }
  }

  List<Map<String, dynamic>> get filteredAssociations {
    if (selectedFilter == 'all') return associations;

    return associations.where((association) {
      return association['statut_verification']?.toString() ==
          selectedFilter;
    }).toList();
  }

  void showMessage(String message, {bool error = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? AppColors.error : AppColors.primary,
      ),
    );
  }

  Future<void> confirmAction(
      Map<String, dynamic> association,
      String newStatus,
      ) async {
    final id = association['id'];
    if (id == null) return;

    if (updatingIds.contains(id.toString())) return;

    final isApprove = newStatus == 'verified';
    final name = association['nom']?.toString() ??
        tr('cette association', 'this association', 'هذه الجمعية');

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            isApprove
                ? tr(
              'Vérifier cette association ?',
              'Verify this association?',
              'تأكيد التحقق من الجمعية؟',
            )
                : tr(
              'Rejeter cette demande ?',
              'Reject this request?',
              'رفض هذا الطلب؟',
            ),
          ),
          content: Text(
            isApprove
                ? tr(
              'Voulez-vous vraiment vérifier $name ?',
              'Do you really want to verify $name?',
              'هل تريد فعلاً التحقق من $name؟',
            )
                : tr(
              'Voulez-vous vraiment rejeter la demande de $name ?',
              'Do you really want to reject $name’s request?',
              'هل تريد فعلاً رفض طلب $name؟',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(tr('Annuler', 'Cancel', 'إلغاء')),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor:
                isApprove ? AppColors.primary : AppColors.error,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(
                isApprove
                    ? tr('Confirmer', 'Confirm', 'تأكيد')
                    : tr('Rejeter', 'Reject', 'رفض'),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    await updateStatus(association, newStatus);
  }

  Future<void> updateStatus(
      Map<String, dynamic> association,
      String newStatus,
      ) async {
    final id = association['id'];
    if (id == null) return;

    final idKey = id.toString();

    if (updatingIds.contains(idKey)) return;

    setState(() => updatingIds.add(idKey));

    try {
      final response = await ApiService.put(
        'admin/associations/$id/verification',
        {'statut_verification': newStatus},
      );

      if (!mounted) return;

      if (response['success'] == true) {
        final data = asMap(response['data']);
        final updatedAssociation = asMap(data['association']);

        setState(() {
          final index = associations.indexWhere(
                (item) => item['id'].toString() == idKey,
          );

          if (index != -1) {
            associations[index]['statut_verification'] =
                updatedAssociation['statut_verification'] ?? newStatus;
          }
        });

        showMessage(
          data['message']?.toString() ??
              (newStatus == 'verified'
                  ? tr(
                'Association vérifiée avec succès.',
                'Association verified successfully.',
                'تم التحقق من الجمعية بنجاح.',
              )
                  : tr(
                'Demande rejetée avec succès.',
                'Request rejected successfully.',
                'تم رفض الطلب بنجاح.',
              )),
        );
      } else {
        showMessage(
          response['message']?.toString() ??
              tr(
                'Impossible de modifier le statut.',
                'Unable to update status.',
                'تعذر تحديث الحالة.',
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
    } finally {
      if (mounted) {
        setState(() => updatingIds.remove(idKey));
      }
    }
  }

  Future<void> showDetails(
      Map<String, dynamic> association,
      ) async {
    final id = association['id'];
    if (id == null) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: CircularProgressIndicator(
          color: AppColors.primary,
        ),
      ),
    );

    try {
      final response = await ApiService.get(
        'admin/associations/$id',
      );

      if (!mounted) return;

      Navigator.of(context, rootNavigator: true).pop();

      if (response['success'] == true) {
        final data = asMap(response['data']);
        final details = asMap(data['association']);

        showDetailsDialog(
          details.isNotEmpty ? details : association,
        );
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

  // تحميل وثيقة التحقق باستعمال Sanctum Token
  Future<void> openVerificationDocument(
      Map<String, dynamic> association,
      ) async {
    final id = association['id'];
    if (id == null) return;

    final idKey = id.toString();

    if (loadingDocumentIds.contains(idKey)) return;

    final documentUrl =
        association['document_verification_url']?.toString() ?? '';

    if (documentUrl.isEmpty) {
      showMessage(
        tr(
          'Lien du document introuvable. Vérifiez la route API.',
          'Document URL not found. Check the API route.',
          'رابط الوثيقة غير موجود. تحقق من مسار API.',
        ),
        error: true,
      );
      return;
    }

    final token = ApiService.token?.toString() ?? '';

    if (token.isEmpty) {
      showMessage(
        tr(
          'Session expirée. Veuillez vous reconnecter.',
          'Session expired. Please log in again.',
          'انتهت الجلسة. يرجى تسجيل الدخول مجدداً.',
        ),
        error: true,
      );
      return;
    }

    setState(() => loadingDocumentIds.add(idKey));

    try {
      final uri = Uri.parse(documentUrl);

      final response = await http.get(
        uri,
        headers: {
          'Accept': 'application/pdf,image/*',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 40));

      if (!mounted) return;

      if (response.statusCode != 200) {
        throw Exception('HTTP ${response.statusCode}');
      }

      final contentType =
          response.headers['content-type']?.toLowerCase() ?? '';

      final path = uri.path.toLowerCase();

      final isPdf = contentType.contains('pdf') || path.endsWith('.pdf');

      final isImage = contentType.startsWith('image/') ||
          path.endsWith('.jpg') ||
          path.endsWith('.jpeg') ||
          path.endsWith('.png') ||
          path.endsWith('.webp');

      if (!isPdf && !isImage) {
        throw Exception('Unsupported document type: $contentType');
      }

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AdminDocumentViewerScreen(
            bytes: response.bodyBytes,
            isPdf: isPdf,
            title: tr(
              'Document de vérification',
              'Verification document',
              'وثيقة التحقق',
            ),
            selectedLanguage: widget.selectedLanguage,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      showMessage(
        tr(
          'Impossible d’ouvrir le document. Vérifiez le fichier et la connexion.',
          'Unable to open the document. Check the file and connection.',
          'تعذر فتح الوثيقة. تحقق من الملف والاتصال.',
        ),
        error: true,
      );
    } finally {
      if (mounted) {
        setState(() => loadingDocumentIds.remove(idKey));
      }
    }
  }

  void showDetailsDialog(Map<String, dynamic> association) {
    final city = asMap(association['city']);
    final members = asList(association['members']);

    final status = statusLabel(
      association['statut_verification'],
    );

    final documentPath =
        association['document_verification']?.toString() ?? '';

    final hasDocument =
        association['has_verification_document'] == true ||
            documentPath.isNotEmpty;

    final idKey = association['id']?.toString() ?? '';
    final isDocumentLoading = loadingDocumentIds.contains(idKey);

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            association['nom']?.toString() ??
                tr('Association', 'Association', 'جمعية'),
            style: const TextStyle(
              color: AppColors.darkGreen,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _detail(
                  Icons.email_outlined,
                  association['email']?.toString() ?? '-',
                ),
                _detail(
                  Icons.location_on_outlined,
                  cityName(city),
                ),
                _detail(
                  Icons.home_outlined,
                  association['adresse']?.toString() ?? '-',
                ),
                _detail(
                  Icons.phone_outlined,
                  association['telephone']?.toString() ?? '-',
                ),
                _detail(
                  Icons.info_outline,
                  status,
                  color: statusColor(
                    association['statut_verification'],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  tr(
                    'Document de vérification',
                    'Verification document',
                    'وثيقة التحقق',
                  ),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkGreen,
                  ),
                ),
                const SizedBox(height: 8),
                if (hasDocument)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: isDocumentLoading
                          ? null
                          : () => openVerificationDocument(association),
                      icon: isDocumentLoading
                          ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                          : const Icon(Icons.picture_as_pdf_outlined),
                      label: Text(
                        tr(
                          'Voir le document',
                          'View document',
                          'عرض الوثيقة',
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  )
                else
                  _detail(
                    Icons.warning_amber_outlined,
                    tr(
                      'Aucun document renseigné',
                      'No document provided',
                      'لا توجد وثيقة',
                    ),
                    color: AppColors.error,
                  ),
                const SizedBox(height: 12),
                Text(
                  tr('Description', 'Description', 'الوصف'),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkGreen,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  association['description']?.toString() ??
                      tr(
                        'Aucune description.',
                        'No description.',
                        'لا يوجد وصف.',
                      ),
                ),
                if (members.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  Text(
                    tr('Membres', 'Members', 'الأعضاء'),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkGreen,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...members.map((item) {
                    final member = asMap(item);
                    final user = asMap(member['user']);

                    final name =
                    '${user['prenom'] ?? ''} ${user['nom'] ?? ''}'
                        .trim();

                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const CircleAvatar(
                        child: Icon(Icons.person_outline),
                      ),
                      title: Text(
                        name.isEmpty
                            ? tr('Membre', 'Member', 'عضو')
                            : name,
                      ),
                      subtitle: Text(
                        user['email']?.toString() ?? '',
                      ),
                    );
                  }),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(tr('Fermer', 'Close', 'إغلاق')),
            ),
          ],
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
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: color ?? AppColors.primary,
            size: 19,
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(value)),
        ],
      ),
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
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          elevation: 0,
          scrolledUnderElevation: 0,
          foregroundColor: Colors.white,
          backgroundColor: AppColors.primary,
          title: Text(
            tr(
              'Gestion des associations',
              'Association management',
              'إدارة الجمعيات',
            ),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            IconButton(
              onPressed: isLoading ? null : () => loadAssociations(),
              icon: const Icon(Icons.refresh),
              tooltip: tr('Actualiser', 'Refresh', 'تحديث'),
            ),
          ],
        ),
        body: isLoading
            ? const Center(
          child: CircularProgressIndicator(
            color: AppColors.primary,
          ),
        )
            : hasError && associations.isEmpty
            ? _buildError()
            : _buildContent(filteredAssociations),
      ),
    ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              color: AppColors.error,
              size: 45,
            ),
            const SizedBox(height: 12),
            Text(
              tr(
                'Impossible de charger les associations.',
                'Unable to load associations.',
                'تعذر تحميل الجمعيات.',
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => loadAssociations(),
              icon: const Icon(Icons.refresh),
              label: Text(
                tr('Réessayer', 'Retry', 'إعادة المحاولة'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(List<Map<String, dynamic>> filtered) {
    final pendingCount = associations
        .where((a) => a['statut_verification'] == 'pending')
        .length;

    final verifiedCount = associations
        .where((a) => a['statut_verification'] == 'verified')
        .length;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: _statCard(
                  tr('Total', 'Total', 'المجموع'),
                  totalAssociations.toString(),
                  Icons.business,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _statCard(
                  tr('En attente*', 'Pending*', 'قيد الانتظار*'),
                  pendingCount.toString(),
                  Icons.hourglass_empty,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _statCard(
                  tr('Vérifiées*', 'Verified*', 'تم التحقق*'),
                  verifiedCount.toString(),
                  Icons.verified_outlined,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.only(
            start: 16,
            end: 16,
            bottom: 8,
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              tr(
                '* Statuts calculés sur les associations chargées.',
                '* Status counts are for loaded associations only.',
                '* أعداد الحالات تخص الجمعيات المحمّلة فقط.',
              ),
              style: const TextStyle(
                fontSize: 10,
                color: AppColors.secondaryText,
              ),
            ),
          ),
        ),
        SizedBox(
          height: 45,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              _filterChip('all', tr('Toutes', 'All', 'الكل')),
              _filterChip(
                'pending',
                tr('En attente', 'Pending', 'قيد الانتظار'),
              ),
              _filterChip(
                'verified',
                tr('Vérifiées', 'Verified', 'تم التحقق'),
              ),
              _filterChip(
                'rejected',
                tr('Rejetées', 'Rejected', 'مرفوضة'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: RefreshIndicator(
            onRefresh: loadAssociations,
            color: AppColors.primary,
            child: filtered.isEmpty
                ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                const SizedBox(height: 100),
                Center(
                  child: Text(
                    tr(
                      'Aucune association trouvée.',
                      'No associations found.',
                      'لم يتم العثور على جمعيات.',
                    ),
                    style: const TextStyle(
                      color: AppColors.secondaryText,
                    ),
                  ),
                ),
              ],
            )
                : ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 5,
              ),
              itemCount:
              filtered.length + (currentPage < lastPage ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == filtered.length) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Center(
                      child: isLoadingMore
                          ? const CircularProgressIndicator()
                          : OutlinedButton(
                        onPressed: () {
                          loadAssociations(nextPage: true);
                        },
                        child: Text(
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

                return _associationCard(filtered[index]);
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _statCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: AppColors.primary,
            size: 23,
          ),
          const SizedBox(height: 7),
          Text(
            value,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: AppColors.darkGreen,
            ),
          ),
          Text(
            title,
            textAlign: TextAlign.center,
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
        selectedColor: AppColors.primary,
        backgroundColor: Colors.white,
        labelStyle: TextStyle(
          color: selected ? Colors.white : AppColors.darkGreen,
          fontWeight: FontWeight.w600,
        ),
        onSelected: (_) {
          setState(() => selectedFilter = value);
        },
      ),
    );
  }

  Widget _associationCard(Map<String, dynamic> association) {
    final status = association['statut_verification'];
    final label = statusLabel(status);
    final color = statusColor(status);
    final city = asMap(association['city']);

    final name = association['nom']?.toString() ??
        tr('Association', 'Association', 'جمعية');

    final email = association['email']?.toString() ?? '-';
    final idKey = association['id']?.toString() ?? '';
    final isUpdating = updatingIds.contains(idKey);

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 23,
                backgroundColor:
                AppColors.primary.withValues(alpha: 0.10),
                child: const Icon(
                  Icons.business,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkGreen,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      cityName(city),
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  label,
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
          Text(
            email,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.secondaryText,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              TextButton.icon(
                onPressed: () => showDetails(association),
                icon: const Icon(
                  Icons.visibility_outlined,
                  size: 17,
                ),
                label: Text(
                  tr('Détails', 'Details', 'التفاصيل'),
                ),
              ),
              const Spacer(),
              if (isUpdating)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primary,
                    ),
                  ),
                )
              else ...[
                if (status != 'verified')
                  IconButton(
                    tooltip: tr('Vérifier', 'Verify', 'تحقق'),
                    onPressed: () => confirmAction(
                      association,
                      'verified',
                    ),
                    icon: const Icon(
                      Icons.check_circle_outline,
                      color: AppColors.primary,
                    ),
                  ),
                if (status != 'rejected')
                  IconButton(
                    tooltip: tr('Rejeter', 'Reject', 'رفض'),
                    onPressed: () => confirmAction(
                      association,
                      'rejected',
                    ),
                    icon: const Icon(
                      Icons.cancel_outlined,
                      color: AppColors.error,
                    ),
                  ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

// شاشة عرض الوثيقة: PDF أو صورة
class AdminDocumentViewerScreen extends StatefulWidget {
  final Uint8List bytes;
  final bool isPdf;
  final String title;
  final String selectedLanguage;

  const AdminDocumentViewerScreen({
    super.key,
    required this.bytes,
    required this.isPdf,
    required this.title,
    required this.selectedLanguage,
  });

  @override
  State<AdminDocumentViewerScreen> createState() =>
      _AdminDocumentViewerScreenState();
}

class _AdminDocumentViewerScreenState
    extends State<AdminDocumentViewerScreen> {
  late final PdfControllerPinch? pdfController;

  bool get isArabic => widget.selectedLanguage == 'العربية';

  @override
  void initState() {
    super.initState();

    pdfController = widget.isPdf
        ? PdfControllerPinch(
      document: PdfDocument.openData(widget.bytes),
    )
        : null;
  }

  @override
  void dispose() {
    pdfController?.dispose();
    super.dispose();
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
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          elevation: 0,
          scrolledUnderElevation: 0,
          foregroundColor: Colors.white,
          backgroundColor: AppColors.primary,
          title: Text(
            widget.title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: widget.isPdf
            ? PdfViewPinch(
          controller: pdfController!,
          builders: PdfViewPinchBuilders<DefaultBuilderOptions>(
            options: const DefaultBuilderOptions(),
            documentLoaderBuilder: (_) => const Center(
              child: CircularProgressIndicator(
                color: AppColors.primary,
              ),
            ),
            pageLoaderBuilder: (_) => const Center(
              child: CircularProgressIndicator(
                color: AppColors.primary,
              ),
            ),
            errorBuilder: (_, error) => Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  isArabic
                      ? 'تعذر عرض ملف PDF.'
                      : 'Unable to display the PDF document.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        )
            : Center(
          child: InteractiveViewer(
            minScale: 0.5,
            maxScale: 5,
            child: Image.memory(
              widget.bytes,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) {
                return Text(
                  isArabic
                      ? 'تعذر عرض الصورة.'
                      : 'Unable to display the image.',
                );
              },
            ),
          ),
        ),
      ),
    ),
    );
  }
}
