abstract class AppStrings {
  /// Kiosk Menu Screen
  static const String menu = 'Menú';
  static const String despatch = 'Despacho';
  static const String kitchen = 'Cocina';
  static const String supplies = 'Suministros';

  static const String brandName = 'Kiosco Tech Coffee';
  static const String secondaryBrandName = 'SERVICIO & GESTIÓN';
  static const String searchMenu = 'Buscar en el menú';

  static const String initialMessage = 'Un buen café empieza aqui';
  static const String prepareYourOrder =
      'Selecciona tus favoritos y prepara tu pedido';
  static const String shoppingList = 'Lista de la compra';
  static const String emptyList = 'Tu lista está vacía';

  static String remove(dynamic product) =>
      'Eliminar ${product.name} de la lista';
  static String quantity(int quantity) => 'Cantidad: $quantity';
  static String addProduct(dynamic product) =>
      '+ Agregar una unidad de ${product.name}';
  static String errorLoadingProducts(String error) =>
      'No se pudieron cargar los productos: $error';

  static const String add = '+ Agregar';
  static const String emptyCart = 'Tu carrito está vacío';
  static const String order = 'Tu pedido';
  static const String backMenu = 'Volver al menú';
  static const String actionContinue = 'Continuar';
  static const String article = 'artículo';
  static const String articles = 'artículos';
  static const String retry = 'Reintentar';

  ///
}
