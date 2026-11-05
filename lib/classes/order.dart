import 'order_item.dart';

class Order {
  // Variables
  String orderID;
  String userID;
  DateTime orderDate;
  double orderTotal;
  String orderStatus;
  List<OrderItem> orderItems;

  Order({
    required this.orderID,
    required this.userID,
    required this.orderDate,
    required this.orderTotal,
    required this.orderStatus,
    required this.orderItems,
  });

  // Calculates the total price of all order items.
  double calculateTotal() {
    double total = 0;

    for (OrderItem item in orderItems) {
      total += item.calculateSubtotal();
    }

    return total;
  }

  // Converts an order into a map.
  Map<String, dynamic> toMap() {
    return {
      'userID': userID,
      'orderDate': orderDate,
      'orderTotal': orderTotal,
      'orderStatus': orderStatus,
      'orderItems': orderItems.map((item) => item.toMap()).toList(),
    };
  }
}
