import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

class VolunteerApplicationsHeader extends StatelessWidget {
  final String badge;
  final String title;
  final String subtitle;
  final String refreshTooltip;
  final bool isLoading;
  final VoidCallback onRefresh;

  const VolunteerApplicationsHeader({
    super.key,
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.refreshTooltip,
    required this.isLoading,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final safeTop = MediaQuery.of(context).padding.top;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(22, safeTop + 16, 22, 27),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF237A57), Color(0xFF18563D)],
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
                      badge,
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
                    onPressed: isLoading ? null : onRefresh,
                    tooltip: refreshTooltip,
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
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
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
}

class VolunteerApplicationStatistics extends StatelessWidget {
  final int total;
  final int pending;
  final int accepted;
  final List<String> labels;

  const VolunteerApplicationStatistics({
    super.key,
    required this.total,
    required this.pending,
    required this.accepted,
    required this.labels,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 4),
      child: Row(
        children: [
          Expanded(
            child: _StatCard(
              count: total,
              label: labels[0],
              icon: Icons.assignment_outlined,
              color: const Color(0xFF237A57),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: _StatCard(
              count: pending,
              label: labels[1],
              icon: Icons.hourglass_top_rounded,
              color: const Color(0xFFE09A36),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: _StatCard(
              count: accepted,
              label: labels[2],
              icon: Icons.check_circle_outline_rounded,
              color: const Color(0xFF237A57),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final int count;
  final String label;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.count,
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 8),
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
}

class VolunteerApplicationFilters extends StatelessWidget {
  final String selectedFilter;
  final List<Map<String, String>> filters;
  final ValueChanged<String> onChanged;

  const VolunteerApplicationFilters({
    super.key,
    required this.selectedFilter,
    required this.filters,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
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
            onSelected: (_) => onChanged(id),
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
}

class VolunteerApplicationCard extends StatelessWidget {
  final String title;
  final String associationName;
  final String applicationDate;
  final String statusLabel;
  final String statusText;
  final Color statusColor;
  final bool canCancel;
  final bool isAccepted;
  final bool isGeneratingQr;
  final bool isCancelling;
  final String qrButtonLabel;
  final String cancelButtonLabel;
  final VoidCallback onShowQr;
  final VoidCallback onCancel;

  const VolunteerApplicationCard({
    super.key,
    required this.title,
    required this.associationName,
    required this.applicationDate,
    required this.statusLabel,
    required this.statusText,
    required this.statusColor,
    required this.canCancel,
    required this.isAccepted,
    required this.isGeneratingQr,
    required this.isCancelling,
    required this.qrButtonLabel,
    required this.cancelButtonLabel,
    required this.onShowQr,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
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
                      title,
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
                            associationName,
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
          Container(height: 1, color: const Color(0xFFEEF1EE)),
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
                  '$applicationDate : $statusLabel',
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
                '$statusText :',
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
                  color: statusColor.withValues(alpha: 0.11),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  statusLabel,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          if (isAccepted) ...[
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: isGeneratingQr ? null : onShowQr,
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
                label: Text(qrButtonLabel),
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
                onPressed: isCancelling ? null : onCancel,
                icon: const Icon(Icons.cancel_outlined, size: 18),
                label: Text(cancelButtonLabel),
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
}

class VolunteerApplicationsEmptyState extends StatelessWidget {
  final bool isFiltered;
  final String filteredMessage;
  final String emptyMessage;
  final String subtitle;

  const VolunteerApplicationsEmptyState({
    super.key,
    required this.isFiltered,
    required this.filteredMessage,
    required this.emptyMessage,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 45),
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
            isFiltered ? filteredMessage : emptyMessage,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF183C2D),
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            subtitle,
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
}

class VolunteerApplicationsErrorState extends StatelessWidget {
  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  const VolunteerApplicationsErrorState({
    super.key,
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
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
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xFF77827B),
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: ElevatedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: Text(retryLabel),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}