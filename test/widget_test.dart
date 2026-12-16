import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:app_coffee/features/consumer/data/kiosk_product_api.dart';
import 'package:app_coffee/main.dart';
import 'package:app_coffee/features/consumer/presentation/screens/kiosk_menu_screen_mobile.dart';
import 'package:app_coffee/features/consumer/presentation/screens/kiosk_menu_screen_tablet.dart';

void main() {
  test('fetches active categories from the API', () async {
    final client = MockClient((request) async {
      expect(request.url.path, '/api/v1/categories');
      return _categoriesResponse();
    });
    addTearDown(client.close);

    final categories = await fetchKioskCategories(client);

    expect(categories.map((category) => category.name), [
      'Cafés',
      'Panes',
      'Empanadas',
      'Temporada',
    ]);
  });

  testWidgets('mobile menu filters products and updates the cart', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final client = _productsClient();
    addTearDown(client.close);

    await tester.pumpWidget(
      MaterialApp(home: KioskMenuScreenMobile(client: client)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.text('Panes'));
    await tester.pump();

    expect(find.text('Croissant'), findsOneWidget);
    expect(find.text('Cappuccino Italiano'), findsNothing);

    await tester.tap(find.widgetWithIcon(InkWell, Icons.add).first);
    await tester.pump();

    expect(find.text('1 artículo · 2,80 €'), findsOneWidget);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Continuar'));
    await tester.pump();

    expect(find.text('Lista de la compra'), findsOneWidget);
    expect(find.text('Croissant'), findsOneWidget);
  });

  testWidgets('mobile empanadas products wrap without overflowing', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final client = _productsClient();
    addTearDown(client.close);

    await tester.pumpWidget(
      MaterialApp(home: KioskMenuScreenMobile(client: client)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.text('Empanadas'));
    await tester.pump();

    expect(find.text('Empanada de carne'), findsOneWidget);
    expect(find.text('Empanada de Pollo'), findsOneWidget);
    expect(find.text('Arepa Reina Pepiada'), findsOneWidget);
    expect(find.text('Pastelitos'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('adding a product updates the cart total in euros', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1600, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final client = MockClient((request) async {
      if (request.url.path == '/api/v1/categories') {
        return _categoriesResponse();
      }
      return http.Response(
        jsonEncode({
          'data': [
            {
              'category_id': 3,
              'id': 20,
              'image_path': 'assets/images/latte_square.jpeg',
              'is_available': 1,
              'name': 'Capuccino Italiano',
              'price': '3.50',
            },
            {
              'category_id': 3,
              'id': 22,
              'image_path': '',
              'is_available': 0,
              'name': 'No disponible',
              'price': '1.50',
            },
          ],
        }),
        200,
      );
    });
    addTearDown(client.close);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: KioskMenuScreenTablet(client: client)),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Tu carrito está vacío'), findsOneWidget);
    expect(find.text('No disponible'), findsNothing);

    final addButton = find.widgetWithText(ElevatedButton, '+ Agregar').first;
    await tester.tap(addButton);
    await tester.pump();
    expect(find.text('1 artículo · 3,50 €'), findsOneWidget);

    await tester.tap(addButton);
    await tester.pump();
    expect(find.text('2 artículos · 7,00 €'), findsOneWidget);
    expect(find.text('Lista de la compra'), findsNothing);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Continuar'));
    await tester.pump();
    expect(find.text('Lista de la compra'), findsOneWidget);

    final removeButton = find.byTooltip(
      'Eliminar Capuccino Italiano de la lista',
    );
    await tester.ensureVisible(removeButton);
    await tester.tap(removeButton);
    await tester.pump();
    await tester.tap(removeButton);
    await tester.pump();

    expect(find.text('Tu carrito está vacío'), findsOneWidget);
    expect(find.text('Tu lista está vacía'), findsOneWidget);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Volver al menú'));
    await tester.pump();
    expect(find.text('Lista de la compra'), findsNothing);
  });

  testWidgets('navigates from setup to each device profile', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: AppCoffee()));

    expect(find.text('Enlace de Red Local'), findsOneWidget);

    await tester.ensureVisible(find.text('Kiosco de pedidos'));
    await tester.tap(find.text('Kiosco de pedidos'));
    await tester.pumpAndSettle();
    expect(find.text('Kiosco Tech Coffee'), findsOneWidget);

    await tester.tap(find.byTooltip('Cambiar perfil del dispositivo'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Consola de personal'));
    await tester.tap(find.text('Consola de personal'));
    await tester.pumpAndSettle();
    expect(find.text('Consola de Despacho y Mesas'), findsOneWidget);

    await tester.tap(find.byTooltip('Cambiar perfil del dispositivo'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Monitor de cocina'));
    await tester.tap(find.text('Monitor de cocina'));
    await tester.pumpAndSettle();
    expect(find.text('Cocina'), findsOneWidget);

    await tester.tap(find.byTooltip('Cambiar perfil del dispositivo'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Analítica de inventario'));
    await tester.tap(find.text('Analítica de inventario'));
    await tester.pumpAndSettle();
    expect(find.text('Panel de Control: Insumos y Compras'), findsOneWidget);
  });
}

MockClient _productsClient() {
  return MockClient((request) async {
    if (request.url.path == '/api/v1/categories') {
      return _categoriesResponse();
    }
    return http.Response(
      jsonEncode({
        'data': [
          {
            'category_id': 1,
            'id': 1,
            'image_path': 'assets/images/pan_jamon-square.jpg',
            'is_available': 1,
            'name': 'Croissant',
            'price': '2.80',
          },
          {
            'category_id': 1,
            'id': 2,
            'image_path': 'assets/images/pancakes_square.jpeg',
            'is_available': 1,
            'name': 'Pancakes',
            'price': '3.75',
          },
          {
            'category_id': 2,
            'id': 10,
            'image_path': 'assets/images/empanada_carne-square.jpg',
            'is_available': 1,
            'name': 'Empanada de carne',
            'price': '3.40',
          },
          {
            'category_id': 2,
            'id': 9,
            'image_path': 'assets/images/empanada_pollo-square.jpg',
            'is_available': 1,
            'name': 'Empanada de Pollo',
            'price': '3.20',
          },
          {
            'category_id': 2,
            'id': 11,
            'image_path':
                'assets/images/arepa_reina_pepiada-square-blue-table.jpg',
            'is_available': 1,
            'name': 'Arepa Reina Pepiada',
            'price': '3.60',
          },
          {
            'category_id': 2,
            'id': 12,
            'image_path': 'assets/images/pastelitos_square.jpeg',
            'is_available': 1,
            'name': 'Pastelitos',
            'price': '4.00',
          },
          {
            'category_id': 3,
            'id': 20,
            'image_path': 'assets/images/latte_square.jpeg',
            'is_available': 1,
            'name': 'Capuccino Italiano',
            'price': '3.50',
          },
          {
            'category_id': 3,
            'id': 21,
            'image_path': 'assets/images/latte_square2.jpeg',
            'is_available': 1,
            'name': 'Expreso Doble',
            'price': '2.50',
          },
        ],
      }),
      200,
    );
  });
}

http.Response _categoriesResponse() {
  return http.Response(
    jsonEncode({
      'data': [
        {'id': 1, 'is_active': 1, 'name': 'Cafés'},
        {'id': 2, 'is_active': 1, 'name': 'Panes'},
        {'id': 3, 'is_active': 1, 'name': 'Empanadas'},
        {'id': 4, 'is_active': 1, 'name': 'Temporada'},
        {'id': 5, 'is_active': 0, 'name': 'Oculta'},
      ],
    }),
    200,
  );
}
