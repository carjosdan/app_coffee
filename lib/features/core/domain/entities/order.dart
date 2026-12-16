// lib/features/core/domain/entities/order.dart

enum OrderStatus { created, preparing, ready, delivered, closed }

class OrderItem {
  final String id;
  final String name;
  final int quantity;
  final List<String> customizations;

  OrderItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.customizations,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'] as String,
      name: json['name'] as String,
      quantity: json['quantity'] as int,
      customizations: (json['customizations'] as List<dynamic>).cast<String>(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'quantity': quantity,
      'customizations': customizations,
    };
  }
}

class OrderEntity {
  final String id;
  final String tableOrType;
  final List<OrderItem> items;
  final OrderStatus status;
  final DateTime createdAt;

  OrderEntity({
    required this.id,
    required this.tableOrType,
    required this.items,
    required this.status,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tableOrType': tableOrType,
      'items': items.map((item) => item.toJson()).toList(),
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory OrderEntity.fromJson(Map<String, dynamic> json) {
    return OrderEntity(
      id: json['id'] as String,
      tableOrType: json['tableOrType'] as String,
      items: (json['items'] as List<dynamic>)
          .map((item) => OrderItem.fromJson(item as Map<String, dynamic>))
          .toList(),
      status: OrderStatus.values.firstWhere(
        (status) => status.name == json['status'],
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
