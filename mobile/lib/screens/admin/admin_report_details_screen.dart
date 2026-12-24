
import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/common/custom_card.dart';

class AdminReportDetailsScreen extends StatefulWidget {
  final String selectedLanguage;
  final Map<String, dynamic> report;

  const AdminReportDetailsScreen({
    super.key,
    required this.report,
    this.selectedLanguage = 'Français',
  });

  @override
  State<AdminReportDetailsScreen> createState() =>
      _AdminReportDetailsScreenState();
}

class _AdminReportDetailsScreenState extends State<AdminReportDetailsScreen> {
  late Map<String, dynamic> report;
  bool isLoading = false;
  bool isUpdating = false;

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

  @override
  void initState() {
    super.initState();
    report = Map<String, dynamic>.from(widget.report);
    loadDetails();
  }

  Future<void> loadDetails() async {
    final id = report['id'];
    if (id == null) return;

    setState(() => isLoading = true);

    final response = await ApiService.get('admin/reports/$id');

    if (!mounted) return;

    if (response['success'] == true) {
      final data = asMap(response['data']);
      final details = asMap(data['report']);

      if (details.isNotEmpty) {
        setState(() => report = details);
      }
    } else {
      showMessage(
        response['message']?.toString() ??
            tr(
              'Impossible de charger les détails.',
              'Unable to load details.',
              'تعذر تحميل التفاصيل.',
            ),
        error: true,
      );
    }

    if (mounted) setState(() => isLoading = false);
  }

