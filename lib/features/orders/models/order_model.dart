import 'package:ghorerbazar_demo/features/cart/models/address_model.dart';
import 'package:ghorerbazar_demo/features/orders/models/order_items_model.dart';

/// Order model
class Order {
  final String id;
  final String userId;
  final double totalAmount;
  final String status;
  final Address address;
  final String phone;
  final List<OrderItem> items;
  final DateTime createdAt;

  Order({
    required this.id,
    required this.userId,
    required this.totalAmount,
    required this.status,
    required this.address,
    required this.phone,
    required this.items,
    required this.createdAt,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      totalAmount: (json['total_amount'] as num).toDouble(),
      status: json['status'] as String,
      address: Address.fromJson(json['address'] as Map<String, dynamic>),
      phone: json['phone'] as String,
      items: (json['order_items'] as List?)
              ?.map((e) => OrderItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'total_amount': totalAmount,
        'status': status,
        'address': address.toJson(),
        'phone': phone,
        'order_items': items.map((e) => e.toJson()).toList(),
        'created_at': createdAt.toIso8601String(),
      };
}
