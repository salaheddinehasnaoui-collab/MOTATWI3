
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

  String selectedFilter = 'all';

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

    try {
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
        } else if (data is List) {
          result = data;
        }

        setState(() {
          applications = result;
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = response['message']?.toString() ??
              tr(
                'Impossible de charger les candidatures.',
                'Unable to load applications.',
                'تعذر تحميل طلبات المشاركة.',
              );
          isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = tr(
          'Une erreur est survenue. Vérifiez votre connexion.',
          'An error occurred. Check your connection.',
          'حدث خطأ. تحقق من الاتصال بالإنترنت.',
        );
        isLoading = false;
      });

      debugPrint('Applications error: $e');
    }
  }

  String applicationStatus(dynamic item) {
    if (item is! Map) return '';

    return (item['statut'] ?? item['status'] ?? '')
        .toString()
        .toLowerCase();
  }

  List<dynamic> get filteredApplications {
    if (selectedFilter == 'all') return applications;

    return applications.where((item) {
      return applicationStatus(item) == selectedFilter;
    }).toList();
  }

  int countStatus(String status) {
    return applications.where((item) {
      return applicationStatus(item) == status;
    }).length;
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

    try {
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
          response['message']?.toString() ??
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
    } catch (e) {
      if (!mounted) return;

      setState(() {
        generatingQrIds.remove(applicationId);
      });

      showMessage(
        tr(
          'Erreur lors de la génération du QR Code.',
          'Error generating the QR code.',
          'حدث خطأ أثناء إنشاء رمز QR.',
        ),
      );

      debugPrint('QR generation error: $e');
    }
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
          data: Theme.of(dialogContext).copyWith(
            textTheme: Theme.of(dialogContext).textTheme.apply(
                  fontFamily: isArabic ? 'Cairo' : 'Inter',
                ),
            primaryTextTheme:
                Theme.of(dialogContext).primaryTextTheme.apply(
                      fontFamily: isArabic ? 'Cairo' : 'Inter',
                    ),
          ),
          child: Directionality(
            textDirection:
                isArabic ? TextDirection.rtl : TextDirection.ltr,
            child: AlertDialog(
              backgroundColor: AppColors.card,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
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
                      child: SizedBox(
                        width: 230,
                        height: 230,
                        child: QrImageView(
                          data: qrToken.trim(),
                          version: QrVersions.auto,
                          size: 230,
                          backgroundColor: Colors.white,
                          errorCorrectionLevel: QrErrorCorrectLevel.H,
                          errorStateBuilder: (context, error) {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Text(
                                  tr(
                                    'Impossible d’afficher le QR Code.',
                                    'Unable to display the QR code.',
                                    'تعذر عرض رمز QR.',
                                  ),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: AppColors.error,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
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
                        borderRadius: BorderRadius.circular(12),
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
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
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

    try {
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
          response['data']?['message']?.toString() ??
              tr(
                'Votre candidature a été annulée.',
                'Your application has been cancelled.',
                'تم إلغاء طلب المشاركة.',
              ),
        );

        await loadApplications();
      } else {
        showMessage(
          response['message']?.toString() ??
              tr(
                'Impossible d’annuler la candidature.',
                'Unable to cancel the application.',
                'تعذر إلغاء طلب المشاركة.',
              ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isCancelling = false;
      });

      showMessage(
        tr(
          'Erreur lors de l’annulation.',
          'Error cancelling the application.',
          'حدث خطأ أثناء إلغاء الطلب.',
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
        return const Color(0xFFE09A36);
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

  Widget buildHeader() {
    final safeTop = MediaQuery.of(context).padding.top;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        22,
        safeTop + 16,
        22,
        27,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF237A57),
            Color(0xFF18563D),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -10,
            bottom: -24,
            child: Icon(
              Icons.assignment_turned_in_rounded,
              size: 112,
              color: Colors.white.withValues(alpha: 0.10),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      tr(
                        'ESPACE BÉNÉVOLE',
                        'VOLUNTEER SPACE',
                        'فضاء المتطوع',
                      ),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: isLoading ? null : loadApplications,
                    tooltip: tr('Actualiser', 'Refresh', 'تحديث'),
                    icon: const Icon(
                      Icons.refresh_rounded,
                      color: Colors.white,
                      size: 23,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                tr(
                  'Mes candidatures',
                  'My applications',
                  'طلباتي',
                ),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                tr(
                  'Suivez l’évolution de vos demandes de participation.',
                  'Track the progress of your activity applications.',
                  'تابع تطور طلبات المشاركة الخاصة بك.',
                ),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.86),
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildStatistics() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 4),
      child: Row(
        children: [
          Expanded(
            child: _buildStatCard(
              count: applications.length,
              label: tr('Total', 'Total', 'المجموع'),
              icon: Icons.assignment_outlined,
              color: const Color(0xFF237A57),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: _buildStatCard(
              count: countStatus('pending'),
              label: tr('En attente', 'Pending', 'قيد الانتظار'),
              icon: Icons.hourglass_top_rounded,
              color: const Color(0xFFE09A36),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: _buildStatCard(
              count: countStatus('accepted'),
              label: tr('Acceptées', 'Accepted', 'مقبولة'),
              icon: Icons.check_circle_outline_rounded,
              color: const Color(0xFF237A57),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required int count,
    required String label,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 13,
        horizontal: 8,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE9EEE9)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 21),
          const SizedBox(height: 7),
          Text(
            count.toString(),
            style: const TextStyle(
              color: Color(0xFF183C2D),
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF77827B),
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildFilters() {
    final filters = [
      {
        'id': 'all',
        'label': tr('Toutes', 'All', 'الكل'),
      },
      {
        'id': 'pending',
        'label': tr('En attente', 'Pending', 'قيد الانتظار'),
      },
      {
        'id': 'accepted',
        'label': tr('Acceptées', 'Accepted', 'مقبولة'),
      },
      {
        'id': 'rejected',
        'label': tr('Refusées', 'Rejected', 'مرفوضة'),
      },
      {
        'id': 'cancelled',
        'label': tr('Annulées', 'Cancelled', 'ملغاة'),
      },
    ];

    return SizedBox(
      height: 48,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = filters[index];
          final id = filter['id']!;
          final isSelected = selectedFilter == id;

          return ChoiceChip(
            label: Text(filter['label']!),
            selected: isSelected,
            onSelected: (_) {
              setState(() {
                selectedFilter = id;
              });
            },
            showCheckmark: false,
            backgroundColor: Colors.white,
            selectedColor: const Color(0xFFE2F1E8),
            side: BorderSide(
              color: isSelected
                  ? AppColors.primary
                  : const Color(0xFFE5EAE5),
            ),
            labelStyle: TextStyle(
              color: isSelected
                  ? AppColors.primary
                  : AppColors.secondaryText,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
          );
        },
      ),
    );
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

    final status = applicationStatus(application);
    final date = application['date_candidature'];

    final canCancel = status == 'pending' || status == 'accepted';

    final applicationId = int.tryParse(
      application['id']?.toString() ?? '',
    );

    final isGeneratingQr = applicationId != null &&
        generatingQrIds.contains(applicationId);

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE9EEE9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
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
                  color: const Color(0xFFE8F3EC),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.volunteer_activism_rounded,
                  color: Color(0xFF237A57),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title.toString(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF183C2D),
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(
                          Icons.business_outlined,
                          size: 14,
                          color: Color(0xFF8A968E),
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            associationName.toString(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF8A968E),
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            height: 1,
            color: const Color(0xFFEEF1EE),
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              const Icon(
                Icons.calendar_month_outlined,
                size: 16,
                color: Color(0xFF8A968E),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  '${tr('Date de candidature', 'Application date', 'تاريخ التقديم')} : ${formatDate(date)}',
                  style: const TextStyle(
                    color: Color(0xFF77827B),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              Text(
                '${tr('Statut', 'Status', 'الحالة')} :',
                style: const TextStyle(
                  color: Color(0xFF77827B),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: getStatusColor(status).withValues(alpha: 0.11),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  getStatusLabel(status),
                  style: TextStyle(
                    color: getStatusColor(status),
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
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
                        width: 17,
                        height: 17,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.qr_code_2_rounded),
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
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
              ),
            ),
          ],
          if (canCancel) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: isCancelling
                    ? null
                    : () => cancelApplication(application),
                icon: const Icon(Icons.cancel_outlined, size: 18),
                label: Text(
                  tr(
                    'Annuler ma candidature',
                    'Cancel my application',
                    'إلغاء طلب المشاركة',
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: BorderSide(
                    color: AppColors.error.withValues(alpha: 0.6),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget buildEmptyState({
    required bool isFiltered,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 25,
        vertical: 45,
      ),
      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: const BoxDecoration(
              color: Color(0xFFE8F3EC),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.assignment_outlined,
              size: 36,
              color: Color(0xFF237A57),
            ),
          ),
          const SizedBox(height: 17),
          Text(
            isFiltered
                ? tr(
                    'Aucune candidature dans cette catégorie.',
                    'No applications in this category.',
                    'لا توجد طلبات في هذه الفئة.',
                  )
                : tr(
                    'Vous n’avez pas encore de candidatures.',
                    'You do not have any applications yet.',
                    'ليس لديك طلبات مشاركة حتى الآن.',
                  ),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF183C2D),
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            tr(
              'Vos demandes de participation apparaîtront ici.',
              'Your activity applications will appear here.',
              'ستظهر طلبات المشاركة الخاصة بك هنا.',
            ),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF8A968E),
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildErrorState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(25),
      children: [
        const SizedBox(height: 90),
        const Icon(
          Icons.cloud_off_rounded,
          size: 60,
          color: Color(0xFF8A968E),
        ),
        const SizedBox(height: 16),
        Text(
          errorMessage ??
              tr(
                'Impossible de charger les candidatures.',
                'Unable to load applications.',
                'تعذر تحميل الطلبات.',
              ),
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xFF77827B),
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: ElevatedButton.icon(
            onPressed: loadApplications,
            icon: const Icon(Icons.refresh_rounded),
            label: Text(
              tr('Réessayer', 'Try again', 'إعادة المحاولة'),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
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
        backgroundColor: const Color(0xFFF7F8F4),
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
                  : CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        SliverToBoxAdapter(
                          child: buildHeader(),
                        ),
                        if (applications.isNotEmpty) ...[
                          SliverToBoxAdapter(
                            child: buildStatistics(),
                          ),
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                18,
                                21,
                                18,
                                11,
                              ),
                              child: Text(
                                tr(
                                  'Mes demandes',
                                  'My requests',
                                  'طلباتي',
                                ),
                                style: const TextStyle(
                                  color: Color(0xFF183C2D),
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                          SliverToBoxAdapter(
                            child: buildFilters(),
                          ),
                        ],
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(
                            18,
                            17,
                            18,
                            30,
                          ),
                          sliver: filteredApplications.isEmpty
                              ? SliverToBoxAdapter(
                                  child: buildEmptyState(
                                    isFiltered: applications.isNotEmpty,
                                  ),
                                )
                              : SliverList(
                                  delegate: SliverChildBuilderDelegate(
                                    (context, index) {
                                      return buildApplicationCard(
                                        filteredApplications[index],
                                      );
                                    },
                                    childCount:
                                        filteredApplications.length,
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
