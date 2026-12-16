// lib/core/network/models/network_event.dart
class NetworkEvent {
  final String action; // Ej: 'NEW_ORDER', 'UPDATE_STATUS'
  final Map<String, dynamic> data;

  NetworkEvent({required this.action, required this.data});

  Map<String, dynamic> toJson() => {'action': action, 'data': data};

  factory NetworkEvent.fromJson(Map<String, dynamic> json) {
    return NetworkEvent(
      action: json['action'] as String,
      data: json['data'] as Map<String, dynamic>,
    );
  }
}
