import '../../products/models/product_model.dart';

class CartItem {
  final String id;
  final String userId;
  final String productId;
  final int quantity;
  final Product? product;

  CartItem({
    required this.id,
    required this.userId,
    required this.productId,
    required this.quantity,
    this.product,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
        id: json['id'] as String,
        userId: json['user_id'] as String,
        productId: json['product_id'] as String,
        quantity: json['quantity'] as int,
        product: json['product'] != null
            ? Product.fromJson(json['product'] as Map<String, dynamic>)
            : null,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'product_id': productId,
        'quantity': quantity,
        if (product != null) 'product': product!.toJson(),
      };

  double get totalPrice => (product?.price ?? 0) * quantity;
}

