import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/cart_model.dart';
import '../../../core/local_storage_service.dart';

class CartService {
  final _supabase = Supabase.instance.client;
  final _localStorage = LocalStorageService.instance;

  Future<List<CartItem>> getCartItems() async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return [];

    try {
      final response = await _supabase
          .from('carts')
          .select('*, product:products(*)')
          .eq('user_id', userId);

      final cartItems = (response as List)
          .map((json) => CartItem.fromJson(json as Map<String, dynamic>))
          .toList();

      await _cacheCartItems(cartItems);
      return cartItems;
    } catch (_) {
      return await _getCachedCartItems();
    }
  }

  Future<CartItem> addToCart({required String productId, int quantity = 1}) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    final response = await _supabase.rpc('add_to_cart', params: {
      'user_id': userId,
      'product_id': productId,
      'quantity': quantity,
    }).single();

    return CartItem.fromJson(response);
  }

  Future<CartItem?> updateCartItem({required String cartItemId, required int quantity}) async {
    if (quantity <= 0) {
      await removeFromCart(cartItemId);
      return null;
    }

    final response = await _supabase.rpc('update_cart_item', params: {
      'cart_item_id': cartItemId,
      'quantity': quantity,
    }).single();

    return CartItem.fromJson(response);
  }

  Future<void> removeFromCart(String cartItemId) async {
    await _supabase.from('carts').delete().eq('id', cartItemId);
    final cartItems = await _getCachedCartItems();
    cartItems.removeWhere((item) => item.id == cartItemId);
    await _cacheCartItems(cartItems);
  }

  Future<void> clearCart() async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return;
    await _supabase.from('carts').delete().eq('user_id', userId);
    await _localStorage.clearStore(LocalStorageService.cartsStore);
  }

  Future<double> getCartTotal() async {
    final items = await getCartItems();
    return items.fold<double>(0.0, (sum, item) => sum + item.totalPrice);
  }

  Future<void> _cacheCartItems(List<CartItem> items) async {
    await _localStorage.saveList(
      LocalStorageService.cartsStore,
      items.map((i) => i.toJson()).toList(),
    );
  }

  Future<List<CartItem>> _getCachedCartItems() async {
    try {
      final cached = await _localStorage.getList(LocalStorageService.cartsStore);
      return cached.map((json) => CartItem.fromJson(json)).toList();
    } catch (_) {
      return [];
    }
  }
}
