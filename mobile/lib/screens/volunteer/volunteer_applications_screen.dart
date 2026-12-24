import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../models/application_model.dart';
import '../../services/api_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/volunteer/volunteer_applications_widgets.dart';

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

  List<ApplicationModel> applications = [];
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
          applications = result
              .whereType<Map>()
              .map(
                (application) => ApplicationModel.fromJson(
                  Map<String, dynamic>.from(application),
                ),
              )
              .toList();
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage =
              response['message']?.toString() ??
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

  String applicationStatus(ApplicationModel application) =>
      application.statut.toLowerCase().trim();

  List<ApplicationModel> get filteredApplications {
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

  Future<void> generateAndShowQr(ApplicationModel application) async {
    final id = application.id;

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

    final applicationId = id;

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

      final attendance = Map<String, dynamic>.from(data['attendance']);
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

      final activityTitle =
          application.activity?.titre ??
          tr('Activité bénévole', 'Volunteer activity', 'نشاط تطوعي');

      showQrDialog(qrToken: qrToken, activityTitle: activityTitle.toString());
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

  void showQrDialog({required String qrToken, required String activityTitle}) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return Theme(
          data: Theme.of(dialogContext).copyWith(
            textTheme: Theme.of(dialogContext).textTheme
                .apply(fontFamily: isArabic ? 'Cairo' : 'Inter'),
            primaryTextTheme: Theme.of(dialogContext).primaryTextTheme
                .apply(fontFamily: isArabic ? 'Cairo' : 'Inter'),
          ),
          child: Directionality(
            textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
            child: AlertDialog(
              backgroundColor: AppColors.card,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
              title: Text(
                tr('Mon QR Code', 'My QR Code', 'رمز QR الخاص بي'),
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
                    child: Text(tr('Fermer', 'Close', 'إغلاق')),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> cancelApplication(ApplicationModel application) async {
    final id = application.id;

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
              child: Text(tr('Oui, annuler', 'Yes, cancel', 'نعم، إلغاء')),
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
      final response = await ApiService.post('my-applications/$id/cancel', {});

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
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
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

  String formatDate(DateTime? date) {
    if (date == null) {
      return tr('Date inconnue', 'Unknown date', 'تاريخ غير معروف');
    }

    final parsedDate = date.toLocal();
    final day = parsedDate.day.toString().padLeft(2, '0');
    final month = parsedDate.month.toString().padLeft(2, '0');
    return '$day/$month/${parsedDate.year}';
  }

  Widget buildApplicationCard(ApplicationModel application) {
    final activity = application.activity;
    final association = activity?.association;

    final title =
        activity?.titre ??
        tr('Activité sans titre', 'Untitled activity', 'نشاط بدون عنوان');

    final associationName =
        association?['nom'] ??
        association?['name'] ??
        association?['nom_association'] ??
        tr('Association', 'Association', 'جمعية');

    final status = applicationStatus(application);
    final date = application.createdAt;

    final canCancel = status == 'pending' || status == 'accepted';

    final applicationId = application.id;

    final isGeneratingQr =
        applicationId != null && generatingQrIds.contains(applicationId);

    return VolunteerApplicationCard(
      title: title.toString(),
      associationName: associationName.toString(),
      applicationDate:
          '${tr('Date de candidature', 'Application date', 'تاريخ التقديم')} : ${formatDate(date)}',
      statusText: tr('Statut', 'Status', 'الحالة'),
      statusLabel: getStatusLabel(status),
      statusColor: getStatusColor(status),
      canCancel: canCancel,
      isAccepted: status == 'accepted',
      isGeneratingQr: isGeneratingQr,
      isCancelling: isCancelling,
      qrButtonLabel: isGeneratingQr
          ? tr('Génération...', 'Generating...', 'جارٍ الإنشاء...')
          : tr(
              'Afficher mon QR Code',
              'Show my QR Code',
              'عرض رمز QR الخاص بي',
            ),
      cancelButtonLabel: tr(
        'Annuler ma candidature',
        'Cancel my application',
        'إلغاء طلب المشاركة',
      ),
      onShowQr: () => generateAndShowQr(application),
      onCancel: () => cancelApplication(application),
    );
  }

  List<Map<String, String>> get filters => [
    {'id': 'all', 'label': tr('Toutes', 'All', 'الكل')},
    {'id': 'pending', 'label': tr('En attente', 'Pending', 'قيد الانتظار')},
    {'id': 'accepted', 'label': tr('Acceptées', 'Accepted', 'مقبولة')},
    {'id': 'rejected', 'label': tr('Refusées', 'Rejected', 'مرفوضة')},
    {'id': 'cancelled', 'label': tr('Annulées', 'Cancelled', 'ملغاة')},
  ];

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
                  child: CircularProgressIndicator(color: AppColors.primary),
                )
              : errorMessage != null
              ? VolunteerApplicationsErrorState(
                  message: errorMessage!,
                  retryLabel: tr('Réessayer', 'Try again', 'إعادة المحاولة'),
                  onRetry: loadApplications,
                )
              : CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: VolunteerApplicationsHeader(
                        badge: tr(
                          'ESPACE BÉNÉVOLE',
                          'VOLUNTEER SPACE',
                          'فضاء المتطوع',
                        ),
                        title: tr(
                          'Mes candidatures',
                          'My applications',
                          'طلباتي',
                        ),
                        subtitle: tr(
                          'Suivez l’évolution de vos demandes de participation.',
                          'Track the progress of your activity applications.',
                          'تابع تطور طلبات المشاركة الخاصة بك.',
                        ),
                        refreshTooltip: tr('Actualiser', 'Refresh', 'تحديث'),
                        isLoading: isLoading,
                        onRefresh: loadApplications,
                      ),
                    ),
                    if (applications.isNotEmpty) ...[
                      SliverToBoxAdapter(
                        child: VolunteerApplicationStatistics(
                          total: applications.length,
                          pending: countStatus('pending'),
                          accepted: countStatus('accepted'),
                          labels: [
                            tr('Total', 'Total', 'المجموع'),
                            tr('En attente', 'Pending', 'قيد الانتظار'),
                            tr('Acceptées', 'Accepted', 'مقبولة'),
                          ],
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(18, 21, 18, 11),
                          child: Text(
                            tr('Mes demandes', 'My requests', 'طلباتي'),
                            style: const TextStyle(
                              color: Color(0xFF183C2D),
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: VolunteerApplicationFilters(
                          selectedFilter: selectedFilter,
                          filters: filters,
                          onChanged: (value) {
                            setState(() {
                              selectedFilter = value;
                            });
                          },
                        ),
                      ),
                    ],
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(18, 17, 18, 30),
                      sliver: filteredApplications.isEmpty
                          ? SliverToBoxAdapter(
                              child: VolunteerApplicationsEmptyState(
                                isFiltered: applications.isNotEmpty,
                                filteredMessage: tr(
                                  'Aucune candidature dans cette catégorie.',
                                  'No applications in this category.',
                                  'لا توجد طلبات في هذه الفئة.',
                                ),
                                emptyMessage: tr(
                                  'Vous n’avez pas encore de candidatures.',
                                  'You do not have any applications yet.',
                                  'ليس لديك طلبات مشاركة حتى الآن.',
                                ),
                                subtitle: tr(
                                  'Vos demandes de participation apparaîtront ici.',
                                  'Your activity applications will appear here.',
                                  'ستظهر طلبات المشاركة الخاصة بك هنا.',
                                ),
                              ),
                            )
                          : SliverList(
                              delegate: SliverChildBuilderDelegate((
                                context,
                                index,
                              ) {
                                return buildApplicationCard(
                                  filteredApplications[index],
                                );
                              }, childCount: filteredApplications.length),
                            ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
