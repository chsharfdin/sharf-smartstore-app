import 'product.dart';

class CartItem {
  final int id;
  final ProductSummary product;
  int quantity;
  final double totalPrice;

  CartItem({
    required this.id,
    required this.product,
    required this.quantity,
    required this.totalPrice,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      id: json['id'],
      product: ProductSummary.fromJson(json['product']),
      quantity: json['quantity'] ?? 1,
      totalPrice: double.tryParse('${json['total_price']}') ?? 0,
    );
  }
}

class Cart {
  final int id;
  final List<CartItem> items;
  final int totalItems;
  final double subtotal;

  Cart({
    required this.id,
    required this.items,
    required this.totalItems,
    required this.subtotal,
  });

  factory Cart.empty() => Cart(id: 0, items: [], totalItems: 0, subtotal: 0);

  factory Cart.fromJson(Map<String, dynamic> json) {
    return Cart(
      id: json['id'] ?? 0,
      items: (json['items'] as List<dynamic>? ?? []).map((i) => CartItem.fromJson(i)).toList(),
      totalItems: json['total_items'] ?? 0,
      subtotal: double.tryParse('${json['subtotal']}') ?? 0,
    );
  }
}
