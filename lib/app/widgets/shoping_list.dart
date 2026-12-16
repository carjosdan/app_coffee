import 'package:app_coffee/app/constants/app_strings.dart';
import 'package:app_coffee/app/constants/app_styles.dart';
import 'package:app_coffee/models/kiosk_product.dart';
import 'package:app_coffee/models/format_euro.dart';
import 'package:flutter/material.dart';

class ShoppingList extends StatelessWidget {
  const ShoppingList({
    super.key,
    required this.cart,
    required this.products,
    required this.onAddOne,
    required this.onRemoveOne,
  });

  final Map<String, int> cart;
  final List<KioskProduct> products;
  final ValueChanged<String> onAddOne;
  final ValueChanged<String> onRemoveOne;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: AppStyles.edgeInsetsSymmetric4832,
      child: Column(
        crossAxisAlignment: .start,
        children: [
          Text(AppStrings.shoppingList, style: AppStyles.titleScroll28Ocher),
          const SizedBox(height: 16),
          if (cart.isEmpty)
            const Text(
              AppStrings.emptyList,
              style: AppStyles.secondaryTitleScroll,
            )
          else
            ...cart.entries.map((entry) {
              final product = products.firstWhere(
                (product) => product.name == entry.key,
              );
              return Card(
                color: Colors.white,
                child: ListTile(
                  title: Text(product.name),
                  subtitle: Text(AppStrings.quantity(entry.value)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        formatEuro(product.price * entry.value),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      IconButton(
                        tooltip: AppStrings.addProduct(product),
                        onPressed: () => onAddOne(product.name),
                        icon: Icon(
                          Icons.add_circle_outline,
                          color: AppStyles.lightOcher,
                        ),
                      ),
                      IconButton(
                        tooltip: AppStrings.remove(product),
                        onPressed: () => onRemoveOne(product.name),
                        icon: Icon(
                          Icons.delete_outline,
                          color: AppStyles.lightOcher,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
