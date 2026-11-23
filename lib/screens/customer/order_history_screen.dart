import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../services/order_service.dart';

// Shows the current customer's orders from Firestore.
class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        title: const Text('Order History'),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF242424),
      ),
      body: FirebaseAuth.instance.currentUser == null
          ? const Center(child: Text('Log in to see your orders.'))
          : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: OrderService().watchMyOrders(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Could not load orders.'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                // Sort locally so the Firestore query needs no composite index.
                final orders = snapshot.data!.docs.toList();
                orders.sort((a, b) {
                  final aDate = a.data()['orderDate'];
                  final bDate = b.data()['orderDate'];
                  final aTime = aDate is Timestamp
                      ? aDate.millisecondsSinceEpoch
                      : 0;
                  final bTime = bDate is Timestamp
                      ? bDate.millisecondsSinceEpoch
                      : 0;
                  return bTime.compareTo(aTime);
                });

                if (orders.isEmpty) {
                  return const Center(child: Text('No orders yet.'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    final document = orders[index];
                    final order = document.data();
                    final date = order['orderDate'];
                    final placed = date is Timestamp ? date.toDate() : null;
                    final dateText = placed == null
                        ? 'Date unavailable'
                        : '${placed.month}/${placed.day}/${placed.year}';
                    final total =
                        (order['orderTotal'] as num?)?.toDouble() ?? 0;
                    final rawItems = order['orderItems'];
                    final items = rawItems is List ? rawItems : [];

                    return Card(
                      color: Colors.white,
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Order ${document.id.substring(0, 8)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(dateText),
                            Text(
                              'Status: ${order['orderStatus'] ?? 'Unknown'}',
                            ),
                            const SizedBox(height: 8),

                            // Show printer name, manufacturer, quantity, and price.
                            for (final rawItem in items)
                              if (rawItem is Map)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        rawItem['printerName'] ?? 'Printer',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        'Manufacturer: ${rawItem['manufacturerName'] ?? 'Unknown'}',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: Colors.grey,
                                        ),
                                      ),
                                      Text(
                                        'Quantity: ${rawItem['quantity'] ?? 1}',
                                      ),
                                      Text(
                                        '\$${((rawItem['unitPrice'] as num?)?.toDouble() ?? 0).toStringAsFixed(2)} each',
                                      ),
                                    ],
                                  ),
                                ),

                            const SizedBox(height: 8),
                            Text(
                              'Total: \$${total.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
