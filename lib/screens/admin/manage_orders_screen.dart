import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../services/order_service.dart';

class ManageOrdersScreen extends StatefulWidget {
  const ManageOrdersScreen({super.key});

  @override
  State<ManageOrdersScreen> createState() => _ManageOrdersScreenState();
}

class _ManageOrdersScreenState extends State<ManageOrdersScreen> {
  final OrderService _orderService = OrderService();
  final TextEditingController _searchController = TextEditingController();

  String _selectedStatus = 'All';

  final Color yellow = const Color(0xFFF5C542);
  final Color dark = const Color(0xFF242424);

  final List<String> _statuses = [
    'All',
    'Pending Confirmation',
    'Confirmed',
    'Denied',
    'Cancelled',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _formatDate(dynamic date) {
    if (date is Timestamp) {
      final value = date.toDate();
      return '${value.month}/${value.day}/${value.year}';
    }

    return 'Unknown date';
  }

  String _formatPrice(dynamic price) {
    final amount = (price as num?)?.toDouble() ?? 0;
    return '\$${amount.toStringAsFixed(2)}';
  }

  bool _matchesSearch(Map<String, dynamic> order, String orderID) {
    final search = _searchController.text.toLowerCase().trim();

    if (search.isEmpty) {
      return true;
    }

    final userID = (order['userID'] ?? '').toString().toLowerCase();
    final shortOrderID = orderID.toLowerCase();
    final items = order['orderItems'] as List<dynamic>? ?? [];

    final printerNames = items
        .whereType<Map>()
        .map((item) => (item['printerName'] ?? '').toString().toLowerCase())
        .join(' ');

    final manufacturerNames = items
        .whereType<Map>()
        .map(
          (item) => (item['manufacturerName'] ?? '').toString().toLowerCase(),
        )
        .join(' ');

    return userID.contains(search) ||
        shortOrderID.contains(search) ||
        printerNames.contains(search) ||
        manufacturerNames.contains(search);
  }

  Future<void> _updateOrderStatus(
    String orderID,
    String action,
    Future<void> Function(String) updateFunction,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('$action Order?'),
          content: Text(
            'Are you sure you want to ${action.toLowerCase()} this order?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Go Back'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: action == 'Confirm' ? yellow : Colors.red,
                foregroundColor: action == 'Confirm' ? dark : Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(action),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      await updateFunction(orderID);

      if (!mounted) return;

      final successMessage = switch (action) {
        'Confirm' => 'Order confirmed successfully.',
        'Deny' => 'Order denied successfully.',
        'Cancel' => 'Order cancelled successfully.',
        _ => 'Order updated successfully.',
      };

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(successMessage)));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to ${action.toLowerCase()} order: $e')),
      );
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Pending Confirmation':
        return Colors.orange.shade800;
      case 'Confirmed':
        return Colors.green.shade700;
      case 'Denied':
      case 'Cancelled':
        return Colors.red.shade700;
      default:
        return dark;
    }
  }

  void _showOrderDetails(String orderID, Map<String, dynamic> order) {
    final items = order['orderItems'] as List<dynamic>? ?? [];
    final userID = (order['userID'] ?? '').toString();
    final status = order['orderStatus'] ?? 'Unknown';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Order Details'),
          content: SizedBox(
            width: 450,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Order ID: $orderID',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text('Customer ID: $userID'),
                  const SizedBox(height: 8),
                  Text('Date: ${_formatDate(order['orderDate'])}'),
                  const SizedBox(height: 8),
                  Text(
                    'Status: $status',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _statusColor(status),
                    ),
                  ),
                  const Divider(height: 24),
                  const Text(
                    'Order Items',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),

                  if (items.isEmpty) const Text('No items found.'),

                  ...items.whereType<Map>().map((item) {
                    final name = item['printerName'] ?? 'Unknown Printer';
                    final manufacturer = item['manufacturerName'] ?? 'Unknown';
                    final quantity = item['quantity'] ?? 0;
                    final price = item['unitPrice'] ?? 0;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name.toString(),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text('Manufacturer: $manufacturer'),
                          Text('Quantity: $quantity'),
                          Text('Unit Price: ${_formatPrice(price)}'),
                          if (item['printerCategories'] != null)
                            Text(
                              'Categories: ${(item['printerCategories'] as List).join(', ')}',
                            ),
                        ],
                      ),
                    );
                  }),

                  const Divider(height: 24),
                  Text(
                    'Order Total: ${_formatPrice(order['orderTotal'])}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 12),

                  FutureBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    future: FirebaseFirestore.instance
                        .collection('payments')
                        .where('orderID', isEqualTo: orderID)
                        .limit(1)
                        .get(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Text('Loading payment information...');
                      }

                      if (snapshot.hasError ||
                          !snapshot.hasData ||
                          snapshot.data!.docs.isEmpty) {
                        return const Text('Payment information unavailable.');
                      }

                      final payment = snapshot.data!.docs.first.data();

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Divider(height: 24),
                          const Text(
                            'Payment Information',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Payment Status: ${payment['paymentStatus'] ?? 'Unknown'}',
                          ),
                          Text(
                            'Payment Method: ${payment['paymentMethod'] ?? 'Unknown'}',
                          ),
                          Text(
                            'Payment Amount: ${_formatPrice(payment['paymentAmount'])}',
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            if (status == 'Pending Confirmation') ...[
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: yellow,
                  foregroundColor: dark,
                ),
                onPressed: () {
                  Navigator.pop(dialogContext);
                  _updateOrderStatus(
                    orderID,
                    'Confirm',
                    _orderService.confirmOrder,
                  );
                },
                child: const Text('Confirm Order'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  Navigator.pop(dialogContext);
                  _updateOrderStatus(orderID, 'Deny', _orderService.denyOrder);
                },
                child: const Text('Deny Order'),
              ),
            ],

            if (status == 'Confirmed')
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  Navigator.pop(dialogContext);
                  _updateOrderStatus(
                    orderID,
                    'Cancel',
                    _orderService.cancelOrder,
                  );
                },
                child: const Text('Cancel Order'),
              ),

            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: yellow,
        foregroundColor: dark,
        title: const Text('Manage Orders'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search orders...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _selectedStatus,
                  decoration: const InputDecoration(
                    labelText: 'Filter by Status',
                    border: OutlineInputBorder(),
                  ),
                  items: _statuses.map((status) {
                    return DropdownMenuItem(value: status, child: Text(status));
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedStatus = value;
                      });
                    }
                  },
                ),
              ],
            ),
          ),

          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _orderService.watchAllOrders(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text('Unable to load orders: ${snapshot.error}'),
                  );
                }

                final documents = snapshot.data?.docs ?? [];

                final orders = documents.where((document) {
                  final order = document.data();
                  final status = order['orderStatus'] ?? 'Unknown';

                  final matchesStatus =
                      _selectedStatus == 'All' || status == _selectedStatus;

                  return matchesStatus && _matchesSearch(order, document.id);
                }).toList();

                orders.sort((a, b) {
                  final dateA = a.data()['orderDate'];
                  final dateB = b.data()['orderDate'];

                  if (dateA is Timestamp && dateB is Timestamp) {
                    return dateB.compareTo(dateA);
                  }

                  return 0;
                });

                if (orders.isEmpty) {
                  return const Center(child: Text('No orders found.'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    final document = orders[index];
                    final order = document.data();

                    final orderID = document.id;
                    final status = order['orderStatus'] ?? 'Unknown';
                    final total = _formatPrice(order['orderTotal']);
                    final date = _formatDate(order['orderDate']);

                    final items = order['orderItems'] as List<dynamic>? ?? [];

                    final itemCount = items.fold<int>(
                      0,
                      (sum, item) =>
                          sum + ((item['quantity'] as num?)?.toInt() ?? 0),
                    );

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),
                        title: Text(
                          'Order #${orderID.substring(0, orderID.length > 8 ? 8 : orderID.length)}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Date: $date'),
                              Text('Items: $itemCount'),
                              Text('Total: $total'),
                              const SizedBox(height: 4),
                              Text(
                                'Status: $status',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: _statusColor(status),
                                ),
                              ),
                            ],
                          ),
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          _showOrderDetails(orderID, order);
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
