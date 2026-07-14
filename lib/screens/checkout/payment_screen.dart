import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../services/order_service.dart';
import '../../services/api_service.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import 'order_success_screen.dart';

class PaymentScreen extends StatefulWidget {
  final String orderNumber;
  final String paymentMethod; // 'card' or 'wallet'
  final double total;

  const PaymentScreen({super.key, required this.orderNumber, required this.paymentMethod, required this.total});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _cardNameController = TextEditingController();
  final _cardNumberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();
  bool _isProcessing = false;

  @override
  void dispose() {
    _cardNameController.dispose();
    _cardNumberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  Future<void> _submitPayment() async {
    if (widget.paymentMethod == 'card' && !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _isProcessing = true);

    try {
      if (widget.paymentMethod == 'card') {
        await PaymentService.processPayment(
          widget.orderNumber,
          cardName: _cardNameController.text.trim(),
          cardNumber: _cardNumberController.text.trim(),
          expiry: _expiryController.text.trim(),
          cvv: _cvvController.text.trim(),
        );
      } else {
        await PaymentService.processPayment(widget.orderNumber);
      }

      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => OrderSuccessScreen(orderNumber: widget.orderNumber)),
      );
    } on ApiException catch (e) {
      setState(() => _isProcessing = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message), backgroundColor: AppTheme.danger));
    } catch (_) {
      setState(() => _isProcessing = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Unable to connect to the server.'), backgroundColor: AppTheme.danger));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payment')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppTheme.bgLight, borderRadius: BorderRadius.circular(10)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Order ${widget.orderNumber}', style: const TextStyle(fontWeight: FontWeight.w600)),
                    Text('\$${widget.total.toStringAsFixed(2)}',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryDark)),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'This is a simulated payment gateway for demo purposes. No real transaction will occur.',
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
              const SizedBox(height: 20),
              if (widget.paymentMethod == 'card')
                Expanded(
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      children: [
                        const Icon(Icons.credit_card, size: 48, color: AppTheme.primaryDark),
                        const SizedBox(height: 20),
                        CustomTextField(
                          label: 'Name on Card',
                          controller: _cardNameController,
                          validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
                        ),
                        const SizedBox(height: 12),
                        CustomTextField(
                          label: 'Card Number',
                          controller: _cardNumberController,
                          keyboardType: TextInputType.number,
                          validator: (v) => (v == null || v.replaceAll(' ', '').length < 12) ? 'Enter a valid card number' : null,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: CustomTextField(
                                label: 'MM/YY',
                                controller: _expiryController,
                                validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: CustomTextField(
                                label: 'CVV',
                                controller: _cvvController,
                                obscureText: true,
                                keyboardType: TextInputType.number,
                                validator: (v) => (v == null || v.length < 3) ? 'Invalid CVV' : null,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                )
              else
                const Expanded(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.account_balance_wallet_outlined, size: 64, color: AppTheme.primaryDark),
                        SizedBox(height: 16),
                        Text('Confirm payment with your digital wallet', textAlign: TextAlign.center),
                      ],
                    ),
                  ),
                ),
              CustomButton(
                label: widget.paymentMethod == 'card' ? 'Pay Now' : 'Confirm Payment',
                onPressed: _submitPayment,
                isLoading: _isProcessing,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
