// lib/features/kitchen/presentation/screens/kds_monitor_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/entities/order.dart';
import '../../../core/presentation/providers/order_provider.dart';
import '../../../../app/widgets/change_device_role_button.dart';
import '../../../../core/utils/audio_service.dart';

class KdsMonitorScreen extends ConsumerStatefulWidget {
  const KdsMonitorScreen({super.key});

  @override
  ConsumerState<KdsMonitorScreen> createState() => _KdsMonitorScreenState();
}

class _KdsMonitorScreenState extends ConsumerState<KdsMonitorScreen> {
  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).width < 960;

    // 1. Escuchar la lista de pedidos de forma reactiva
    final orders = ref.watch(ordersProvider);

    // Filtrar solo las órdenes que cocina debe procesar (Creadas o En Preparación)
    final kitchenOrders = orders
        .where(
          (o) =>
              o.status == OrderStatus.created ||
              o.status == OrderStatus.preparing,
        )
        .toList();

    // 2. Escuchar de forma reactiva los eventos de adición para activar el sonido nativo
    ref.listen<List<OrderEntity>>(ordersProvider, (previous, next) {
      if (previous != null && next.length > previous.length) {
        // Ha entrado una comanda nueva al sistema: suena la campana nativa
        ref.read(audioServiceProvider).playKitchenAlert();
      }
    });

    return Scaffold(
      backgroundColor: Colors.blueGrey.shade900,
      appBar: AppBar(
        backgroundColor: Colors.blueGrey.shade900,
        foregroundColor: Colors.white,
        title: Row(
          children: [
            const Icon(Icons.local_fire_department, color: Colors.orange),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                isCompact ? 'Cocina' : 'Monitor KDS - Cocina Activa',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          const ChangeDeviceRoleButton(),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                isCompact
                    ? '${kitchenOrders.length} en cola'
                    : 'Órdenes en cola: ${kitchenOrders.length}',
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
      body: kitchenOrders.isEmpty
          ? const Center(
              child: Text(
                'No hay pedidos pendientes en barra.',
                style: TextStyle(color: Colors.white70, fontSize: 18),
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(12.0),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: kitchenOrders.length,
                itemBuilder: (context, index) =>
                    KdsTicketWidget(order: kitchenOrders[index]),
              ),
            ),
    );
  }
}

class KdsTicketWidget extends ConsumerWidget {
  final OrderEntity order;
  const KdsTicketWidget({super.key, required this.order});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Alerta visual si lleva más de 5 minutos en cola (ejemplo rápido de UI reactiva)
    final bool isDelayed =
        DateTime.now().difference(order.createdAt).inMinutes > 5;

    return Container(
      width: 320,
      margin: const EdgeInsets.only(right: 16),
      child: Card(
        color: Colors.grey.shade100,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: isDelayed ? Colors.red : Colors.transparent,
            width: 3,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cabecera del ticket cambiante según su estado interno
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: order.status == OrderStatus.preparing
                    ? Colors.orange.shade800
                    : Colors.blueGrey.shade700,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(12),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    order.tableOrType,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    order.id,
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
            ),
            // Ítems de la comanda
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: order.items.length,
                itemBuilder: (context, index) {
                  final item = order.items[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${item.quantity}x ${item.name}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        for (var mod in item.customizations)
                          Text(
                            '• $mod',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.red.shade900,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
            // Botón de acción masiva reactiva de un solo toque
            SizedBox(
              width: double.infinity,
              height: 64,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: order.status == OrderStatus.preparing
                      ? Colors.green.shade600
                      : Colors.orange.shade700,
                  foregroundColor: Colors.white,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(12),
                    ),
                  ),
                ),
                onPressed: () {
                  if (order.status == OrderStatus.created) {
                    // Pasar a "En preparación"
                    ref
                        .read(ordersProvider.notifier)
                        .updateOrderStatus(order.id, OrderStatus.preparing);
                  } else {
                    // Completar el plato por completo -> Envía la orden a barra inmediatamente
                    ref
                        .read(ordersProvider.notifier)
                        .updateOrderStatus(order.id, OrderStatus.ready);
                  }
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      order.status == OrderStatus.preparing
                          ? Icons.done_all
                          : Icons.play_arrow,
                      size: 28,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      order.status == OrderStatus.preparing
                          ? 'TERMINAR'
                          : 'PREPARAR',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
