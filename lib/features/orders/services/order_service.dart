import 'package:ghorerbazar_demo/features/cart/models/address_model.dart';
import 'package:ghorerbazar_demo/features/cart/services/cart_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/order_model.dart';
class OrderService {
  final _supabase = Supabase.instance.client;
  final _cartService = CartService();

  Future<Order> createOrder({required Address address, required String phone}) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    final cartItems = await _cartService.getCartItems();
    if (cartItems.isEmpty) throw Exception('Cart is empty');

    final totalAmount = cartItems.fold<double>(
      0.0,
      (sum, item) => sum + (item.product?.price ?? 0.0) * item.quantity,
    );

    final orderResponse = await _supabase.from('orders').insert({
      'user_id': userId,
      'total_amount': totalAmount,
      'status': 'pending',
      'phone': phone,
      'address': address.toJson(),
      'order_items': cartItems.map((item) => {
            'product_id': item.productId,
            'product_name': item.product?.name ?? '',
            'price': item.product?.price ?? 0.0,
            'quantity': item.quantity,
          }).toList(),
      'created_at': DateTime.now().toIso8601String(),
    }).select().single();

    await _cartService.clearCart();

    return Order.fromJson(orderResponse);
  }

  Future<List<Order>> getUserOrders() async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return [];

    final response = await _supabase
        .from('orders')
        .select('*, order_items(*)')
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return (response as List)
        .map((json) => Order.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<Order> getOrderById(String orderId) async {
    final response =
        await _supabase.from('orders').select('*, order_items(*)').eq('id', orderId).single();
    return Order.fromJson(response);
  }

  Future<void> cancelOrder(String orderId) async {
    await _supabase.from('orders').update({'status': 'cancelled'}).eq('id', orderId);
  }
}
