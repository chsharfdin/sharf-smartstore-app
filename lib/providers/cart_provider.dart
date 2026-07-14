import 'package:flutter/material.dart';
import '../models/cart.dart';
import '../services/cart_service.dart';
import '../services/api_service.dart';

class CartProvider with ChangeNotifier {
  Cart _cart = Cart.empty();
  bool _isLoading = false;
  String? _errorMessage;

  Cart get cart => _cart;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get itemCount => _cart.totalItems;

  Future<void> loadCart() async {
    _isLoading = true;
    notifyListeners();
    try {
      _cart = await CartService.getCart();
      _errorMessage = null;
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'Unable to load cart.';
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addToCart(int productId, {int quantity = 1}) async {
    try {
      _cart = await CartService.addToCart(productId, quantity: quantity);
      _errorMessage = null;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = 'Unable to add to cart.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateQuantity(int itemId, int quantity) async {
    try {
      _cart = await CartService.updateCartItem(itemId, quantity);
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      return false;
    }
  }

  Future<void> removeItem(int itemId) async {
    try {
      _cart = await CartService.removeCartItem(itemId);
      notifyListeners();
    } catch (_) {}
  }

  Future<void> clearCart() async {
    try {
      _cart = await CartService.clearCart();
      notifyListeners();
    } catch (_) {}
  }

  void reset() {
    _cart = Cart.empty();
    notifyListeners();
  }
}
