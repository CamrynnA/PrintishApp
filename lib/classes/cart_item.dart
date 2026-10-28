import 'printer.dart';

class CartItem {
  Printer printer;
  int quantity;
  double unitPrice;

  CartItem({
    required this.printer,
    required this.quantity,
    required this.unitPrice,
  });

  // Functions
  double calculateSubtotal() {
    return unitPrice * quantity;
  }
}
