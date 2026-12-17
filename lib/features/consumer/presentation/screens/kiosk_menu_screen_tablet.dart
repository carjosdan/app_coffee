import 'package:app_coffee/app/constants/app_strings.dart';
import 'package:app_coffee/app/constants/app_styles.dart';
import 'package:app_coffee/app/widgets/category_filter.dart';
import 'package:app_coffee/app/widgets/kiosk_bottom_order_bar_tablet.dart';
import 'package:app_coffee/app/widgets/shoping_list.dart';
import 'package:app_coffee/features/consumer/data/kiosk_product_api.dart';
import 'package:app_coffee/models/format_euro.dart';
import 'package:app_coffee/models/kiosk_product.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../../../app/widgets/change_device_role_button.dart';

class KioskMenuScreenTablet extends StatefulWidget {
  const KioskMenuScreenTablet({super.key, this.client});

  final http.Client? client;

  @override
  State<KioskMenuScreenTablet> createState() => _KioskMenuScreenTabletState();
}

class _KioskMenuScreenTabletState extends State<KioskMenuScreenTablet> {
  int? _selectedCategoryId;
  bool _showShoppingList = false;
  final Map<String, int> _cart = {};
  late final http.Client _client;
  late final bool _ownsClient;
  late Future<KioskMenuData> _menuFuture;

  @override
  void initState() {
    super.initState();
    _ownsClient = widget.client == null;
    _client = widget.client ?? http.Client();
    _menuFuture = fetchKioskMenu(_client);
  }

