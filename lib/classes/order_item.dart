import 'printer.dart';

class OrderItem {
  Printer printer;
  int quantity;
  double unitPrice;

  OrderItem({
    required this.printer,
    required this.quantity,
    required this.unitPrice,
  });

  // Functions
  double calculateSubtotal() {
    return unitPrice * quantity;
  }
}
