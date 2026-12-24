
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../common/custom_card.dart';

class VolunteerQrCard extends StatelessWidget {
  final Widget qrWidget;
  final String title;
  final String? description;
  final String? activityName;
  final VoidCallback? onSave;
  final VoidCallback? onClose;

  const VolunteerQrCard({
    super.key,
    required this.qrWidget,
    this.title = 'Your attendance QR Code',
    this.description,
    this.activityName,
    this.onSave,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(
                Icons.qr_code_2,
                color: AppColors.primary,
                size: 25,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              if (onClose != null)
                IconButton(
                  onPressed: onClose,
                  icon: const Icon(Icons.close),
                ),
            ],
          ),
          if (activityName != null) ...[
            const SizedBox(height: 8),
            Text(
              activityName!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 13,
              ),
            ),
          ],
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: AppColors.border),
            ),
            child: qrWidget,
          ),
          if (description != null) ...[
            const SizedBox(height: 15),
            Text(
              description!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 12,
              ),
            ),
          ],
          if (onSave != null) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onSave,
                icon: const Icon(Icons.download_outlined),
                label: const Text('Save QR Code'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
