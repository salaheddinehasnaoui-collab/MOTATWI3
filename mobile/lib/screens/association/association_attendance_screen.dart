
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
  bool isScannerPaused = false;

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
        final attendance = data is Map
            ? data['attendance']
            : null;

        if (attendance is Map) {
          setState(() {
            currentAttendance =
            Map<String, dynamic>.from(attendance);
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
        setState(() {
          isProcessing = false;
        });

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
        final attendance = data is Map
            ? data['attendance']
            : null;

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
        final attendance = data is Map
            ? data['attendance']
            : null;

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
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          elevation: 0,
          scrolledUnderElevation: 0,
          foregroundColor: Colors.white,
          backgroundColor: AppColors.primary,
          title: Text(
            tr(
              'Gestion des présences',
              'Attendance management',
              'تدبير الحضور',
            ),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildIntroCard(),
              const SizedBox(height: 18),
              if (currentAttendance == null) ...[
                _buildScanner(),
                const SizedBox(height: 16),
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
    ),
    );
  }

  Widget _buildIntroCard() {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.qr_code_scanner,
            color: Colors.white,
            size: 38,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              tr(
                'Scannez le QR code présenté par le bénévole pour enregistrer sa présence.',
                'Scan the QR code shown by the volunteer to register attendance.',
                'امسح رمز QR الذي يقدمه المتطوع لتسجيل حضوره.',
              ),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScanner() {
    return Container(
      height: 300,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(18),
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
    );
  }

  Widget _buildManualTokenEntry() {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              tr(
                'Saisie manuelle',
                'Manual entry',
                'إدخال يدوي',
              ),
              style: const TextStyle(
                color: AppColors.darkGreen,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: tokenController,
              decoration: InputDecoration(
                hintText: tr(
                  'Token QR',
                  'QR token',
                  'رمز QR',
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: isProcessing ? null : () => scanToken(),
              icon: const Icon(Icons.check),
              label: Text(
                tr(
                  'Enregistrer la présence',
                  'Register attendance',
                  'تسجيل الحضور',
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 13),
              ),
            ),
          ],
        ),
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

    final validatedHours =
    attendance['heures_validees']?.toString();

    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(
              Icons.verified_user_outlined,
              color: AppColors.primary,
              size: 45,
            ),
            const SizedBox(height: 12),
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
            const SizedBox(height: 18),
            _detailRow(
              tr('ID présence', 'Attendance ID', 'رقم الحضور'),
              attendance['id']?.toString() ?? '—',
            ),
            if (activityTitle != null)
              _detailRow(
                tr('Activité', 'Activity', 'النشاط'),
                activityTitle.toString(),
              ),
            if (volunteerName != null)
              _detailRow(
                tr('Bénévole', 'Volunteer', 'المتطوع'),
                volunteerName.toString(),
              ),
            _detailRow(
              tr('Statut', 'Status', 'الحالة'),
              attendanceStatus,
            ),
            if (validatedHours != null)
              _detailRow(
                tr(
                  'Heures validées',
                  'Validated hours',
                  'الساعات المصادق عليها',
                ),
                validatedHours,
              ),
            const SizedBox(height: 18),
            if (canRegisterDeparture)
              ElevatedButton.icon(
                onPressed:
                isProcessing ? null : registerDeparture,
                icon: const Icon(Icons.logout),
                label: Text(
                  tr(
                    'Enregistrer le départ',
                    'Register departure',
                    'تسجيل المغادرة',
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            if (canValidateHours) ...[
              Text(
                tr(
                  'Valider les heures de bénévolat',
                  'Validate volunteering hours',
                  'المصادقة على ساعات التطوع',
                ),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkGreen,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: hoursController,
                keyboardType:
                const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  hintText: tr(
                    'Nombre d’heures',
                    'Number of hours',
                    'عدد الساعات',
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  suffixText: 'h',
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed:
                isProcessing ? null : validateHours,
                icon: const Icon(Icons.verified),
                label: Text(
                  tr(
                    'Confirmer les heures',
                    'Confirm hours',
                    'تأكيد الساعات',
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],
            if (isValidated)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  tr(
                    'Cette présence est validée.',
                    'This attendance has been validated.',
                    'تمت المصادقة على هذا الحضور.',
                  ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            const SizedBox(height: 14),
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
                padding: const EdgeInsets.symmetric(vertical: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 12),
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
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        message,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
