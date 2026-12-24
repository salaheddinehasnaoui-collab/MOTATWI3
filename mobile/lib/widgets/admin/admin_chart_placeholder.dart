import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../common/custom_card.dart';

class AdminChartPlaceholder extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? chart;
  final double height;

  const AdminChartPlaceholder({
    super.key,
    required this.title,
    this.subtitle,
    this.chart,
    this.height = 220,
  });

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 5),
            Text(
              subtitle!,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.secondaryText,
              ),
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            height: height,
            width: double.infinity,
            child: chart ??
                const Center(
                  child: Text(
                    'Aucune donnée disponible',
                    style: TextStyle(color: AppColors.secondaryText),
                  ),
                ),
          ),
        ],
      ),
    );
  }
}