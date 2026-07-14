import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../widgets/custom_button.dart';
import '../home/main_navigation.dart';
import '../orders/order_detail_screen.dart';

class OrderSuccessScreen extends StatelessWidget {
  final String orderNumber;

  const OrderSuccessScreen({super.key, required this.orderNumber});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle_rounded, color: AppTheme.success, size: 96),
              const SizedBox(height: 24),
              const Text('Order Placed Successfully!', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
              const SizedBox(height: 12),
              Text('Order #$orderNumber', style: TextStyle(fontSize: 16, color: Colors.grey.shade700)),
              const SizedBox(height: 8),
              Text(
                'Thank you for shopping with Sharf-SmartStore. You can track your order status anytime from Order History.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 32),
              CustomButton(
                label: 'View Order Details',
                onPressed: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => OrderDetailScreen(orderNumber: orderNumber)),
                ),
              ),
              const SizedBox(height: 12),
              CustomButton(
                label: 'Continue Shopping',
                outlined: true,
                onPressed: () => Navigator.of(context)
                    .pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const MainNavigation()), (r) => false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
