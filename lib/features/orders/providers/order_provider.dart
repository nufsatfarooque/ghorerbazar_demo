import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ghorerbazar_demo/features/cart/models/address_model.dart';
import '../services/order_service.dart';
import '../models/order_model.dart';

/// Order service provider
final orderServiceProvider = Provider<OrderService>((ref) => OrderService());

/// User orders provider
final userOrdersProvider = FutureProvider<List<Order>>((ref) async {
  final orderService = ref.watch(orderServiceProvider);
  return await orderService.getUserOrders();
});

/// Order by ID provider
final orderByIdProvider = FutureProvider.family<Order, String>(
  (ref, orderId) async {
    final orderService = ref.watch(orderServiceProvider);
    return await orderService.getOrderById(orderId);
  },
);

/// Create order provider (fixed to use Address object)
final createOrderProvider = Provider.family<
    Future<Order> Function({
      required Address address,
      required String phone,
    }),
    void>((ref, _) {
  final orderService = ref.watch(orderServiceProvider);
  return ({required Address address, required String phone}) async {
    final order = await orderService.createOrder(
      address: address,
      phone: phone,
    );
    ref.invalidate(userOrdersProvider);
    return order;
  };
});

/// Cancel order provider
final cancelOrderProvider = Provider.family<
    Future<void> Function(),
    String>((ref, orderId) {
  final orderService = ref.watch(orderServiceProvider);
  return () async {
    await orderService.cancelOrder(orderId);
    ref.invalidate(userOrdersProvider);
    ref.invalidate(orderByIdProvider(orderId));
  };
});
