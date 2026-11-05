import 'printer.dart';

class CartItem {
  // Variables
  Printer printer;
  int quantity;
  double unitPrice;

  CartItem({
    required this.printer,
    required this.quantity,
    required this.unitPrice,
  });

  // Calculates the subtotal for this cart item.
  double calculateSubtotal() {
    return unitPrice * quantity;
  }

  // Updates the quantity of this cart item.
  void updateQuantity(int newQuantity) {
    if (newQuantity > 0) {
      quantity = newQuantity;
    }
  }

  // Converts the cart item into a map.
  Map<String, dynamic> toMap() {
    return {
      'printerID': printer.printerID,
      'quantity': quantity,
      'unitPrice': unitPrice,
    };
  }
}
