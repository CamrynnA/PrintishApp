import 'cart_item.dart';
import 'printer.dart';

class ShoppingCart {
  // Variables
  String cartID;
  List<CartItem> cartItems;

  ShoppingCart({required this.cartID, List<CartItem>? cartItems})
    : cartItems = cartItems ?? [];

  // Adds a printer to the shopping cart.
  void addPrinter(Printer printer, int quantity) {
    if (quantity <= 0) return;

    // Checks whether the printer is already in the cart.
    for (CartItem item in cartItems) {
      if (item.printer.printerID == printer.printerID) {
        item.updateQuantity(item.quantity + quantity);
        return;
      }
    }

    // Adds a new cart item if the printer is not already present.
    cartItems.add(
      CartItem(
        printer: printer,
        quantity: quantity,
        unitPrice: printer.printerPrice,
      ),
    );
  }

  // Removes a printer from the shopping cart.
  void removePrinter(CartItem item) {
    cartItems.remove(item);
  }

  // Calculates the total price of the shopping cart.
  double calculateTotal() {
    double total = 0;

    for (CartItem item in cartItems) {
      total += item.calculateSubtotal();
    }

    return total;
  }

  // Returns the total number of items in the cart.
  int calculateItemCount() {
    int count = 0;

    for (CartItem item in cartItems) {
      count += item.quantity;
    }

    return count;
  }

  // Clears all items from the shopping cart.
  void clearCart() {
    cartItems.clear();
  }

  // Checks whether the shopping cart is empty.
  bool isEmpty() {
    return cartItems.isEmpty;
  }
}
