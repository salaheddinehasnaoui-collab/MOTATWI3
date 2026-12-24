import 'package:flutter/material.dart';

import '../../models/association_model.dart';
import '../../theme/app_colors.dart';
import '../common/custom_card.dart';
import '../common/status_badge.dart';

class AdminAssociationCard extends StatelessWidget {
  final AssociationModel association;
  final VoidCallback? onTap;
  final VoidCallback? onVerify;
  final VoidCallback? onReject;

  const AdminAssociationCard({
    super.key,
    required this.association,
    this.onTap,
    this.onVerify,
    this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      margin: const EdgeInsets.only(bottom: 12),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: AppColors.primaryLight,
                child: Icon(
                  Icons.business_outlined,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  association.nom,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              StatusBadge(status: association.statut),
            ],
          ),
          if (association.description != null &&
              association.description!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              association.description!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 13,
              ),
            ),
          ],
          if (onVerify != null || onReject != null) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                if (onVerify != null)
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: onVerify,
                      icon: const Icon(Icons.check_circle_outline, size: 18),
                      label: const Text('Vérifier'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                if (onVerify != null && onReject != null)
                  const SizedBox(width: 8),
                if (onReject != null)
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onReject,
                      icon: const Icon(Icons.close, size: 18),
                      label: const Text('Refuser'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}