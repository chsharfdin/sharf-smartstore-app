import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../services/order_service.dart';
import '../../services/api_service.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import 'payment_screen.dart';
import 'order_success_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _postalCodeController = TextEditingController();
  final _countryController = TextEditingController();
  final _couponController = TextEditingController();
  final _notesController = TextEditingController();

  String _paymentMethod = 'cod';
  bool _isSubmitting = false;

  static const double _shippingCost = 5.00;
  static const double _freeShippingThreshold = 100.00;

  @override
  void initState() {
    super.initState();
    final profile = context.read<AuthProvider>().profile;
    if (profile != null) {
      _fullNameController.text = profile.fullName;
      _emailController.text = profile.email;
      _phoneController.text = profile.phone;
      _addressController.text = profile.address;
      _cityController.text = profile.city;
      _stateController.text = profile.state;
      _postalCodeController.text = profile.postalCode;
      _countryController.text = profile.country;
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _postalCodeController.dispose();
    _countryController.dispose();
    _couponController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _handleCheckout() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);

    try {
      final order = await OrderService.checkout(
        fullName: _fullNameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        address: _addressController.text.trim(),
        city: _cityController.text.trim(),
        state: _stateController.text.trim(),
        postalCode: _postalCodeController.text.trim(),
        country: _countryController.text.trim(),
        paymentMethod: _paymentMethod,
        notes: _notesController.text.trim(),
        couponCode: _couponController.text.trim(),
      );

      if (!mounted) return;
      context.read<CartProvider>().reset();
      await context.read<CartProvider>().loadCart();

      if (_paymentMethod == 'cod') {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => OrderSuccessScreen(orderNumber: order.orderNumber)),
        );
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => PaymentScreen(orderNumber: order.orderNumber, paymentMethod: _paymentMethod, total: order.total)),
        );
      }
    } on ApiException catch (e) {
      setState(() => _isSubmitting = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message), backgroundColor: AppTheme.danger));
    } catch (_) {
      setState(() => _isSubmitting = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Unable to connect to the server.'), backgroundColor: AppTheme.danger));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>().cart;
    final shipping = cart.subtotal >= _freeShippingThreshold ? 0.0 : _shippingCost;
    final total = cart.subtotal + shipping;

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('Shipping Details', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              CustomTextField(label: 'Full Name', controller: _fullNameController, validator: _req),
              const SizedBox(height: 12),
              CustomTextField(label: 'Email', controller: _emailController, keyboardType: TextInputType.emailAddress, validator: _req),
              const SizedBox(height: 12),
              CustomTextField(label: 'Phone', controller: _phoneController, keyboardType: TextInputType.phone, validator: _req),
              const SizedBox(height: 12),
              CustomTextField(label: 'Address', controller: _addressController, validator: _req),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: CustomTextField(label: 'City', controller: _cityController, validator: _req)),
                  const SizedBox(width: 12),
                  Expanded(child: CustomTextField(label: 'State', controller: _stateController, validator: _req)),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: CustomTextField(label: 'Postal Code', controller: _postalCodeController, validator: _req)),
                  const SizedBox(width: 12),
                  Expanded(child: CustomTextField(label: 'Country', controller: _countryController, validator: _req)),
                ],
              ),
              const SizedBox(height: 20),
              const Text('Payment Method', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              RadioListTile(
                value: 'cod',
                groupValue: _paymentMethod,
                title: const Text('Cash on Delivery'),
                onChanged: (v) => setState(() => _paymentMethod = v.toString()),
              ),
              RadioListTile(
                value: 'card',
                groupValue: _paymentMethod,
                title: const Text('Credit / Debit Card'),
                onChanged: (v) => setState(() => _paymentMethod = v.toString()),
              ),
              RadioListTile(
                value: 'wallet',
                groupValue: _paymentMethod,
                title: const Text('Digital Wallet'),
                onChanged: (v) => setState(() => _paymentMethod = v.toString()),
              ),
              const SizedBox(height: 12),
              CustomTextField(label: 'Coupon Code (optional)', controller: _couponController),
              const SizedBox(height: 12),
              CustomTextField(label: 'Order Notes (optional)', controller: _notesController, maxLines: 2),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                child: Column(
                  children: [
                    _summaryRow('Subtotal', cart.subtotal),
                    _summaryRow('Shipping', shipping),
                    const Divider(),
                    _summaryRow('Total', total, bold: true),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              CustomButton(label: 'Place Order', onPressed: _handleCheckout, isLoading: _isSubmitting),
            ],
          ),
        ),
      ),
    );
  }

  String? _req(String? v) => (v == null || v.isEmpty) ? 'This field is required' : null;

  Widget _summaryRow(String label, double amount, {bool bold = false}) {
    final style = TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal, fontSize: bold ? 16 : 14);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text('\$${amount.toStringAsFixed(2)}', style: style),
        ],
      ),
    );
  }
}
