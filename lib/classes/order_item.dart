import 'printer.dart';

class OrderItem {
  // Variables
  Printer printer;
  int quantity;
  double unitPrice;

  OrderItem({
    required this.printer,
    required this.quantity,
    required this.unitPrice,
  });

  // Calculates the subtotal for this order item.
  double calculateSubtotal() {
    return unitPrice * quantity;
  }

  // Converts the order item into a map.
  Map<String, dynamic> toMap() {
    return {
      'printerID': printer.printerID,
      'printerName': printer.printerName,
      'manufacturerName': printer.manufacturerName,
      'printerCategories': printer.printerCategories,
      'quantity': quantity,
      'unitPrice': unitPrice,
    };
  }
}
