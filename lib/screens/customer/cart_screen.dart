import 'package:flutter/material.dart';

import '../../services/cart_service.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = CartService.instance;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        title: const Text('Shopping Cart'),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF242424),
      ),
      body: ListenableBuilder(
        listenable: cart,
        builder: (context, _) {
          if (cart.isEmpty) {
            return const Center(child: Text('Your shopping cart is empty.'));
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: cart.items.length,
                  itemBuilder: (context, index) {
                    final item = cart.items[index];

                    return Card(
                      color: Colors.white,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Printer name
                            Text(
                              item.printer.printerName,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 4),

                            // Manufacturer
                            Text(
                              'Manufacturer: ${item.printer.manufacturerName}',
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.grey,
                              ),
                            ),

                            const SizedBox(height: 6),

                            Text(item.printer.printerCategories.join(', ')),

                            Text('\$${item.unitPrice.toStringAsFixed(2)} each'),

                            Row(
                              children: [
                                IconButton(
                                  tooltip: 'Decrease quantity',
                                  icon: const Icon(Icons.remove_circle_outline),
                                  onPressed: () =>
                                      cart.changeQuantity(item, -1),
                                ),
                                Text('${item.quantity}'),
                                IconButton(
                                  tooltip: 'Increase quantity',
                                  icon: const Icon(Icons.add_circle_outline),
                                  onPressed: () => cart.changeQuantity(item, 1),
                                ),
                                const Spacer(),
                                Text(
                                  '\$${item.calculateSubtotal().toStringAsFixed(2)}',
                                ),
                                IconButton(
                                  tooltip: 'Remove printer',
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () => cart.removePrinter(item),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Total: \$${cart.total.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF5C542),
                        foregroundColor: const Color(0xFF242424),
                      ),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CheckoutScreen(),
                        ),
                      ),
                      child: const Text('Checkout'),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
