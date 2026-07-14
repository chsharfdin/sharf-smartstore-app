import '../config/api_config.dart';
import '../models/cart.dart';
import 'api_service.dart';

class CartService {
  static Future<Cart> getCart() async {
    final data = await ApiService.get(ApiConfig.cart, auth: true);
    return Cart.fromJson(data);
  }

  static Future<Cart> addToCart(int productId, {int quantity = 1}) async {
    final data = await ApiService.post(ApiConfig.cartAdd, auth: true, body: {
      'product_id': productId,
      'quantity': quantity,
    });
    return Cart.fromJson(data);
  }

  static Future<Cart> updateCartItem(int itemId, int quantity) async {
    final data = await ApiService.put(ApiConfig.cartUpdate(itemId), auth: true, body: {'quantity': quantity});
    return Cart.fromJson(data);
  }

  static Future<Cart> removeCartItem(int itemId) async {
    final data = await ApiService.delete(ApiConfig.cartRemove(itemId), auth: true);
    return Cart.fromJson(data);
  }

  static Future<Cart> clearCart() async {
    final data = await ApiService.delete(ApiConfig.cartClear, auth: true);
    return Cart.fromJson(data);
  }
}
