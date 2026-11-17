import 'package:flutter/material.dart';

import '../../services/cart_service.dart';
import '../../services/order_service.dart';
import 'order_history_screen.dart';

import 'home_screen.dart';

// Simulated checkout: no real card is charged or stored.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _number = TextEditingController();
  final _expiry = TextEditingController();
  final _cvv = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _number.dispose();
    _expiry.dispose();
    _cvv.dispose();
    super.dispose();
  }

  String? _validateExpiry(String? value) {
    if (value == null || !RegExp(r'^\d{2}/\d{2}$').hasMatch(value)) {
      return 'Use MM/YY';
    }
    final month = int.parse(value.substring(0, 2));
    final year = 2000 + int.parse(value.substring(3, 5));
    final now = DateTime.now();
    if (month < 1 || month > 12 || year < now.year ||
        (year == now.year && month < now.month)) {
      return 'Use a valid future expiration';
    }
    return null;
  }

  Future<void> _placeOrder() async {
    if (_saving || !_formKey.currentState!.validate()) return;

    final cart = CartService.instance;
    if (cart.isEmpty) return;

    setState(() => _saving = true); // Prevents repeated button taps.
    try {
      // Saves Order, OrderItem details, and Payment to Firestore.
      final order = await OrderService().placeOrder(cart.items);
      cart.clear(); // Clear only after a successful save.
      if (!mounted) return;

      // Replace checkout with a confirmation showing the saved order ID.
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (confirmationContext) => Scaffold(
            appBar: AppBar(title: const Text('Order Confirmation')),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.check_circle, color: Colors.green, size: 70),
                    const SizedBox(height: 12),
                    const Text('Simulated payment successful!',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text('Order: ${order.orderID}'),
                    Text('Total: \$${order.orderTotal.toStringAsFixed(2)}'),
                    const Text('No real payment was made.'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF5C542),
                        foregroundColor: const Color(0xFF242424),
                      ),
                      onPressed: () => Navigator.push(
                        confirmationContext,
                        MaterialPageRoute(
                          builder: (_) => const OrderHistoryScreen(),
                        ),
                      ),
                      child: const Text('View Order History'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pushAndRemoveUntil(
                        confirmationContext,
                        MaterialPageRoute(
                          builder: (_) => const HomeScreen(),
                        ),
                            (route) => false,
                      ),
                      child: const Text('Return to Home'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      // The cart remains untouched when a Firestore write fails.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save order: $error')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = CartService.instance;
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(title: const Text('Checkout'), backgroundColor: Colors.white),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Order total: \$${cart.total.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              const Text('TEST PAYMENT ONLY — use fictional card information.'),
              const SizedBox(height: 16),
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'Cardholder name'),
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'Enter a test name' : null,
              ),
              TextFormField(
                controller: _number,
                decoration: const InputDecoration(labelText: 'Test card number (16 digits)'),
                keyboardType: TextInputType.number,
                validator: (v) => v == null || !RegExp(r'^\d{16}$').hasMatch(v)
                    ? 'Enter 16 test digits' : null,
              ),
              TextFormField(
                controller: _expiry,
                decoration: const InputDecoration(labelText: 'Expiry (MM/YY)'),
                validator: _validateExpiry,
              ),
              TextFormField(
                controller: _cvv,
                decoration: const InputDecoration(labelText: 'Test CVV (3 digits)'),
                keyboardType: TextInputType.number,
                obscureText: true,
                validator: (v) => v == null || !RegExp(r'^\d{3}$').hasMatch(v)
                    ? 'Enter 3 test digits' : null,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF5C542),
                  foregroundColor: const Color(0xFF242424),
                ),
                onPressed: _saving || cart.isEmpty ? null : _placeOrder,
                child: Text(_saving ? 'Saving Order...' : 'Simulate Payment'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
