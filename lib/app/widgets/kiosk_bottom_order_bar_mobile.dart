import 'package:app_coffee/app/constants/app_strings.dart';
import 'package:app_coffee/app/constants/app_styles.dart';
import 'package:app_coffee/models/format_euro.dart';
import 'package:flutter/material.dart';

class KioskBottomOrderBarMobile extends StatelessWidget {
  const KioskBottomOrderBarMobile({
    super.key,
    required this.itemCount,
    required this.total,
    required this.showingShoppingList,
    required this.onContinue,
  });

  final int itemCount;
  final double total;
  final bool showingShoppingList;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppStyles.surface,
        boxShadow: [
          BoxShadow(
            color: AppStyles.black,
            blurRadius: 12,
            offset: AppStyles.offset0m3,
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(Icons.shopping_bag_outlined, color: AppStyles.accent),
          AppStyles.sizeBoxwidth12,
          Expanded(
            child: Column(
              crossAxisAlignment: .start,
              mainAxisSize: .min,
              children: [
                const Text(
                  AppStrings.order,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  itemCount == 0
                      ? AppStrings.emptyCart
                      : '$itemCount ${itemCount == 1 ? AppStrings.article : AppStrings.articles} · ${formatEuro(total)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: AppStyles.text, fontSize: 12),
                ),
              ],
            ),
          ),
          AppStyles.sizeBoxwidth12,
          ElevatedButton(
            onPressed: itemCount == 0 && !showingShoppingList
                ? null
                : onContinue,
            child: Text(
              showingShoppingList
                  ? AppStrings.backMenu
                  : AppStrings.actionContinue,
            ),
          ),
        ],
      ),
    );
  }
}
