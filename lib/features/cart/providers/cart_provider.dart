import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/cart_service.dart';
import '../models/cart_model.dart';

/// Cart service provider
final cartServiceProvider = Provider<CartService>((ref) => CartService());

/// Cart items provider
final cartItemsProvider = FutureProvider<List<CartItem>>((ref) async {
  final cartService = ref.watch(cartServiceProvider);
  return await cartService.getCartItems();
});

/// Cart total provider
final cartTotalProvider = FutureProvider<double>((ref) async {
  final cartService = ref.watch(cartServiceProvider);
  return await cartService.getCartTotal();
});

/// Cart item count provider
final cartItemCountProvider = FutureProvider<int>((ref) async {
  final items = await ref.watch(cartItemsProvider.future);
  return items.fold<int>(0, (sum, item) => sum + item.quantity);
});

/// Add to cart provider
final addToCartProvider = Provider.family<
    Future<void> Function({required int quantity}),
    String>((ref, productId) {
  final cartService = ref.watch(cartServiceProvider);
  return ({required int quantity}) async {
    await cartService.addToCart(productId: productId, quantity: quantity);
    ref.invalidate(cartItemsProvider);
    ref.invalidate(cartTotalProvider);
    ref.invalidate(cartItemCountProvider);
  };
});

/// Update cart item provider
final updateCartItemProvider = Provider.family<
    Future<void> Function(int quantity),
    String>((ref, cartItemId) {
  final cartService = ref.watch(cartServiceProvider);
  return (quantity) async {
    if (quantity <= 0) {
      await cartService.removeFromCart(cartItemId);
    } else {
      await cartService.updateCartItem(
        cartItemId: cartItemId,
        quantity: quantity,
      );
    }
    ref.invalidate(cartItemsProvider);
    ref.invalidate(cartTotalProvider);
    ref.invalidate(cartItemCountProvider);
  };
});

/// Remove from cart provider
final removeFromCartProvider = Provider.family<
    Future<void> Function(),
    String>((ref, cartItemId) {
  final cartService = ref.watch(cartServiceProvider);
  return () async {
    await cartService.removeFromCart(cartItemId);
    ref.invalidate(cartItemsProvider);
    ref.invalidate(cartTotalProvider);
    ref.invalidate(cartItemCountProvider);
  };
});

/// Clear cart provider
final clearCartProvider = Provider<Future<void> Function()>((ref) {
  final cartService = ref.watch(cartServiceProvider);
  return () async {
    await cartService.clearCart();
    ref.invalidate(cartItemsProvider);
    ref.invalidate(cartTotalProvider);
    ref.invalidate(cartItemCountProvider);
  };
});