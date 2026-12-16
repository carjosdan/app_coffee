// websocket_bloc_example.dart
// Arquitectura Flutter: Manejo reactivo de pedidos mediante Bloc y WebSockets para la Cocina (KDS).
// Ejemplo de flujo: conectar -> recibir pedidos -> actualizar el estado que muestra la cocina.

import 'dart:async';
import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';

// Estados que representan la información visible de la cocina.
abstract class KitchenState {}

// Estado inicial, antes de intentar la conexión.
class KitchenInitial extends KitchenState {}

// Se muestra mientras se establece la conexión.
class KitchenLoading extends KitchenState {}

// Contiene los pedidos recibidos y listos para mostrarse.
class KitchenLoaded extends KitchenState {
  final List<Map<String, dynamic>> orders;
  KitchenLoaded(this.orders);
}

// Informa de un problema al conectar con el servidor.
class KitchenError extends KitchenState {
  final String message;
  KitchenError(this.message);
}

// Eventos que indican acciones o datos recibidos por el BLoC.
abstract class KitchenEvent {}

// Solicita iniciar la conexión y escuchar los pedidos.
class ConnectWebSocket extends KitchenEvent {}

// Transporta al BLoC la lista de pedidos recibida desde el flujo.
class UpdateOrdersReceived extends KitchenEvent {
  final List<Map<String, dynamic>> orders;
  UpdateOrdersReceived(this.orders);
}

// Solicita cambiar el estado de un pedido concreto.
class UpdateOrderStatus extends KitchenEvent {
  final int orderId;
  final String newStatus;
  UpdateOrderStatus(this.orderId, this.newStatus);
}

// --- BLOC ---
class KitchenBloc extends Bloc<KitchenEvent, KitchenState> {
  // El controlador simula el canal WebSocket y la suscripción procesa sus mensajes.
  StreamController<String>? _wsStreamController;
  StreamSubscription<String>? _wsSubscription;

  KitchenBloc() : super(KitchenInitial()) {
    // Asocia cada tipo de evento con el método que lo procesa.
    on<ConnectWebSocket>(_onConnectWebSocket);
    on<UpdateOrdersReceived>(_onUpdateOrdersReceived);
    on<UpdateOrderStatus>(_onUpdateOrderStatus);
  }

  Future<void> _onConnectWebSocket(
    ConnectWebSocket event,
    Emitter<KitchenState> emit,
  ) async {
    // Informa a la interfaz de que se está iniciando la conexión.
    emit(KitchenLoading());
    try {
      // Este StreamController es una simulación; en producción se conectaría
      // a una URL real, por ejemplo, con package:web_socket_channel.
      _wsStreamController = StreamController<String>();

      // Cada mensaje se interpreta como una lista JSON de pedidos y se convierte
      // en mapas para enviarlo al BLoC como un evento.
      _wsSubscription = _wsStreamController!.stream.listen((jsonRawData) {
        final List<dynamic> decoded = jsonDecode(jsonRawData) as List<dynamic>;
        final List<Map<String, dynamic>> parsedOrders = decoded
            .map((e) => Map<String, dynamic>.from(e as Map<dynamic, dynamic>))
            .toList();
        add(UpdateOrdersReceived(parsedOrders));
      });

      // Simular llegada de pedidos del servidor local después de 1 segundo
      Future.delayed(const Duration(seconds: 1), () {
        // Datos de ejemplo con la misma forma esperada para los mensajes entrantes.
        const dummyData =
            '[{"id": 101, "mesa": "Mesa 4", "items": "1x Espresso, 1x Croissant", "estado": "pendiente"}]';
        _wsStreamController?.add(dummyData);
      });
    } catch (e) {
      emit(
        KitchenError(
          'Error de conexión con el servidor local de la cafetería.',
        ),
      );
    }
  }

  void _onUpdateOrdersReceived(
    UpdateOrdersReceived event,
    Emitter<KitchenState> emit,
  ) {
    // Publica los pedidos recibidos para que la interfaz reconstruya la lista.
    emit(KitchenLoaded(event.orders));
  }

  Future<void> _onUpdateOrderStatus(
    UpdateOrderStatus event,
    Emitter<KitchenState> emit,
  ) async {
    // En una integración real, este mensaje se enviaría al servidor para guardar
    // el nuevo estado en MySQL.
    /// final payload = jsonEncode({
    ///   'action': 'update_status',
    ///   'order_id': event.orderId,
    ///   'status': event.newStatus,
    /// });

    // En esta simulación, se devuelve un pedido actualizado al mismo flujo;
    // la suscripción lo procesa y publica el estado actualizado en la interfaz.
    _wsStreamController?.add(
      jsonEncode([
        {
          'id': event.orderId,
          'mesa': 'Mesa 4',
          'items': '1x Espresso',
          'estado': event.newStatus,
        },
      ]),
    );
  }

  @override
  Future<void> close() {
    // Libera la escucha y el canal al cerrar el BLoC.
    _wsSubscription?.cancel();
    _wsStreamController?.close();
    return super.close();
  }
}
