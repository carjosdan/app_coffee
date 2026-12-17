import 'package:app_coffee/models/kiosk_category.dart';
import 'package:flutter/material.dart';

class CategoryFilters extends StatelessWidget {
  final List<KioskCategory> categories;
  final int selectedCategory;
  final ValueChanged<int> onCategorySelected;
  final double height;
  final SizedBox boxWidth;
  final Widget Function(ValueChanged<int>, int, String, int) buildFilterChip;

  const CategoryFilters({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.onCategorySelected,
    required this.height,
    required this.boxWidth,
    required this.buildFilterChip,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, _) => boxWidth,
        itemBuilder: (_, index) {
          final category = categories[index];
          return buildFilterChip(
            onCategorySelected,
            selectedCategory,
            category.name,
            category.id,
          );
        },
      ),
    );
  }
}
