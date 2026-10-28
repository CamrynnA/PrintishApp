import 'order_item.dart';

class Order {
  int orderID;
  DateTime orderDate;
  double orderTotal;
  String orderStatus;
  List<OrderItem> orderItems;

  Order({
    required this.orderID,
    required this.orderDate,
    required this.orderTotal,
    required this.orderStatus,
    required this.orderItems,
  });

  // Functions
  void createOrder() {}

  void viewOrderDetails() {}
}
