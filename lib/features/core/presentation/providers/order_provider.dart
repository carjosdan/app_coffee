// lib/features/core/presentation/providers/order_provider.dart
// lib/features/core/presentation/providers/order_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/local_websocket_client.dart';
import '../../../../core/network/models/network_event.dart';
import '../../domain/entities/order.dart';

final ordersProvider = StateNotifierProvider<OrdersNotifier, List<OrderEntity>>(
  (ref) {
    final wsClient = ref.watch(localWebSocketClientRowProvider);
    return OrdersNotifier(wsClient);
  },
);

class OrdersNotifier extends StateNotifier<List<OrderEntity>> {
  final LocalWebSocketClient _wsClient;

  OrdersNotifier(this._wsClient) : super([]) {
    // Escuchar la red en tiempo real de forma reactiva
    _wsClient.eventStream.listen(_handleNetworkEvent);
  }

  /// Acción Local -> Sincroniza hacia la Red
  void createOrder(OrderEntity order) {
    final event = NetworkEvent(
      action: 'NEW_ORDER',
      data: order.toJson(),
    ); // Asegúrate de implementar toJson en tu entidad
    _wsClient.sendEvent(event);
  }

  /// Acción Local -> Sincroniza hacia la Red
  void updateOrderStatus(String orderId, OrderStatus newStatus) {
    final event = NetworkEvent(
      action: 'UPDATE_STATUS',
      data: {'id': orderId, 'status': newStatus.name},
    );
    _wsClient.sendEvent(event);
  }

  /// Red -> Actualiza la UI Local de este terminal de forma inmediata
  void _handleNetworkEvent(NetworkEvent event) {
    switch (event.action) {
      case 'NEW_ORDER':
        final newOrder = OrderEntity.fromJson(event.data);
        state = [...state, newOrder];
        break;

      case 'UPDATE_STATUS':
        final id = event.data['id'] as String;
        final statusName = event.data['status'] as String;
        final newStatus = OrderStatus.values.byName(statusName);

        state = [
          for (final order in state)
            if (order.id == id)
              OrderEntity(
                id: order.id,
                tableOrType: order.tableOrType,
                items: order.items,
                status: newStatus,
                createdAt: order.createdAt,
              )
            else
              order,
        ];
        break;
    }
  }
}
