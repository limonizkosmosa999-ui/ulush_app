import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../models/category_item.dart';

/// Горизонтальный список текстовых фильтров.
class CategoryFilter extends StatelessWidget {
  final List<CategoryItem> categories;
  final String? selectedCategoryId;
  final ValueChanged<String?> onCategorySelected;
  final String allLabel;

  const CategoryFilter({
    super.key,
    required this.categories,
    required this.selectedCategoryId,
    required this.onCategorySelected,
    this.allLabel = 'All',
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36.0,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
        scrollDirection: Axis.horizontal,
        itemCount: categories.length + 1,
        separatorBuilder: (context, index) =>
            const SizedBox(width: AppSizes.p6),
        itemBuilder: (context, index) {
          final isAll = index == 0;
          final category = isAll ? null : categories[index - 1];
          final isSelected = isAll
              ? selectedCategoryId == null
              : selectedCategoryId == category!.id;

          return Material(
            color: isSelected ? AppColors.ink : AppColors.card,
            borderRadius: BorderRadius.circular(AppSizes.pillRadius),
            child: InkWell(
              onTap: () => onCategorySelected(isAll ? null : category!.id),
              borderRadius: BorderRadius.circular(AppSizes.pillRadius),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.p12,
                  vertical: AppSizes.p8,
                ),
                child: Text(
                  isAll ? allLabel : category!.title,
                  softWrap: false,
                  style: AppTextStyles.chip.copyWith(
                    color: isSelected ? AppColors.white : AppColors.ink,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
