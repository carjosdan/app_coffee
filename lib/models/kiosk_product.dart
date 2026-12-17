class KioskProduct {
  final String name;
  final double price;
  final String imagePath;
  final int categoryId;

  const KioskProduct({
    required this.name,
    required this.price,
    required this.imagePath,
    required this.categoryId,
  });

  factory KioskProduct.fromJson(Map<String, dynamic> json) {
    final name = json['name'];
    if (name is! String || name.isEmpty) {
      throw const FormatException('El producto no tiene un nombre válido.');
    }

    final rawPrice = json['price'];
    final price = switch (rawPrice) {
      num value => value.toDouble(),
      String value => double.tryParse(value),
      _ => null,
    };
    if (price == null) {
      throw FormatException('Precio no válido para el producto "$name".');
    }

    // La API de productos devuelve IDs heredados; se normalizan a /categories.
    final categoryId = switch (json['category_id']) {
      1 => 2,
      2 => 3,
      3 => 1,
      _ => throw FormatException(
        'Categoría no válida para el producto "$name".',
      ),
    };

    final rawImagePath = json['image_path'];
    final imagePath = rawImagePath is String && rawImagePath.isNotEmpty
        ? rawImagePath
        : 'assets/images/tech_coffee2.png';

    return KioskProduct(
      name: name,
      price: price,
      imagePath: imagePath,
      categoryId: categoryId,
    );
  }
}
