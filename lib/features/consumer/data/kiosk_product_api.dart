import 'dart:convert';

import 'package:app_coffee/models/kiosk_category.dart';
import 'package:app_coffee/models/kiosk_product.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class KioskMenuData {
  const KioskMenuData({required this.products, required this.categories});

  final List<KioskProduct> products;
  final List<KioskCategory> categories;
}

Future<KioskMenuData> fetchKioskMenu(http.Client client) async {
  final productsFuture = fetchKioskProducts(client);
  final categoriesFuture = fetchKioskCategories(client);
  return KioskMenuData(
    products: await productsFuture,
    categories: await categoriesFuture,
  );
}

Future<List<KioskProduct>> fetchKioskProducts(http.Client client) async {
  final decoded = await _fetchData(client, '/api/v1/products');

  final products = <KioskProduct>[];
  for (final item in decoded) {
    if (item['is_available'] == 1 || item['is_available'] == true) {
      products.add(KioskProduct.fromJson(item));
    }
  }
  return products;
}

Future<List<KioskCategory>> fetchKioskCategories(http.Client client) async {
  final decoded = await _fetchData(client, '/api/v1/categories');
  return decoded
      .where((category) => category['is_active'] == 1)
      .map(KioskCategory.fromJson)
      .toList();
}

Future<List<Map<String, dynamic>>> _fetchData(
  http.Client client,
  String path,
) async {
  final host = defaultTargetPlatform == TargetPlatform.android
      ? '10.0.2.2'
      : 'localhost';
  final uri = Uri(scheme: 'http', host: host, port: 8080, path: path);
  final response = await client.get(uri);
  if (response.statusCode != 200) {
    throw Exception('Error HTTP ${response.statusCode} al consultar $uri');
  }

  final decoded = jsonDecode(response.body);
  if (decoded is! Map<String, dynamic> || decoded['data'] is! List) {
    throw FormatException('La respuesta de $path no es válida.');
  }

  final records = <Map<String, dynamic>>[];
  for (final item in decoded['data'] as List<dynamic>) {
    if (item is! Map<String, dynamic>) {
      throw FormatException('Hay un elemento no válido en $path.');
    }
    records.add(item);
  }
  return records;
}
