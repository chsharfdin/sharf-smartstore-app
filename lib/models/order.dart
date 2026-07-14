class OrderItemModel {
  final int id;
  final int? product;
  final String productName;
  final double price;
  final int quantity;
  final double totalPrice;

  OrderItemModel({
    required this.id,
    this.product,
    required this.productName,
    required this.price,
    required this.quantity,
    required this.totalPrice,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: json['id'],
      product: json['product'],
      productName: json['product_name'] ?? '',
      price: double.tryParse('${json['price']}') ?? 0,
      quantity: json['quantity'] ?? 1,
      totalPrice: double.tryParse('${json['total_price']}') ?? 0,
    );
  }
}

class OrderStatusHistoryModel {
  final String status;
  final String statusDisplay;
  final String note;
  final String createdAt;

  OrderStatusHistoryModel({
    required this.status,
    required this.statusDisplay,
    required this.note,
    required this.createdAt,
  });

  factory OrderStatusHistoryModel.fromJson(Map<String, dynamic> json) {
    return OrderStatusHistoryModel(
      status: json['status'] ?? '',
      statusDisplay: json['status_display'] ?? '',
      note: json['note'] ?? '',
      createdAt: json['created_at'] ?? '',
    );
  }
}

class OrderModel {
  final int id;
  final String orderNumber;
  final String fullName;
  final String email;
  final String phone;
  final String address;
  final String city;
  final String state;
  final String postalCode;
  final String country;
  final double subtotal;
  final double discountAmount;
  final double shippingCost;
  final double total;
  final String paymentMethod;
  final String paymentMethodDisplay;
  final String status;
  final String statusDisplay;
  final String notes;
  final List<OrderItemModel> items;
  final int itemCount;
  final List<OrderStatusHistoryModel> statusHistory;
  final String createdAt;

  OrderModel({
    required this.id,
    required this.orderNumber,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.address,
    required this.city,
    required this.state,
    required this.postalCode,
    required this.country,
    required this.subtotal,
    required this.discountAmount,
    required this.shippingCost,
    required this.total,
    required this.paymentMethod,
    required this.paymentMethodDisplay,
    required this.status,
    required this.statusDisplay,
    required this.notes,
    required this.items,
    required this.itemCount,
    required this.statusHistory,
    required this.createdAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'],
      orderNumber: json['order_number'] ?? '',
      fullName: json['full_name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      address: json['address'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      postalCode: json['postal_code'] ?? '',
      country: json['country'] ?? '',
      subtotal: double.tryParse('${json['subtotal']}') ?? 0,
      discountAmount: double.tryParse('${json['discount_amount']}') ?? 0,
      shippingCost: double.tryParse('${json['shipping_cost']}') ?? 0,
      total: double.tryParse('${json['total']}') ?? 0,
      paymentMethod: json['payment_method'] ?? 'cod',
      paymentMethodDisplay: json['payment_method_display'] ?? '',
      status: json['status'] ?? 'pending',
      statusDisplay: json['status_display'] ?? '',
      notes: json['notes'] ?? '',
      items: (json['items'] as List<dynamic>? ?? []).map((i) => OrderItemModel.fromJson(i)).toList(),
      itemCount: json['item_count'] ?? 0,
      statusHistory: (json['status_history'] as List<dynamic>? ?? [])
          .map((h) => OrderStatusHistoryModel.fromJson(h))
          .toList(),
      createdAt: json['created_at'] ?? '',
    );
  }
}
