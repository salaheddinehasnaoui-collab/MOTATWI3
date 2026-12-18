
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../services/api_service.dart';
import '../../theme/app_colors.dart';

class VolunteerApplicationsScreen extends StatefulWidget {
  final String selectedLanguage;

  const VolunteerApplicationsScreen({
    super.key,
    this.selectedLanguage = 'Français',
  });

  @override
  State<VolunteerApplicationsScreen> createState() =>
      _VolunteerApplicationsScreenState();
}

class _VolunteerApplicationsScreenState
    extends State<VolunteerApplicationsScreen> {
  bool isLoading = true;
  bool isCancelling = false;
  String? errorMessage;

  List<dynamic> applications = [];

  final Set<int> generatingQrIds = {};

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
    loadApplications();
  }

  Future<void> loadApplications() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    final response = await ApiService.get('my-applications');

    if (!mounted) return;

    if (response['success'] == true) {
      final data = response['data'];

      List<dynamic> result = [];

      if (data is Map && data['applications'] is Map) {
        final paginator = data['applications'];

        if (paginator['data'] is List) {
          result = paginator['data'];
        }
      } else if (data is Map && data['applications'] is List) {
        result = data['applications'];
      }

      setState(() {
        applications = result;
        isLoading = false;
      });
    } else {
      setState(() {
        errorMessage = response['message'] ??
            tr(
              'Impossible de charger les candidatures.',
              'Unable to load applications.',
              'تعذر تحميل طلبات المشاركة.',
            );
        isLoading = false;
      });
    }
  }

  Future<void> generateAndShowQr(
      Map<String, dynamic> application,
      ) async {
    final id = application['id'];

    if (id == null) {
      showMessage(
        tr(
          'Identifiant de candidature introuvable.',
          'Application ID not found.',
          'لم يتم العثور على رقم الطلب.',
        ),
      );
      return;
    }

    final applicationId = int.tryParse(id.toString());

    if (applicationId == null) {
      showMessage(
        tr(
          'Identifiant de candidature invalide.',
          'Invalid application ID.',
          'رقم الطلب غير صالح.',
        ),
      );
      return;
    }

    if (generatingQrIds.contains(applicationId)) return;

    setState(() {
      generatingQrIds.add(applicationId);
    });

    // POST génère le QR s'il n'existe pas encore.
    // Si un QR existe déjà, le backend conserve le même token.
    final response = await ApiService.post(
      'volunteer/applications/$applicationId/attendance/qr',
      {},
    );

    if (!mounted) return;

    setState(() {
      generatingQrIds.remove(applicationId);
    });

    if (response['success'] != true) {
      showMessage(
        response['message'] ??
            tr(
              'Impossible de générer le QR Code.',
              'Unable to generate the QR code.',
              'تعذر إنشاء رمز QR.',
            ),
      );
      return;
    }

    final data = response['data'];

    if (data is! Map || data['attendance'] is! Map) {
      showMessage(
        tr(
          'Réponse du serveur invalide.',
          'Invalid server response.',
          'استجابة الخادم غير صالحة.',
        ),
      );
      return;
    }

    final attendance = Map<String, dynamic>.from(
      data['attendance'],
    );

    final qrToken = attendance['qr_token']?.toString();

    if (qrToken == null || qrToken.isEmpty) {
      showMessage(
        tr(
          'Le QR Code est introuvable.',
          'QR code token not found.',
          'لم يتم العثور على رمز QR.',
        ),
      );
      return;
    }

    final activity = application['activity'] is Map
        ? Map<String, dynamic>.from(application['activity'])
        : <String, dynamic>{};

    final activityTitle = activity['titre'] ??
        activity['title'] ??
        tr(
          'Activité bénévole',
          'Volunteer activity',
          'نشاط تطوعي',
        );

    showQrDialog(
      qrToken: qrToken,
      activityTitle: activityTitle.toString(),
    );
  }

  void showQrDialog({
    required String qrToken,
    required String activityTitle,
  }) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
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
          child: AlertDialog(
            backgroundColor: AppColors.card,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Text(
              tr(
                'Mon QR Code',
                'My QR Code',
                'رمز QR الخاص بي',
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.darkGreen,
                fontWeight: FontWeight.bold,
              ),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    activityTitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.2),
                      ),
                    ),
                    child: QrImageView(
                      data: qrToken,
                      version: QrVersions.auto,
                      size: 230,
                      backgroundColor: Colors.white,
                      errorCorrectionLevel: QrErrorCorrectLevel.H,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    tr(
                      'Présentez ce QR Code à l’association pour enregistrer votre arrivée.',
                      'Show this QR code to the association to record your arrival.',
                      'أظهر رمز QR للجمعية لتسجيل وصولك.',
                    ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.07),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          color: AppColors.primary,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            tr(
                              'Ne partagez pas ce code avec une autre personne.',
                              'Do not share this code with another person.',
                              'لا تشارك هذا الرمز مع أي شخص آخر.',
                            ),
                            style: const TextStyle(fontSize: 11),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    tr('Fermer', 'Close', 'إغلاق'),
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

  Future<void> cancelApplication(
      Map<String, dynamic> application,
      ) async {
    final id = application['id'];

    if (id == null) {
      showMessage(
        tr(
          'Identifiant de candidature introuvable.',
          'Application ID not found.',
          'لم يتم العثور على رقم الطلب.',
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            tr(
              'Annuler la candidature',
              'Cancel application',
              'إلغاء طلب المشاركة',
            ),
          ),
          content: Text(
            tr(
              'Voulez-vous vraiment annuler cette candidature ?',
              'Are you sure you want to cancel this application?',
              'هل أنت متأكد أنك تريد إلغاء طلب المشاركة هذا؟',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(tr('Non', 'No', 'لا')),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(
                tr('Oui, annuler', 'Yes, cancel', 'نعم، إلغاء'),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      isCancelling = true;
    });

    final response = await ApiService.post(
      'my-applications/$id/cancel',
      {},
    );

    if (!mounted) return;

    setState(() {
      isCancelling = false;
    });

    if (response['success'] == true) {
      showMessage(
        response['data']?['message'] ??
            tr(
              'Votre candidature a été annulée.',
              'Your application has been cancelled.',
              'تم إلغاء طلب المشاركة.',
            ),
      );

      await loadApplications();
    } else {
      showMessage(
        response['message'] ??
            tr(
              'Impossible d’annuler la candidature.',
              'Unable to cancel the application.',
              'تعذر إلغاء طلب المشاركة.',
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

  String getStatusLabel(String? status) {
    switch (status) {
      case 'pending':
        return tr('En attente', 'Pending', 'قيد الانتظار');
      case 'accepted':
        return tr('Acceptée', 'Accepted', 'مقبول');
      case 'rejected':
        return tr('Refusée', 'Rejected', 'مرفوض');
      case 'cancelled':
        return tr('Annulée', 'Cancelled', 'ملغى');
      default:
        return status ?? tr('Inconnue', 'Unknown', 'غير معروف');
    }
  }

  Color getStatusColor(String? status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'accepted':
        return AppColors.primary;
      case 'rejected':
        return AppColors.error;
      case 'cancelled':
        return Colors.grey;
      default:
        return Colors.blueGrey;
    }
  }

  String formatDate(dynamic date) {
    if (date == null) {
      return tr('Date inconnue', 'Unknown date', 'تاريخ غير معروف');
    }

    try {
      final parsedDate = DateTime.parse(date.toString()).toLocal();

      final day = parsedDate.day.toString().padLeft(2, '0');
      final month = parsedDate.month.toString().padLeft(2, '0');
      final year = parsedDate.year;

      return '$day/$month/$year';
    } catch (_) {
      return date.toString();
    }
  }

  Widget buildApplicationCard(dynamic item) {
    if (item is! Map) return const SizedBox.shrink();

    final application = Map<String, dynamic>.from(item);

    final activity = application['activity'] is Map
        ? Map<String, dynamic>.from(application['activity'])
        : <String, dynamic>{};

    final association = activity['association'] is Map
        ? Map<String, dynamic>.from(activity['association'])
        : <String, dynamic>{};

    final title = activity['titre'] ??
        activity['title'] ??
        tr(
          'Activité sans titre',
          'Untitled activity',
          'نشاط بدون عنوان',
        );

    final associationName = association['nom'] ??
        association['name'] ??
        association['nom_association'] ??
        tr('Association', 'Association', 'جمعية');

    final status = application['statut']?.toString();
    final date = application['date_candidature'];

    final canCancel = status == 'pending' || status == 'accepted';

    final applicationId = int.tryParse(
      application['id']?.toString() ?? '',
    );

    final isGeneratingQr = applicationId != null &&
        generatingQrIds.contains(applicationId);

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 1,
      color: AppColors.card,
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
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.volunteer_activism,
                    color: AppColors.primary,
                    size: 25,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title.toString(),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkGreen,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        associationName.toString(),
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(
                  Icons.calendar_today,
                  size: 16,
                  color: AppColors.secondaryText,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${tr('Date de candidature', 'Application date', 'تاريخ التقديم')} : ${formatDate(date)}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              runSpacing: 6,
              children: [
                Text(
                  '${tr('Statut', 'Status', 'الحالة')} : ',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: getStatusColor(status).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    getStatusLabel(status),
                    style: TextStyle(
                      color: getStatusColor(status),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            // QR Code button: only for accepted applications.
            if (status == 'accepted') ...[
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: isGeneratingQr
                      ? null
                      : () => generateAndShowQr(application),
                  icon: isGeneratingQr
                      ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : const Icon(Icons.qr_code_2),
                  label: Text(
                    isGeneratingQr
                        ? tr(
                      'Génération...',
                      'Generating...',
                      'جارٍ الإنشاء...',
                    )
                        : tr(
                      'Afficher mon QR Code',
                      'Show my QR Code',
                      'عرض رمز QR الخاص بي',
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],

            if (canCancel) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: isCancelling
                      ? null
                      : () => cancelApplication(application),
                  icon: const Icon(Icons.cancel_outlined),
                  label: Text(
                    tr(
                      'Annuler ma candidature',
                      'Cancel my application',
                      'إلغاء طلب المشاركة',
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: const BorderSide(
                      color: AppColors.error,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget buildEmptyState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 130),
        const Icon(
          Icons.assignment_outlined,
          size: 65,
          color: AppColors.secondaryText,
        ),
        const SizedBox(height: 16),
        Center(
          child: Text(
            tr(
              'Vous n’avez pas encore de candidatures.',
              'You do not have any applications yet.',
              'ليس لديك طلبات مشاركة حتى الآن.',
            ),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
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
            errorMessage!,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: ElevatedButton.icon(
            onPressed: loadApplications,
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
    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: RefreshIndicator(
          onRefresh: loadApplications,
          color: AppColors.primary,
          child: isLoading
              ? const Center(
            child: CircularProgressIndicator(
              color: AppColors.primary,
            ),
          )
              : errorMessage != null
              ? buildErrorState()
              : applications.isEmpty
              ? buildEmptyState()
              : ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      tr(
                        'Mes candidatures',
                        'My applications',
                        'طلباتي',
                      ),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkGreen,
                      ),
                    ),
                  ),
                  Text(
                    '${applications.length}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ...applications.map(buildApplicationCard),
            ],
          ),
        ),
      ),
    );
  }
}
