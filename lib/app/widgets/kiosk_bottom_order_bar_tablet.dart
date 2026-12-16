import 'package:app_coffee/app/constants/app_strings.dart';
import 'package:app_coffee/app/constants/app_styles.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app_coffee/models/format_euro.dart';
import 'package:flutter/material.dart';

class KioskBottomOrderBarTablet extends ConsumerWidget {
  const KioskBottomOrderBarTablet({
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
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: AppStyles.edgeInsetsSymmetric4820,
      decoration: BoxDecoration(
        color: AppStyles.lightPearl,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: AppStyles.offset0m2,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: AppStyles.edgeInsetsAll12,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: AppStyles.borderRadiusCircular8,
                ),
                child: const Icon(
                  Icons.shopping_bag_outlined,
                  color: Colors.grey,
                ),
              ),
              AppStyles.sizeBoxwidth16,
              Column(
                crossAxisAlignment: .start,
                children: [
                  Text(
                    AppStrings.order,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: AppStyles.dark,
                    ),
                  ),
                  //Text(
                  Text(
                    itemCount == 0
                        ? AppStrings.emptyCart
                        : '$itemCount ${itemCount == 1 ? AppStrings.article : AppStrings.articles} · ${formatEuro(total)}',
                    style: AppStyles.secondaryTitleScroll10,
                  ),
                ],
              ),
            ],
          ),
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
