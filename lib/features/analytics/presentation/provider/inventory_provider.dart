// lib/features/analytics/presentation/providers/inventory_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/presentation/providers/order_provider.dart';

class IngredientDemand {
  final String name;
  final double quantity;
  final String unit;
  final String status;

  IngredientDemand({
    required this.name,
    required this.quantity,
    required this.unit,
    required this.status,
  });
}

/// Provider computado que calcula la materia prima consumida en tiempo real
final inventoryAnalyticsProvider = Provider<List<IngredientDemand>>((ref) {
  final orders = ref.watch(ordersProvider);

  double totalLecheEntera = 0.0;
  double totalLecheAlmendras = 0.0;
  double totalCafe = 0.0;

  for (final order in orders) {
    for (final item in order.items) {
      // Regla de negocio analítica básica por unidad vendida
      if (item.name.contains('Capuccino') || item.name.contains('Americano')) {
        totalCafe += (0.018 * item.quantity); // 18 gramos por espresso
      }

      if (item.name.contains('Capuccino')) {
        if (item.customizations.contains('Leche de Almendras')) {
          totalLecheAlmendras += (0.200 * item.quantity); // 200ml
        } else {
          totalLecheEntera += (0.200 * item.quantity); // 200ml
        }
      }
    }
  }

  return [
    IngredientDemand(
      name: 'Leche Entera',
      quantity: double.parse(totalLecheEntera.toStringAsFixed(2)),
      unit: 'L',
      status: totalLecheEntera > 15 ? 'Crítico / Reponer' : 'Óptimo',
    ),
    IngredientDemand(
      name: 'Leche de Almendras',
      quantity: double.parse(totalLecheAlmendras.toStringAsFixed(2)),
      unit: 'L',
      status: totalLecheAlmendras > 8 ? 'Moderar' : 'Óptimo',
    ),
    IngredientDemand(
      name: 'Café de Especialidad Blend',
      quantity: double.parse(totalCafe.toStringAsFixed(2)),
      unit: 'Kg',
      status: 'Óptimo',
    ),
  ];
});
