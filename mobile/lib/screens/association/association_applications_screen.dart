
import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../../theme/app_colors.dart';

class AssociationApplicationsScreen extends StatefulWidget {
  final String selectedLanguage;

  const AssociationApplicationsScreen({
    super.key,
    this.selectedLanguage = 'Français',
  });

  @override
  State<AssociationApplicationsScreen> createState() =>
      _AssociationApplicationsScreenState();
}

class _AssociationApplicationsScreenState
    extends State<AssociationApplicationsScreen> {
  bool isLoading = true;
  bool isProcessing = false;

  List<Map<String, dynamic>> applications = [];

  String selectedFilter = 'all';
  String searchQuery = '';

  bool get isArabic => widget.selectedLanguage == 'العربية';

  String tr(String fr, String en, String ar) {
    switch (widget.selectedLanguage) {
      case 'English':
        return en;
      case 'العربية':
        return ar;
      default:
        return fr;
    }
  }

  @override
  void initState() {
    super.initState();
    loadApplications();
  }

  Map<String, dynamic> asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return {};
  }

  List<Map<String, dynamic>> extractApplications(dynamic response) {
    final data = asMap(response);
    final value = data['applications'];

    if (value is List) {
      return value.map((e) => asMap(e)).toList();
    }

    final pagination = asMap(value);
    final items = pagination['data'];

    if (items is List) {
      return items.map((e) => asMap(e)).toList();
    }

    return [];
  }

  Future<void> loadApplications() async {
    if (mounted) {
      setState(() => isLoading = true);
    }

    try {
      final response = await ApiService.get('association/applications');

      if (!mounted) return;

      if (response['success'] == true) {
        applications = extractApplications(response['data']);
      } else {
        showMessage(
          response['message']?.toString() ??
              tr(
                'Impossible de charger les candidatures.',
                'Unable to load applications.',
                'تعذر تحميل الترشيحات.',
              ),
          isError: true,
        );
      }
    } catch (e) {
      if (!mounted) return;

      showMessage(
        tr(
          'Erreur de connexion au serveur.',
          'Server connection error.',
          'خطأ في الاتصال بالخادم.',
        ),
        isError: true,
      );
    }

    if (!mounted) return;
    setState(() => isLoading = false);
  }

  String getStatus(Map<String, dynamic> application) {
    return (application['statut'] ??
            application['status'] ??
            'pending')
        .toString()
        .toLowerCase();
  }

  String statusLabel(String status) {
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
        return status;
    }
  }

  Color statusColor(String status) {
    switch (status) {
      case 'pending':
        return AppColors.accent;
      case 'accepted':
        return AppColors.primary;
      case 'rejected':
      case 'cancelled':
        return AppColors.error;
      default:
        return AppColors.secondaryText;
    }
  }

  String volunteerName(Map<String, dynamic> application) {
    final volunteer = asMap(application['volunteer']);
    final user = asMap(volunteer['user']);

    final source = user.isNotEmpty ? user : volunteer;

    final firstName = source['prenom']?.toString() ?? '';
    final lastName = source['nom']?.toString() ?? '';

    final fullName = '$firstName $lastName'.trim();

    if (fullName.isNotEmpty) return fullName;

    return source['name']?.toString() ??
        source['nom_complet']?.toString() ??
        tr('Volontaire', 'Volunteer', 'متطوع');
  }

  String activityTitle(Map<String, dynamic> application) {
    final activity = asMap(application['activity']);

    return activity['titre']?.toString() ??
        activity['title']?.toString() ??
        tr('Activité inconnue', 'Unknown activity', 'نشاط غير معروف');
  }

  String volunteerEmail(Map<String, dynamic> application) {
    final volunteer = asMap(application['volunteer']);
    final user = asMap(volunteer['user']);

    return user['email']?.toString() ??
        volunteer['email']?.toString() ??
        tr('Non renseigné', 'Not provided', 'غير متوفر');
  }

  String volunteerPhone(Map<String, dynamic> application) {
    final volunteer = asMap(application['volunteer']);
    final user = asMap(volunteer['user']);

    return user['telephone']?.toString() ??
        user['phone']?.toString() ??
        volunteer['telephone']?.toString() ??
        tr('Non renseigné', 'Not provided', 'غير متوفر');
  }

  String formatDate(dynamic value) {
    if (value == null) {
      return tr('Non renseignée', 'Not provided', 'غير محدد');
    }

    final date = DateTime.tryParse(value.toString());

    if (date == null) return value.toString();

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  List<Map<String, dynamic>> get filteredApplications {
    return applications.where((application) {
      final status = getStatus(application);

      final matchesFilter =
          selectedFilter == 'all' || status == selectedFilter;

      final name = volunteerName(application).toLowerCase();
      final activity = activityTitle(application).toLowerCase();
      final query = searchQuery.toLowerCase();

      final matchesSearch =
          name.contains(query) || activity.contains(query);

      return matchesFilter && matchesSearch;
    }).toList();
  }

  int countStatus(String status) {
    return applications
        .where((application) => getStatus(application) == status)
        .length;
  }

  Future<void> updateApplicationStatus(
    Map<String, dynamic> application,
    String action,
  ) async {
    if (isProcessing) return;

    final id = application['id'];

    if (id == null) {
      showMessage(
        tr(
          'Identifiant de candidature introuvable.',
          'Application ID not found.',
          'لم يتم العثور على رقم الترشيح.',
        ),
        isError: true,
      );
      return;
    }

    final isAccept = action == 'accept';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            isAccept
                ? tr(
                    'Accepter la candidature ?',
                    'Accept application?',
                    'قبول الترشيح؟',
                  )
                : tr(
                    'Refuser la candidature ?',
                    'Reject application?',
                    'رفض الترشيح؟',
                  ),
          ),
          content: Text(
            isAccept
                ? tr(
                    'Voulez-vous accepter la candidature de ${volunteerName(application)} ?',
                    'Do you want to accept ${volunteerName(application)}\'s application?',
                    'هل تريد قبول ترشيح ${volunteerName(application)}؟',
                  )
                : tr(
                    'Voulez-vous refuser la candidature de ${volunteerName(application)} ?',
                    'Do you want to reject ${volunteerName(application)}\'s application?',
                    'هل تريد رفض ترشيح ${volunteerName(application)}؟',
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(tr('Retour', 'Back', 'رجوع')),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    isAccept ? AppColors.primary : AppColors.error,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(
                isAccept
                    ? tr('Accepter', 'Accept', 'قبول')
                    : tr('Refuser', 'Reject', 'رفض'),
              ),
            ),
          ],
        ),
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => isProcessing = true);

    try {
      final response = await ApiService.put(
        'association/applications/$id/$action',
        {},
      );

      if (!mounted) return;

      setState(() => isProcessing = false);

      if (response['success'] == true) {
        showMessage(
          isAccept
              ? tr(
                  'Candidature acceptée avec succès.',
                  'Application accepted successfully.',
                  'تم قبول الترشيح بنجاح.',
                )
              : tr(
                  'Candidature refusée avec succès.',
                  'Application rejected successfully.',
                  'تم رفض الترشيح بنجاح.',
                ),
        );

        await loadApplications();
      } else {
        showMessage(
          response['message']?.toString() ??
              tr(
                'Une erreur est survenue.',
                'An error occurred.',
                'حدث خطأ.',
              ),
          isError: true,
        );
      }
    } catch (e) {
      if (!mounted) return;

      setState(() => isProcessing = false);

      showMessage(
        tr(
          'Erreur de connexion au serveur.',
          'Server connection error.',
          'خطأ في الاتصال بالخادم.',
        ),
        isError: true,
      );
    }
  }

  Future<void> showApplicationDetails(
    Map<String, dynamic> application,
  ) async {
    final id = application['id'];

    Map<String, dynamic> details = application;

    if (id != null) {
      try {
        final response =
            await ApiService.get('association/applications/$id');

        if (!mounted) return;

        if (response['success'] == true) {
          final data = asMap(response['data']);
          final result = asMap(data['application']);

          if (result.isNotEmpty) {
            details = result;
          }
        }
      } catch (e) {
        debugPrint('Application details error: $e');
      }
    }

    if (!mounted) return;

    final status = getStatus(details);
    final isPending = status == 'pending';

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return Theme(
          data: Theme.of(context).copyWith(
            textTheme: Theme.of(context).textTheme.apply(
                  fontFamily: isArabic ? 'Cairo' : 'Inter',
                ),
            primaryTextTheme:
                Theme.of(context).primaryTextTheme.apply(
                      fontFamily: isArabic ? 'Cairo' : 'Inter',
                    ),
          ),
          child: Directionality(
            textDirection:
                isArabic ? TextDirection.rtl : TextDirection.ltr,
            child: AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Text(
                tr(
                  'Détails de la candidature',
                  'Application details',
                  'تفاصيل الترشيح',
                ),
              ),
              content: SizedBox(
                width: 450,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Center(
                        child: CircleAvatar(
                          radius: 32,
                          backgroundColor:
                              AppColors.primary.withValues(alpha: 0.12),
                          child: const Icon(
                            Icons.person,
                            size: 34,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: Text(
                          volunteerName(details),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkGreen,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: Chip(
                          label: Text(statusLabel(status)),
                          backgroundColor:
                              statusColor(status).withValues(alpha: 0.12),
                          labelStyle: TextStyle(
                            color: statusColor(status),
                            fontWeight: FontWeight.w600,
                          ),
                          side: BorderSide.none,
                        ),
                      ),
                      const Divider(height: 28),
                      detailRow(
                        Icons.email_outlined,
                        tr('Email', 'Email', 'البريد الإلكتروني'),
                        volunteerEmail(details),
                      ),
                      detailRow(
                        Icons.phone_outlined,
                        tr('Téléphone', 'Phone', 'الهاتف'),
                        volunteerPhone(details),
                      ),
                      detailRow(
                        Icons.event_outlined,
                        tr('Activité', 'Activity', 'النشاط'),
                        activityTitle(details),
                      ),
                      detailRow(
                        Icons.calendar_today_outlined,
                        tr(
                          'Date de candidature',
                          'Application date',
                          'تاريخ الترشيح',
                        ),
                        formatDate(
                          details['created_at'] ??
                              details['date_candidature'],
                        ),
                      ),
                      if (details['message'] != null &&
                          details['message'].toString().isNotEmpty)
                        detailRow(
                          Icons.message_outlined,
                          tr('Message', 'Message', 'الرسالة'),
                          details['message'].toString(),
                        ),
                    ],
                  ),
                ),
              ),
              actions: [
                if (isPending) ...[
                  TextButton(
                    onPressed: isProcessing
                        ? null
                        : () {
                            Navigator.pop(dialogContext);
                            updateApplicationStatus(details, 'reject');
                          },
                    child: Text(
                      tr('Refuser', 'Reject', 'رفض'),
                      style: const TextStyle(color: AppColors.error),
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: isProcessing
                        ? null
                        : () {
                            Navigator.pop(dialogContext);
                            updateApplicationStatus(details, 'accept');
                          },
                    child: Text(tr('Accepter', 'Accept', 'قبول')),
                  ),
                ] else
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: Text(tr('Fermer', 'Close', 'إغلاق')),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 19,
            color: AppColors.primary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildFilter(String value, String label, int count) {
    final selected = selectedFilter == value;

    return ChoiceChip(
      selected: selected,
      label: Text('$label ($count)'),
      selectedColor: AppColors.primary.withValues(alpha: 0.14),
      backgroundColor: Colors.white,
      labelStyle: TextStyle(
        color: selected
            ? AppColors.primary
            : AppColors.secondaryText,
        fontWeight: selected ? FontWeight.bold : FontWeight.normal,
      ),
      side: BorderSide(
        color: selected
            ? AppColors.primary
            : Colors.grey.shade300,
      ),
      onSelected: (_) {
        setState(() => selectedFilter = value);
      },
    );
  }

  Widget buildApplicationCard(
    Map<String, dynamic> application,
  ) {
    final status = getStatus(application);
    final isPending = status == 'pending';

    return Card(
      surfaceTintColor: Colors.white,
      clipBehavior: Clip.antiAlias,
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: Colors.grey.withAlpha(25),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => showApplicationDetails(application),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor:
                        AppColors.primary.withValues(alpha: 0.12),
                    child: const Icon(
                      Icons.person_outline,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          volunteerName(application),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: AppColors.darkGreen,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          activityTitle(application),
                          style: const TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    color: AppColors.secondaryText,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 15,
                    color: AppColors.secondaryText,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      formatDate(
                        application['created_at'] ??
                            application['date_candidature'],
                      ),
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color:
                          statusColor(status).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      statusLabel(status),
                      style: TextStyle(
                        color: statusColor(status),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              if (isPending) ...[
                const Divider(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: isProcessing
                            ? null
                            : () => updateApplicationStatus(
                                  application,
                                  'reject',
                                ),
                        icon: const Icon(Icons.close, size: 18),
                        label: Text(
                          tr('Refuser', 'Reject', 'رفض'),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                          side: const BorderSide(
                            color: AppColors.error,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: isProcessing
                            ? null
                            : () => updateApplicationStatus(
                                  application,
                                  'accept',
                                ),
                        icon: const Icon(Icons.check, size: 18),
                        label: Text(
                          tr('Accepter', 'Accept', 'قبول'),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void showMessage(String message, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            isError ? AppColors.error : AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget statCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.grey.withAlpha(25),
        ),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: AppColors.darkGreen,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 27),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF18563D),
            Color(0xFF237A57),
          ],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(26),
          bottomRight: Radius.circular(26),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr(
                    'Candidatures',
                    'Applications',
                    'الترشيحات',
                  ),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  tr(
                    'Consultez et gérez les demandes des volontaires.',
                    'Review and manage volunteer applications.',
                    'اطلع على طلبات المتطوعين وقم بإدارتها.',
                  ),
                  style: TextStyle(
                    color: Colors.white.withAlpha(220),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Material(
            color: Colors.white.withAlpha(30),
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              onTap: isLoading ? null : loadApplications,
              borderRadius: BorderRadius.circular(14),
              child: const SizedBox(
                width: 46,
                height: 46,
                child: Icon(
                  Icons.refresh_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildEmptyState(bool noApplications) {
    return Padding(
      padding: const EdgeInsets.only(top: 55),
      child: Column(
        children: [
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha(15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.inbox_outlined,
              size: 45,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            noApplications
                ? tr(
                    'Aucune candidature pour le moment.',
                    'No applications yet.',
                    'لا توجد ترشيحات حالياً.',
                  )
                : tr(
                    'Aucun résultat trouvé.',
                    'No results found.',
                    'لم يتم العثور على نتائج.',
                  ),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.darkGreen,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = filteredApplications;

    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            buildHeader(),
            Expanded(
              child: isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: loadApplications,
                      color: AppColors.primary,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(
                          16,
                          20,
                          16,
                          25,
                        ),
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: statCard(
                                  tr('Total', 'Total', 'المجموع'),
                                  applications.length.toString(),
                                  Icons.people_outline,
                                  AppColors.primary,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: statCard(
                                  tr(
                                    'En attente',
                                    'Pending',
                                    'قيد الانتظار',
                                  ),
                                  countStatus('pending').toString(),
                                  Icons.hourglass_empty,
                                  AppColors.accent,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: statCard(
                                  tr(
                                    'Acceptées',
                                    'Accepted',
                                    'مقبولة',
                                  ),
                                  countStatus('accepted').toString(),
                                  Icons.check_circle_outline,
                                  AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 22),
                          Text(
                            tr(
                              'Rechercher',
                              'Search',
                              'البحث',
                            ),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.darkGreen,
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            onChanged: (value) {
                              setState(() => searchQuery = value);
                            },
                            decoration: InputDecoration(
                              hintText: tr(
                                'Rechercher un volontaire ou une activité',
                                'Search volunteer or activity',
                                'ابحث عن متطوع أو نشاط',
                              ),
                              prefixIcon: const Icon(
                                Icons.search,
                                color: AppColors.primary,
                              ),
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding:
                                  const EdgeInsets.symmetric(vertical: 15),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(
                                  color: Colors.grey.withAlpha(35),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            tr(
                              'Filtrer par statut',
                              'Filter by status',
                              'تصفية حسب الحالة',
                            ),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.darkGreen,
                            ),
                          ),
                          const SizedBox(height: 10),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                buildFilter(
                                  'all',
                                  tr('Toutes', 'All', 'الكل'),
                                  applications.length,
                                ),
                                const SizedBox(width: 8),
                                buildFilter(
                                  'pending',
                                  tr(
                                    'En attente',
                                    'Pending',
                                    'قيد الانتظار',
                                  ),
                                  countStatus('pending'),
                                ),
                                const SizedBox(width: 8),
                                buildFilter(
                                  'accepted',
                                  tr(
                                    'Acceptées',
                                    'Accepted',
                                    'مقبولة',
                                  ),
                                  countStatus('accepted'),
                                ),
                                const SizedBox(width: 8),
                                buildFilter(
                                  'rejected',
                                  tr(
                                    'Refusées',
                                    'Rejected',
                                    'مرفوضة',
                                  ),
                                  countStatus('rejected'),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  tr(
                                    'Liste des candidatures',
                                    'Applications list',
                                    'قائمة الترشيحات',
                                  ),
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.darkGreen,
                                  ),
                                ),
                              ),
                              Text(
                                '${filtered.length} ${tr('résultat(s)', 'result(s)', 'نتيجة')}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.secondaryText,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          if (filtered.isEmpty)
                            buildEmptyState(applications.isEmpty)
                          else
                            ...filtered.map(buildApplicationCard),
                          if (isProcessing) ...[
                            const SizedBox(height: 12),
                            const Center(
                              child: CircularProgressIndicator(
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
