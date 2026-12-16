// lib/core/network/local_websocket_client.dart
import 'dart:convert';
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import 'models/network_event.dart';

final localWebSocketClientRowProvider = Provider(
  (ref) => LocalWebSocketClient(),
);

class LocalWebSocketClient {
  WebSocketChannel? _channel;
  final StreamController<NetworkEvent> _eventStreamController =
      StreamController<NetworkEvent>.broadcast();
  bool _isConnected = false;
  String? _currentIp;

  Stream<NetworkEvent> get eventStream => _eventStreamController.stream;
  bool get isConnected => _isConnected;

  /// Inicializa la conexión con el servidor local de la cafetería (Ej: 192.168.1.150:8080)
  void connect(String ipAddress) {
    _currentIp = ipAddress;
    try {
      _channel = WebSocketChannel.connect(Uri.parse('ws://$ipAddress:8080'));

      _channel!.stream.listen(
        (message) {
          _isConnected = true;
          final jsonMap = jsonDecode(message as String) as Map<String, dynamic>;
          _eventStreamController.add(NetworkEvent.fromJson(jsonMap));
        },
        onError: (error) => _handleReconnection(),
        onDone: () => _handleReconnection(),
      );
    } catch (e) {
      _handleReconnection();
    }
  }

  /// Envía un evento (Orden nueva o cambio de estado) al servidor para que lo replique a todos
  void sendEvent(NetworkEvent event) {
    if (_channel != null && _isConnected) {
      _channel!.sink.add(jsonEncode(event.toJson()));
    }
  }

  void _handleReconnection() {
    _isConnected = false;
    if (_currentIp != null) {
      // Reintentar conexión cada 5 segundos si el wifi fluctúa o la cocina se apaga
      Timer(const Duration(seconds: 5), () => connect(_currentIp!));
    }
  }

  void disconnect() {
    _channel?.sink.close();
    _isConnected = false;
  }
}