  @override
  void dispose() {
    if (_ownsClient) {
      _client.close();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<KioskMenuData>(
      future: _menuFuture,
      builder: (context, snapshot) {
        final products = snapshot.data?.products ?? const <KioskProduct>[];
        final categories = snapshot.data?.categories ?? const [];
        final selectedCategoryId =
            categories.any((category) => category.id == _selectedCategoryId)
            ? _selectedCategoryId
            : categories.isEmpty
            ? null
            : categories.first.id;
        final filteredProducts = products
            .where((product) => product.categoryId == selectedCategoryId)
            .toList();
        final itemCount = _cart.values.fold<int>(
          0,
          (total, quantity) => total + quantity,
        );
        final cartTotal = products.fold<double>(
          0,
          (total, product) =>
              total + product.price * (_cart[product.name] ?? 0),
        );

        return Scaffold(
          backgroundColor: AppStyles.ocher,
          body: SafeArea(
            child: Column(
              children: [
                const _KioskTopNavbar(),
                Expanded(
                  child: snapshot.hasError
                      ? _buildLoadError(snapshot.error!)
                      : !snapshot.hasData
                      ? const Center(child: CircularProgressIndicator())
                      : _showShoppingList
                      ? ShoppingList(
                          cart: _cart,
                          products: products,
                          onAddOne: (productName) {
                            setState(() {
                              _cart.update(
                                productName,
                                (quantity) => quantity + 1,
                                ifAbsent: () => 1,
                              );
                            });
                          },
                          onRemoveOne: (productName) {
                            setState(() {
                              final quantity = _cart[productName] ?? 0;
                              if (quantity > 1) {
                                _cart[productName] = quantity - 1;
                              } else {
                                _cart.remove(productName);
                              }
                            });
                          },
                        )
                      : SingleChildScrollView(
                          padding: AppStyles.edgeInsetsSymmetric4832,
                          child: Column(
                            crossAxisAlignment: .start,
                            children: [
                              Text(
                                AppStrings.initialMessage,
                                style: AppStyles.titleScroll,
                              ),
                              AppStyles.sizeBoxheight8,
                              const Text(
                                AppStrings.prepareYourOrder,
                                style: AppStyles.secondaryTitleScroll,
                              ),
                              AppStyles.sizeBoxheight24,
                              CategoryFilters(
                                categories: categories,
                                selectedCategory: selectedCategoryId ?? -1,
                                onCategorySelected: (categoryId) {
                                  setState(
                                    () => _selectedCategoryId = categoryId,
                                  );
                                },
                                height: 45,
                                boxWidth: AppStyles.sizeBoxwidth12,
                                buildFilterChip: _buildFilterChip,
                              ),
                              AppStyles.sizeBoxheight32,
                              GridView.count(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                crossAxisCount: 3,
                                crossAxisSpacing: 24,
                                mainAxisSpacing: 24,
                                childAspectRatio: 1.15,
                                children: filteredProducts
                                    .map(
                                      (product) => _ProductCard(
                                        name: product.name,
                                        price: product.price,
                                        imagePath: product.imagePath,
                                        onAdd: () {
                                          setState(() {
                                            _cart.update(
                                              product.name,
                                              (quantity) => quantity + 1,
                                              ifAbsent: () => 1,
                                            );
                                          });
                                        },
                                      ),
                                    )
                                    .toList(),
                              ),
                            ],
                          ),
                        ),
                ),
                KioskBottomOrderBarTablet(
                  itemCount: itemCount,
                  total: cartTotal,
                  showingShoppingList: _showShoppingList,
                  onContinue: () {
                    setState(() => _showShoppingList = !_showShoppingList);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLoadError(Object error) {
    return Center(
      child: Padding(
        padding: AppStyles.edgeInsetsSymmetric4832,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppStrings.errorLoadingProducts(error.toString()),
              textAlign: TextAlign.center,
            ),
            TextButton(
              onPressed: () {
                setState(() => _menuFuture = fetchKioskMenu(_client));
              },
              child: const Text(AppStrings.retry),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Componente: Barra Superior de Navegación ---
class _KioskTopNavbar extends StatelessWidget {
  const _KioskTopNavbar();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppStyles.edgeInsetsSymmetric3216,
      color: Colors.white,
      child: Row(
        children: [
          // Logo & Nombre
          Icon(
            Icons.local_cafe_outlined,
            color: AppStyles.lightOcher,
            size: 28,
          ),
          AppStyles.sizeBoxwidth12,
          const Expanded(
            child: Column(
              crossAxisAlignment: .start,
              mainAxisSize: .min,
              children: [
                Text(
                  AppStrings.brandName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppStyles.titleScroll18,
                ),
                Text(
                  AppStrings.secondaryBrandName,
                  style: AppStyles.secondaryTitleScroll10,
                ),
              ],
            ),
          ),
          AppStyles.sizeBoxwidth12,
          const ChangeDeviceRoleButton(),
        ],
      ),
    );
  }
}

/// --- Componente: Chip de Filtro de Categoría ---
Widget _buildFilterChip(
  ValueChanged<int> onCategorySelected,
  int selectedCategory,
  String label,
  int categoryId,
) {
  final selected = categoryId == selectedCategory;

  return GestureDetector(
    onTap: () => onCategorySelected(categoryId),
    child: Container(
      padding: AppStyles.edgeInsetsSymmetric2410,
      decoration: BoxDecoration(
        color: selected ? AppStyles.lightOcher : Colors.white,
        borderRadius: AppStyles.borderRadiusCircular24,
        border: Border.all(
          color: selected ? Colors.transparent : AppStyles.khaki,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: selected ? Colors.white : AppStyles.darkGrey,
          fontWeight: selected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    ),
  );
}

/// --- Componente: Tarjeta de Producto ---
class _ProductCard extends StatelessWidget {
  final String name;
  final double price;
  final String imagePath;
  final VoidCallback onAdd;

  const _ProductCard({
    required this.name,
    required this.price,
    required this.imagePath,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppStyles.borderRadiusCircular16,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: AppStyles.offset04,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          // Imagen del Producto
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
                image: DecorationImage(
                  image: AssetImage(imagePath),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),

          // Detalles e Interacciones
          Padding(
            padding: AppStyles.edgeInsetsAll20,
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppStyles.dark,
                  ),
                ),
                AppStyles.sizeBoxheight16,
                Row(
                  mainAxisAlignment: .spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        formatEuro(price),
                        maxLines: 1,
                        overflow: .ellipsis,
                        style: const TextStyle(
                          fontSize: 18,
                          color: Colors.grey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppStyles.lightOcher,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: AppStyles.edgeInsetsSymmetric1612,
                      ),
                      onPressed: onAdd,
                      child: const Text(
                        AppStrings.add,
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
