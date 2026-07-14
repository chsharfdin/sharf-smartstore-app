import '../config/api_config.dart';
import '../models/order.dart';
import 'api_service.dart';

class OrderService {
  static Future<OrderModel> checkout({
    required String fullName,
    required String email,
    required String phone,
    required String address,
    required String city,
    required String state,
    required String postalCode,
    required String country,
    required String paymentMethod,
    String notes = '',
    String couponCode = '',
  }) async {
    final data = await ApiService.post(ApiConfig.checkout, auth: true, body: {
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'address': address,
      'city': city,
      'state': state,
      'postal_code': postalCode,
      'country': country,
      'payment_method': paymentMethod,
      'notes': notes,
      'coupon_code': couponCode,
    });
    return OrderModel.fromJson(data);
  }

  static Future<List<OrderModel>> getOrders() async {
    final data = await ApiService.get(ApiConfig.orders, auth: true);
    final results = data is Map ? data['results'] ?? data : data;
    return (results as List<dynamic>).map((o) => OrderModel.fromJson(o)).toList();
  }

  static Future<OrderModel> getOrderDetail(String orderNumber) async {
    final data = await ApiService.get(ApiConfig.orderDetail(orderNumber), auth: true);
    return OrderModel.fromJson(data);
  }

  static Future<OrderModel> trackOrder(String orderNumber) async {
    final data = await ApiService.get(ApiConfig.orderTrack(orderNumber), auth: true);
    return OrderModel.fromJson(data);
  }
}

class PaymentService {
  /// For card payments, pass cardName/cardNumber/expiry/cvv.
  /// For wallet or COD, no extra fields are needed.
  static Future<void> processPayment(
    String orderNumber, {
    String? cardName,
    String? cardNumber,
    String? expiry,
    String? cvv,
  }) async {
    final body = <String, dynamic>{};
    if (cardName != null) body['card_name'] = cardName;
    if (cardNumber != null) body['card_number'] = cardNumber;
    if (expiry != null) body['expiry'] = expiry;
    if (cvv != null) body['cvv'] = cvv;

    await ApiService.post(ApiConfig.processPayment(orderNumber), auth: true, body: body);
  }
}
