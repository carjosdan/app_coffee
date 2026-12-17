import 'package:app_coffee/app/constants/app_strings.dart';
import 'package:app_coffee/app/constants/app_styles.dart';
import 'package:app_coffee/app/widgets/category_filter.dart';
import 'package:app_coffee/app/widgets/change_device_role_button.dart';
import 'package:app_coffee/app/widgets/kiosk_bottom_order_bar_mobile.dart';
import 'package:app_coffee/app/widgets/shoping_list.dart';
import 'package:app_coffee/features/consumer/data/kiosk_product_api.dart';
import 'package:app_coffee/models/format_euro.dart';
import 'package:app_coffee/models/kiosk_product.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class KioskMenuScreenMobile extends StatefulWidget {
  const KioskMenuScreenMobile({super.key, this.client});

  final http.Client? client;

  @override
  State<KioskMenuScreenMobile> createState() => _KioskMenuScreenMobileState();
}

class _KioskMenuScreenMobileState extends State<KioskMenuScreenMobile> {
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
          backgroundColor: AppStyles.backgroundMobile,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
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
                          padding: AppStyles.edgeInsetsTRB24182416,
                          child: Column(
                            crossAxisAlignment: .start,
                            children: [
                              _buildHeader(),
                              AppStyles.sizeBoxheight22,
                              AppStyles.sizeBoxheight18,
                              CategoryFilters(
                                categories: categories,
                                selectedCategory: selectedCategoryId ?? -1,
                                onCategorySelected: (categoryId) {
                                  setState(
                                    () => _selectedCategoryId = categoryId,
                                  );
                                },
                                height: 30,
                                boxWidth: AppStyles.sizeBoxwidth22,
                                buildFilterChip: _buildFilterChip,
                              ),
                              AppStyles.sizeBoxheight18,
                              _buildProductGrid(filteredProducts),
                              AppStyles.sizeBoxheight24,
                            ],
                          ),
                        ),
                ),
                KioskBottomOrderBarMobile(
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
        padding: AppStyles.edgeInsetsTRB24182416,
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

  Widget _buildHeader() {
    return Row(
      children: [
        const Expanded(
          child: Center(
            child: Text(
              AppStrings.initialMessage,
              textAlign: .center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                height: 1.28,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: AppStyles.blue,
            shape: BoxShape.circle,
          ),
          child: const ChangeDeviceRoleButton(),
        ),
      ],
    );
  }

  Widget _buildProductGrid(List<KioskProduct> filteredProducts) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth - 14) / 2;
        return Wrap(
          spacing: 14,
          runSpacing: 14,
          children: filteredProducts.map((product) {
            return SizedBox(
              width: cardWidth,
              child: _ProductCard(
                product: product,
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
            );
          }).toList(),
        );
      },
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
    behavior: .opaque,
    child: Column(
      mainAxisAlignment: .spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: selected ? AppStyles.accent : AppStyles.darkBlue2,
            fontSize: 15,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        if (selected)
          Container(
            width: 7,
            height: 2,
            decoration: BoxDecoration(
              color: AppStyles.accent,
              borderRadius: AppStyles.borderRadiusCircular3,
            ),
          )
        else
          AppStyles.sizeBoxheight2,
      ],
    ),
  );
}

/// --- Componente: Tarjeta de Producto ---
class _ProductCard extends StatelessWidget {
  final KioskProduct product;
  final VoidCallback onAdd;

  const _ProductCard({required this.product, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 228,
      decoration: BoxDecoration(
        color: AppStyles.surface,
        borderRadius: AppStyles.borderRadiusCircular16,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  AspectRatio(
                    aspectRatio: 1.38,
                    child: Image.asset(product.imagePath, fit: BoxFit.cover),
                  ),
                ],
              ),
              AppStyles.sizeBoxheight2,
              Padding(
                padding: AppStyles.edgeInsetsSymetric10,
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      formatEuro(product.price),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Material(
              color: AppStyles.accent,
              borderRadius: AppStyles.boderRadiusTopLeft,
              child: InkWell(
                onTap: onAdd,
                borderRadius: AppStyles.boderRadiusTopLeft,
                child: const SizedBox(
                  width: 58,
                  height: 58,
                  child: Icon(Icons.add, color: Colors.white, size: 27),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
