
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

class VolunteerFilterBar extends StatelessWidget {
  final TextEditingController? searchController;
  final ValueChanged<String>? onSearchChanged;
  final List<String> filters;
  final String selectedFilter;
  final ValueChanged<String>? onFilterChanged;
  final String hintText;

  const VolunteerFilterBar({
    super.key,
    this.searchController,
    this.onSearchChanged,
    this.filters = const [],
    this.selectedFilter = 'All',
    this.onFilterChanged,
    this.hintText = 'Search...',
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: searchController,
          onChanged: onSearchChanged,
          decoration: InputDecoration(
            hintText: hintText,
            prefixIcon: const Icon(
              Icons.search,
              color: AppColors.icon,
            ),
            filled: true,
            fillColor: AppColors.inputBackground,
            contentPadding: const EdgeInsets.symmetric(vertical: 13),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        if (filters.isNotEmpty) ...[
          const SizedBox(height: 13),
          SizedBox(
            height: 39,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: filters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final filter = filters[index];
                final selected = filter == selectedFilter;

                return ChoiceChip(
                  label: Text(filter),
                  selected: selected,
                  onSelected: (_) => onFilterChanged?.call(filter),
                  selectedColor: AppColors.primary,
                  backgroundColor: AppColors.surface,
                  side: BorderSide(
                    color: selected
                        ? AppColors.primary
                        : AppColors.border,
                  ),
                  labelStyle: TextStyle(
                    color: selected
                        ? Colors.white
                        : AppColors.secondaryText,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  showCheckmark: false,
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}
