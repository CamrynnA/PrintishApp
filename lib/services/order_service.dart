import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../classes/cart_item.dart';
import '../classes/order.dart' as app;
import '../classes/order_item.dart';
import '../classes/payment.dart';

// Saves simulated orders and retrieves customer and admin order information.
class OrderService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Creates an order and a matching simulated payment in a single batch.
  Future<app.Order> placeOrder(
      List<CartItem> cartItems, {
        required Map<String, dynamic> shippingInfo,
      }) async {
    // Get the currently logged-in customer.
    final user = _auth.currentUser;

    if (user == null) {
      throw StateError('Log in before checking out.');
    }

    if (cartItems.isEmpty) {
      throw StateError('Your cart is empty.');
    }

    // Copy the cart so changing it later won't alter this order.
    final orderItems = cartItems
        .map(
          (item) => OrderItem(
            printer: item.printer,
            quantity: item.quantity,
            unitPrice: item.unitPrice,
          ),
        )
        .toList();

    final orderRef = _db.collection('orders').doc();
    final paymentRef = _db.collection('payments').doc();

    final order = app.Order(
      orderID: orderRef.id,
      userID: user.uid,
      orderDate: DateTime.now(),
      orderTotal: orderItems.fold<double>(
        0,
        (sum, item) => sum + item.calculateSubtotal(),
      ),
      orderStatus: 'Pending Confirmation',
      orderItems: orderItems,
    );

    final payment = Payment(
      paymentID: paymentRef.id,
      orderID: order.orderID,
      paymentAmount: order.orderTotal,
      paymentStatus: 'Simulated Success',
      paymentMethod: 'Test Card (No Charge)',
    );

    // Save a snapshot of printer information with the order.
    final savedItems = orderItems
        .map(
          (item) => {
            'printerID': item.printer.printerID,
            'printerName': item.printer.printerName,
            'manufacturerName': item.printer.manufacturerName,
            'printerCategories': item.printer.printerCategories,
            'quantity': item.quantity,
            'unitPrice': item.unitPrice,
          },
        )
        .toList();

    final batch = _db.batch();

    batch.set(orderRef, {
      'userID': order.userID,
      'orderDate': Timestamp.fromDate(order.orderDate),
      'orderTotal': order.orderTotal,
      'orderStatus': order.orderStatus,
      'orderItems': savedItems,

      'shippingInfo': shippingInfo,
    });

    batch.set(paymentRef, {...payment.toMap(), 'userID': user.uid});

    await batch.commit();

    return order;
  }

  // Watches orders belonging to the currently logged-in customer.
  Stream<QuerySnapshot<Map<String, dynamic>>> watchMyOrders() {
    final user = _auth.currentUser;

    if (user == null) {
      throw StateError('Log in to see your orders.');
    }

    return _db
        .collection('orders')
        .where('userID', isEqualTo: user.uid)
        .snapshots();
  }

  // Watches all orders for the admin management screen.
  Stream<QuerySnapshot<Map<String, dynamic>>> watchAllOrders() {
    return _db.collection('orders').snapshots();
  }

  // Confirms an order awaiting administrator approval.
  Future<void> confirmOrder(String orderID) async {
    await _db.collection('orders').doc(orderID).update({
      'orderStatus': 'Confirmed',
    });
  }

  // Denies an order awaiting administrator approval.
  Future<void> denyOrder(String orderID) async {
    await _db.collection('orders').doc(orderID).update({
      'orderStatus': 'Denied',
    });
  }

  // Cancels an order that was previously confirmed.
  Future<void> cancelOrder(String orderID) async {
    await _db.collection('orders').doc(orderID).update({
      'orderStatus': 'Cancelled',
    });
  }
}
