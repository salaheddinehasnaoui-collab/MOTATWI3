
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../services/api_service.dart';
import '../../theme/app_colors.dart';

class AssociationAttendanceScreen extends StatefulWidget {
  final String selectedLanguage;

  const AssociationAttendanceScreen({
    super.key,
    this.selectedLanguage = 'Français',
  });

  @override
  State<AssociationAttendanceScreen> createState() =>
      _AssociationAttendanceScreenState();
}

class _AssociationAttendanceScreenState
    extends State<AssociationAttendanceScreen> {
  final MobileScannerController scannerController =
      MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: const [BarcodeFormat.qrCode],
  );

  final TextEditingController tokenController = TextEditingController();
  final TextEditingController hoursController = TextEditingController();

  bool isProcessing = false;

  Map<String, dynamic>? currentAttendance;
  String? errorMessage;
  String? successMessage;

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
  void dispose() {
    scannerController.dispose();
    tokenController.dispose();
    hoursController.dispose();
    super.dispose();
  }

  Future<void> handleDetection(BarcodeCapture capture) async {
    if (isProcessing || currentAttendance != null) return;

    for (final barcode in capture.barcodes) {
      final token = barcode.rawValue?.trim();

      if (token != null && token.isNotEmpty) {
        tokenController.text = token;
        await scanToken(token);
        return;
      }
    }
  }

  Future<void> scanToken([String? value]) async {
    final token = (value ?? tokenController.text).trim();

    if (token.isEmpty) {
      showError(
        tr(
          'Veuillez scanner un QR code valide.',
          'Please scan a valid QR code.',
          'يرجى مسح رمز QR صالح.',
        ),
      );
      return;
    }

    if (isProcessing) return;

    setState(() {
      isProcessing = true;
      errorMessage = null;
      successMessage = null;
    });

    try {
      await scannerController.stop();

      final response = await ApiService.post(
        'association/attendances/scan',
        {'qr_token': token},
      );

      if (!mounted) return;

      if (response['success'] == true) {
        final data = response['data'];
        final attendance = data is Map ? data['attendance'] : null;

        if (attendance is Map) {
          setState(() {
            currentAttendance = Map<String, dynamic>.from(attendance);
            successMessage = responseMessage(
              data,
              tr(
                'Présence enregistrée avec succès.',
                'Attendance registered successfully.',
                'تم تسجيل الحضور بنجاح.',
              ),
            );
            tokenController.clear();
          });
        } else {
          setState(() {
            successMessage = responseMessage(
              data,
              tr(
                'Présence enregistrée.',
                'Attendance registered.',
                'تم تسجيل الحضور.',
              ),
            );
          });
        }
      } else {
        showError(
          response['message']?.toString() ??
              tr(
                'Impossible de scanner ce QR code.',
                'Unable to scan this QR code.',
                'تعذر مسح رمز QR هذا.',
              ),
        );
      }
    } catch (e) {
      showError(
        tr(
          'Une erreur est survenue lors du scan.',
          'An error occurred while scanning.',
          'حدث خطأ أثناء المسح.',
        ),
      );
      debugPrint('QR scan error: $e');
    } finally {
      if (mounted) {
        setState(() => isProcessing = false);

        if (currentAttendance == null) {
          await scannerController.start();
        }
      }
    }
  }

  String responseMessage(dynamic data, String fallback) {
    if (data is Map && data['message'] != null) {
      return data['message'].toString();
    }
    return fallback;
  }

  Future<void> registerDeparture() async {
    final attendanceId = currentAttendance?['id'];

    if (attendanceId == null || isProcessing) return;

    setState(() {
      isProcessing = true;
      errorMessage = null;
      successMessage = null;
    });

    try {
      final response = await ApiService.put(
        'association/attendances/$attendanceId/departure',
        {},
      );

      if (!mounted) return;

      if (response['success'] == true) {
        final data = response['data'];
        final attendance = data is Map ? data['attendance'] : null;

        setState(() {
          if (attendance is Map) {
            currentAttendance = {
              ...currentAttendance!,
              ...Map<String, dynamic>.from(attendance),
            };
          } else {
            currentAttendance = {
              ...currentAttendance!,
              'statut': 'pending_validation',
            };
          }

          successMessage = responseMessage(
            data,
            tr(
              'Départ enregistré. Vous pouvez valider les heures.',
              'Departure recorded. You can now validate the hours.',
              'تم تسجيل المغادرة. يمكنك الآن المصادقة على الساعات.',
            ),
          );
        });
      } else {
        showError(
          response['message']?.toString() ??
              tr(
                'Impossible d’enregistrer le départ.',
                'Unable to register departure.',
                'تعذر تسجيل المغادرة.',
              ),
        );
      }
    } catch (e) {
      showError(
        tr(
          'Erreur lors de l’enregistrement du départ.',
          'Error recording departure.',
          'حدث خطأ أثناء تسجيل المغادرة.',
        ),
      );
      debugPrint('Departure error: $e');
    } finally {
      if (mounted) {
        setState(() => isProcessing = false);
      }
    }
  }

  Future<void> validateHours() async {
    final attendanceId = currentAttendance?['id'];
    final hours = double.tryParse(
      hoursController.text.trim().replaceAll(',', '.'),
    );

    if (attendanceId == null || isProcessing) return;

    if (hours == null || hours <= 0) {
      showError(
        tr(
          'Veuillez saisir un nombre d’heures valide.',
          'Please enter a valid number of hours.',
          'يرجى إدخال عدد ساعات صالح.',
        ),
      );
      return;
    }

    setState(() {
      isProcessing = true;
      errorMessage = null;
      successMessage = null;
    });

    try {
      final response = await ApiService.put(
        'association/attendances/$attendanceId/validate',
        {'heures_validees': hours},
      );

      if (!mounted) return;

      if (response['success'] == true) {
        final data = response['data'];
        final attendance = data is Map ? data['attendance'] : null;

        setState(() {
          if (attendance is Map) {
            currentAttendance = {
              ...currentAttendance!,
              ...Map<String, dynamic>.from(attendance),
            };
          } else {
            currentAttendance = {
              ...currentAttendance!,
              'statut': 'validated',
              'heures_validees': hours,
            };
          }

          successMessage = responseMessage(
            data,
            tr(
              'Heures de bénévolat validées avec succès.',
              'Volunteering hours validated successfully.',
              'تمت المصادقة على ساعات التطوع بنجاح.',
            ),
          );
        });
      } else {
        showError(
          response['message']?.toString() ??
              tr(
                'Impossible de valider les heures.',
                'Unable to validate the hours.',
                'تعذرت المصادقة على الساعات.',
              ),
        );
      }
    } catch (e) {
      showError(
        tr(
          'Erreur lors de la validation des heures.',
          'Error validating the hours.',
          'حدث خطأ أثناء المصادقة على الساعات.',
        ),
      );
      debugPrint('Validate hours error: $e');
    } finally {
      if (mounted) {
        setState(() => isProcessing = false);
      }
    }
  }

  void resetScanner() {
    setState(() {
      currentAttendance = null;
      errorMessage = null;
      successMessage = null;
      hoursController.clear();
      tokenController.clear();
    });

    scannerController.start();
  }

  void showError(String message) {
    if (!mounted) return;

    setState(() {
      errorMessage = message;
      successMessage = null;
    });
  }

  String get attendanceStatus {
    final status = currentAttendance?['statut']?.toString() ??
        currentAttendance?['status']?.toString() ??
        '';

    switch (status.toLowerCase()) {
      case 'present':
        return tr('Présent', 'Present', 'حاضر');
      case 'pending_validation':
        return tr(
          'En attente de validation',
          'Waiting for validation',
          'في انتظار المصادقة',
        );
      case 'validated':
        return tr('Validé', 'Validated', 'تمت المصادقة');
      default:
        return status.isEmpty ? '—' : status;
    }
  }

  bool get isValidated {
    final status = currentAttendance?['statut']?.toString() ??
        currentAttendance?['status']?.toString() ??
        '';
    return status.toLowerCase() == 'validated';
  }

  bool get canRegisterDeparture {
    final status = currentAttendance?['statut']?.toString() ??
        currentAttendance?['status']?.toString() ??
        '';
    return status.toLowerCase() == 'present';
  }

  bool get canValidateHours {
    final status = currentAttendance?['statut']?.toString() ??
        currentAttendance?['status']?.toString() ??
        '';
    return status.toLowerCase() == 'pending_validation';
  }

  @override
  Widget build(BuildContext context) {
    final fontFamily = isArabic ? 'Cairo' : 'Inter';

    return Theme(
      data: Theme.of(context).copyWith(
        textTheme: Theme.of(context).textTheme.apply(
              fontFamily: fontFamily,
            ),
        primaryTextTheme: Theme.of(context).primaryTextTheme.apply(
              fontFamily: fontFamily,
            ),
      ),
      child: Directionality(
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 20, 18, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (currentAttendance == null) ...[
                        _buildScannerInstructions(),
                        const SizedBox(height: 20),
                        _buildScanner(),
                        const SizedBox(height: 18),
                        _buildManualTokenEntry(),
                      ] else
                        _buildAttendanceDetails(),
                      if (errorMessage != null) ...[
                        const SizedBox(height: 14),
                        _buildMessage(errorMessage!, isError: true),
                      ],
                      if (successMessage != null) ...[
                        const SizedBox(height: 14),
                        _buildMessage(successMessage!),
                      ],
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

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 48, 22, 25),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF237A57),
            Color(0xFF18563D),
          ],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(25),
          bottomRight: Radius.circular(25),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.qr_code_scanner_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr(
                    'Gestion des présences',
                    'Attendance management',
                    'تدبير الحضور',
                  ),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  tr(
                    'Scannez et validez les présences.',
                    'Scan and validate volunteer attendance.',
                    'امسح رموز الحضور وصادق عليها.',
                  ),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          if (currentAttendance != null)
            IconButton(
              onPressed: isProcessing ? null : resetScanner,
              tooltip: tr('Nouveau scan', 'New scan', 'مسح جديد'),
              icon: const Icon(
                Icons.qr_code_scanner,
                color: Colors.white,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildScannerInstructions() {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE0ECE4)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.info_outline_rounded,
              color: AppColors.primary,
              size: 25,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Text(
              tr(
                'Scannez le QR code présenté par le bénévole pour enregistrer sa présence.',
                'Scan the QR code shown by the volunteer to register attendance.',
                'امسح رمز QR الذي يقدمه المتطوع لتسجيل حضوره.',
              ),
              style: const TextStyle(
                color: AppColors.darkGreen,
                fontSize: 13,
                height: 1.6,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScanner() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE0ECE4)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.045),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.camera_alt_outlined,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: 9),
              Text(
                tr('Scanner le QR code', 'Scan QR code', 'مسح رمز QR'),
                style: const TextStyle(
                  color: AppColors.darkGreen,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Container(
            height: 290,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                MobileScanner(
                  controller: scannerController,
                  onDetect: handleDetection,
                ),
                Center(
                  child: Container(
                    width: 210,
                    height: 210,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Colors.white,
                        width: 3,
                      ),
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 12,
                  left: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      tr(
                        'Placez le QR code dans le cadre',
                        'Place the QR code inside the frame',
                        'ضع رمز QR داخل الإطار',
                      ),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
                if (isProcessing)
                  Container(
                    color: Colors.black54,
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 7),
              Text(
                tr(
                  'Caméra prête à scanner',
                  'Camera ready to scan',
                  'الكاميرا جاهزة للمسح',
                ),
                style: const TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildManualTokenEntry() {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sectionTitle(
            Icons.keyboard_outlined,
            tr('Saisie manuelle', 'Manual entry', 'إدخال يدوي'),
          ),
          const SizedBox(height: 8),
          Text(
            tr(
              'Vous pouvez également saisir le token QR manuellement.',
              'You can also enter the QR token manually.',
              'يمكنك أيضاً إدخال رمز QR يدوياً.',
            ),
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 12,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 15),
          TextField(
            controller: tokenController,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => scanToken(),
            decoration: _inputDecoration(
              hint: tr('Token QR', 'QR token', 'رمز QR'),
              icon: Icons.qr_code_2,
            ),
          ),
          const SizedBox(height: 14),
          _primaryButton(
            onPressed: isProcessing ? null : () => scanToken(),
            icon: Icons.check_circle_outline,
            label: tr(
              'Enregistrer la présence',
              'Register attendance',
              'تسجيل الحضور',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceDetails() {
    final attendance = currentAttendance!;
    final activity = attendance['activity'];

    final activityTitle = activity is Map
        ? activity['titre'] ?? activity['title'] ?? activity['nom']
        : activity;

    final volunteerName = attendance['volunteer'] is Map
        ? (attendance['volunteer']['nom'] ??
            attendance['volunteer']['name'])
        : null;

    final validatedHours = attendance['heures_validees']?.toString();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildCard(
          child: Column(
            children: [
              Container(
                width: 66,
                height: 66,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.10),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isValidated
                      ? Icons.verified_rounded
                      : Icons.how_to_reg_rounded,
                  color: AppColors.primary,
                  size: 35,
                ),
              ),
              const SizedBox(height: 13),
              Text(
                tr(
                  'Présence enregistrée',
                  'Attendance registered',
                  'تم تسجيل الحضور',
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkGreen,
                ),
              ),
              const SizedBox(height: 7),
              _statusBadge(),
              const SizedBox(height: 20),
              const Divider(color: Color(0xFFE8EEE9)),
              _detailRow(
                tr('ID présence', 'Attendance ID', 'رقم الحضور'),
                attendance['id']?.toString() ?? '—',
                Icons.tag,
              ),
              if (activityTitle != null)
                _detailRow(
                  tr('Activité', 'Activity', 'النشاط'),
                  activityTitle.toString(),
                  Icons.volunteer_activism_outlined,
                ),
              if (volunteerName != null)
                _detailRow(
                  tr('Bénévole', 'Volunteer', 'المتطوع'),
                  volunteerName.toString(),
                  Icons.person_outline,
                ),
              _detailRow(
                tr('Statut', 'Status', 'الحالة'),
                attendanceStatus,
                Icons.info_outline,
              ),
              if (validatedHours != null)
                _detailRow(
                  tr(
                    'Heures validées',
                    'Validated hours',
                    'الساعات المصادق عليها',
                  ),
                  '$validatedHours h',
                  Icons.schedule,
                ),
            ],
          ),
        ),
        if (canRegisterDeparture) ...[
          const SizedBox(height: 16),
          _buildCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _sectionTitle(
                  Icons.logout,
                  tr(
                    'Enregistrer le départ',
                    'Register departure',
                    'تسجيل المغادرة',
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  tr(
                    'Confirmez le départ du bénévole pour passer à la validation des heures.',
                    'Confirm the volunteer departure to proceed with hour validation.',
                    'أكد مغادرة المتطوع للانتقال إلى المصادقة على الساعات.',
                  ),
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 15),
                _primaryButton(
                  onPressed: isProcessing ? null : registerDeparture,
                  icon: Icons.logout,
                  label: tr(
                    'Enregistrer le départ',
                    'Register departure',
                    'تسجيل المغادرة',
                  ),
                ),
              ],
            ),
          ),
        ],
        if (canValidateHours) ...[
          const SizedBox(height: 16),
          _buildCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _sectionTitle(
                  Icons.verified_outlined,
                  tr(
                    'Valider les heures',
                    'Validate hours',
                    'المصادقة على الساعات',
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  tr(
                    'Saisissez le nombre d’heures de bénévolat à valider.',
                    'Enter the number of volunteering hours to validate.',
                    'أدخل عدد ساعات التطوع المراد المصادقة عليها.',
                  ),
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: hoursController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: _inputDecoration(
                    hint: tr(
                      'Nombre d’heures',
                      'Number of hours',
                      'عدد الساعات',
                    ),
                    icon: Icons.schedule,
                    suffix: 'h',
                  ),
                ),
                const SizedBox(height: 14),
                _primaryButton(
                  onPressed: isProcessing ? null : validateHours,
                  icon: Icons.verified,
                  label: tr(
                    'Confirmer les heures',
                    'Confirm hours',
                    'تأكيد الساعات',
                  ),
                ),
              ],
            ),
          ),
        ],
        if (isValidated) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.09),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.20),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.verified,
                  color: AppColors.primary,
                  size: 25,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    tr(
                      'Cette présence est validée.',
                      'This attendance has been validated.',
                      'تمت المصادقة على هذا الحضور.',
                    ),
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 18),
        OutlinedButton.icon(
          onPressed: isProcessing ? null : resetScanner,
          icon: const Icon(Icons.qr_code_scanner),
          label: Text(
            tr(
              'Scanner un autre QR code',
              'Scan another QR code',
              'مسح رمز QR آخر',
            ),
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary,
            side: const BorderSide(color: AppColors.primary),
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(13),
            ),
          ),
        ),
      ],
    );
  }

  Widget _statusBadge() {
    final color = isValidated
        ? AppColors.primary
        : canValidateHours
            ? AppColors.accent
            : AppColors.primary;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        attendanceStatus,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5EEE7)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _sectionTitle(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 21),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: AppColors.darkGreen,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    String? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: AppColors.secondaryText, size: 21),
      suffixText: suffix,
      filled: true,
      fillColor: const Color(0xFFF8FAF8),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: Color(0xFFE0EAE2)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: Color(0xFFE0EAE2)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: AppColors.primary,
          width: 1.5,
        ),
      ),
    );
  }

  Widget _primaryButton({
    required VoidCallback? onPressed,
    required IconData icon,
    required String label,
  }) {
    return SizedBox(
      height: 49,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: isProcessing
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Icon(icon, size: 19),
        label: Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.5),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: AppColors.secondaryText,
            size: 19,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: AppColors.darkGreen,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessage(String message, {bool isError = false}) {
    final color = isError ? AppColors.error : AppColors.primary;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: color.withValues(alpha: 0.18),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isError ? Icons.error_outline : Icons.check_circle_outline,
            color: color,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
