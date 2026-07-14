import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../models/order.dart';
import '../../services/order_service.dart';
import '../../widgets/state_widgets.dart';

class OrderDetailScreen extends StatefulWidget {
  final String orderNumber;

  const OrderDetailScreen({super.key, required this.orderNumber});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  late Future<OrderModel> _orderFuture;

  static const _statusSteps = ['pending', 'processing', 'shipped', 'delivered'];

  @override
  void initState() {
    super.initState();
    _orderFuture = OrderService.getOrderDetail(widget.orderNumber);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.orderNumber)),
      body: FutureBuilder<OrderModel>(
        future: _orderFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const LoadingIndicator();
          if (snapshot.hasError) {
            return ErrorRetryState(
              message: 'Unable to load this order.',
              onRetry: () => setState(() => _orderFuture = OrderService.getOrderDetail(widget.orderNumber)),
            );
          }
          final order = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildTrackingProgress(order),
              const SizedBox(height: 24),
              _sectionCard('Order Items', [
                ...order.items.map((item) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(child: Text('${item.productName} x${item.quantity}')),
                          Text('\$${item.totalPrice.toStringAsFixed(2)}'),
                        ],
                      ),
                    )),
              ]),
              const SizedBox(height: 12),
              _sectionCard('Payment Summary', [
                _summaryRow('Subtotal', order.subtotal),
                if (order.discountAmount > 0) _summaryRow('Discount', -order.discountAmount),
                _summaryRow('Shipping', order.shippingCost),
                const Divider(),
                _summaryRow('Total', order.total, bold: true),
                const SizedBox(height: 8),
                Text('Payment Method: ${order.paymentMethodDisplay}', style: TextStyle(color: Colors.grey.shade600)),
              ]),
              const SizedBox(height: 12),
              _sectionCard('Shipping Address', [
                Text(order.fullName, style: const TextStyle(fontWeight: FontWeight.w600)),
                Text('${order.address}, ${order.city}, ${order.state} ${order.postalCode}, ${order.country}'),
                Text(order.phone),
                Text(order.email),
              ]),
              if (order.statusHistory.isNotEmpty) ...[
                const SizedBox(height: 12),
                _sectionCard('Status History', [
                  ...order.statusHistory.reversed.map((h) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.circle, size: 8, color: AppTheme.primaryDark),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(h.statusDisplay, style: const TextStyle(fontWeight: FontWeight.w600)),
                                  if (h.note.isNotEmpty) Text(h.note, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )),
                ]),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildTrackingProgress(OrderModel order) {
    if (order.status == 'cancelled') {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppTheme.danger.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
        child: Row(
          children: const [
            Icon(Icons.cancel_outlined, color: AppTheme.danger),
            SizedBox(width: 8),
            Text('This order was cancelled.', style: TextStyle(color: AppTheme.danger, fontWeight: FontWeight.w600)),
          ],
        ),
      );
    }

    final currentIndex = _statusSteps.indexOf(order.status);
    return Row(
      children: List.generate(_statusSteps.length, (index) {
        final isActive = index <= currentIndex;
        return Expanded(
          child: Column(
            children: [
              Row(
                children: [
                  if (index > 0)
                    Expanded(
                      child: Container(height: 3, color: index <= currentIndex ? AppTheme.primaryDark : Colors.grey.shade300),
                    ),
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isActive ? AppTheme.primaryDark : Colors.grey.shade300,
                    ),
                    child: isActive ? const Icon(Icons.check, size: 14, color: Colors.white) : null,
                  ),
                  if (index < _statusSteps.length - 1)
                    Expanded(
                      child: Container(height: 3, color: index < currentIndex ? AppTheme.primaryDark : Colors.grey.shade300),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(_statusSteps[index][0].toUpperCase() + _statusSteps[index].substring(1),
                  style: TextStyle(fontSize: 10, color: isActive ? AppTheme.primaryDark : Colors.grey)),
            ],
          ),
        );
      }),
    );
  }

  Widget _sectionCard(String title, List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }

  Widget _summaryRow(String label, double amount, {bool bold = false}) {
    final style = TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal, fontSize: bold ? 16 : 14);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text('${amount < 0 ? '-' : ''}\$${amount.abs().toStringAsFixed(2)}', style: style),
        ],
      ),
    );
  }
}