  String statusLabel(String? status) {
    switch (status) {
      case 'pending':
        return tr('En attente', 'Pending', 'قيد الانتظار');
      case 'reviewed':
        return tr('Examiné', 'Reviewed', 'تمت المراجعة');
      case 'resolved':
        return tr('Résolu', 'Resolved', 'تم الحل');
      case 'rejected':
        return tr('Refusé', 'Rejected', 'مرفوض');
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

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  void showMessage(String message, {bool error = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? AppColors.error : AppColors.primary,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> changeStatus(String newStatus) async {
    if (isUpdating) return;

    final id = report['id'];
    if (id == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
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
            'Confirmer le changement du statut vers "${statusLabel(newStatus)}" ?',
            'Confirm changing the status to "${statusLabel(newStatus)}"?',
            'هل تريد تغيير الحالة إلى "${statusLabel(newStatus)}"؟',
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

    if (confirmed != true || !mounted) return;

    setState(() => isUpdating = true);

    final response = await ApiService.put('admin/reports/$id/status', {
      'statut': newStatus,
    });

    if (!mounted) return;

    if (response['success'] == true) {
      final data = asMap(response['data']);
      final updatedReport = asMap(data['report']);

      setState(() {
        report['statut'] = updatedReport['statut'] ?? newStatus;
      });

      showMessage(
        data['message']?.toString() ??
            tr(
              'Statut modifié avec succès.',
              'Status updated successfully.',
              'تم تغيير الحالة بنجاح.',
            ),
      );

      Navigator.pop(context, true);
      return;
    }

    setState(() => isUpdating = false);

    showMessage(
      response['message']?.toString() ??
          tr(
            'Impossible de modifier le statut.',
            'Unable to update status.',
            'تعذر تغيير الحالة.',
          ),
      error: true,
    );
  }

  Widget infoRow(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary, size: 19),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value.isEmpty ? '-' : value,
                  style: const TextStyle(
                    color: AppColors.darkGreen,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget sectionCard(String title, List<Widget> children) {
    return CustomCard(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      backgroundColor: Colors.white,
      showBorder: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.darkGreen,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reporter = asMap(report['reporter']);
    final activity = asMap(report['activity']);
    final association = asMap(report['association']);
    final status = report['statut']?.toString() ?? '';

    final reporterName = [
      reporter['prenom']?.toString() ?? '',
      reporter['nom']?.toString() ?? '',
    ].where((part) => part.isNotEmpty).join(' ');

    final targetName = activity.isNotEmpty
        ? activity['titre']?.toString() ?? '-'
        : association['nom']?.toString() ?? '-';

    return Theme(
      data: Theme.of(context).copyWith(
        textTheme: Theme.of(context).textTheme.apply(
          fontFamily: isArabic ? 'Cairo' : 'Inter',
        ),
      ),
      child: Directionality(
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text(
              tr('Détails du signalement', 'Report details', 'تفاصيل التبليغ'),
            ),
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 0,
          ),
          body: isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                )
              : RefreshIndicator(
                  onRefresh: loadDetails,
                  color: AppColors.primary,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    children: [
                      CustomCard(
                        padding: const EdgeInsets.all(17),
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
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 11,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: statusColor(status).withValues(
                                      alpha: 0.12,
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    statusLabel(status),
                                    style: TextStyle(
                                      color: statusColor(status),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            infoRow(
                              Icons.calendar_today_outlined,
                              tr('Date', 'Date', 'التاريخ'),
                              formatDate(report['created_at']),
                            ),
                          ],
                        ),
                      ),
                      sectionCard(
                        tr('Informations du déclarant', 'Reporter information', 'معلومات المبلّغ'),
                        [
                          infoRow(
                            Icons.person_outline,
                            tr('Nom', 'Name', 'الاسم'),
                            reporterName,
                          ),
                          infoRow(
                            Icons.email_outlined,
                            tr('E-mail', 'Email', 'البريد الإلكتروني'),
                            reporter['email']?.toString() ?? '-',
                          ),
                        ],
                      ),
                      sectionCard(
                        tr('Objet du signalement', 'Reported item', 'موضوع التبليغ'),
                        [
                          infoRow(
                            activity.isNotEmpty
                                ? Icons.event_outlined
                                : Icons.apartment_outlined,
                            activity.isNotEmpty
                                ? tr('Activité', 'Activity', 'النشاط')
                                : tr('Association', 'Association', 'الجمعية'),
                            targetName,
                          ),
                        ],
                      ),
                      sectionCard(
                        tr('Motif et description', 'Reason and description', 'السبب والوصف'),
                        [
                          infoRow(
                            Icons.flag_outlined,
                            tr('Motif', 'Reason', 'السبب'),
                            report['motif']?.toString() ?? '-',
                          ),
                          const Divider(),
                          Text(
                            tr('Description', 'Description', 'الوصف'),
                            style: const TextStyle(
                              color: AppColors.secondaryText,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            report['description']?.toString().isNotEmpty == true
                                ? report['description'].toString()
                                : tr(
                                    'Aucune description fournie.',
                                    'No description provided.',
                                    'لم يتم تقديم وصف.',
                                  ),
                            style: const TextStyle(
                              color: AppColors.darkGreen,
                              height: 1.6,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      if (status != 'resolved' && status != 'rejected') ...[
                        const SizedBox(height: 5),
                        Text(
                          tr('Modifier le statut', 'Update status', 'تغيير الحالة'),
                          style: const TextStyle(
                            color: AppColors.darkGreen,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _statusButton(
                          'reviewed',
                          tr('Marquer comme examiné', 'Mark as reviewed', 'وضع علامة تمت المراجعة'),
                          Colors.blue,
                        ),
                        const SizedBox(height: 9),
                        _statusButton(
                          'resolved',
                          tr('Marquer comme résolu', 'Mark as resolved', 'وضع علامة تم الحل'),
                          AppColors.primary,
                        ),
                        const SizedBox(height: 9),
                        _statusButton(
                          'rejected',
                          tr('Refuser le signalement', 'Reject report', 'رفض التبليغ'),
                          AppColors.error,
                        ),
                      ],
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  Widget _statusButton(String status, String label, Color color) {
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: ElevatedButton(
        onPressed: isUpdating ? null : () => changeStatus(status),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          disabledBackgroundColor: color.withValues(alpha: 0.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: isUpdating
            ? const SizedBox(
                width: 19,
                height: 19,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Text(label),
      ),
    );
  }
}
