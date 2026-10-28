import 'cart_item.dart';
import 'printer.dart';

class ShoppingCart {
  int cartID;
  List<CartItem> cartItems;

  ShoppingCart({required this.cartID, List<CartItem>? cartItems})
    : cartItems = cartItems ?? [];

  // Functions
  void addPrinter(Printer printer, int quantity) {
    cartItems.add(
      CartItem(
        printer: printer,
        quantity: quantity,
        unitPrice: printer.printerPrice,
      ),
    );
  }

  void removePrinter(CartItem item) {
    cartItems.remove(item);
  }

  double calculateTotal() {
    double total = 0;

    for (CartItem item in cartItems) {
      total += item.calculateSubtotal();
    }

    return total;
  }

  void clearCart() {
    cartItems.clear();
  }
}
