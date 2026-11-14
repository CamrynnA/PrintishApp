import 'package:flutter/foundation.dart';

import '../classes/cart_item.dart';
import '../classes/printer.dart';
import '../classes/shopping_cart.dart';

class CartService extends ChangeNotifier {
  CartService._();
  static final CartService instance = CartService._();

  //Creates shopping cart
  final ShoppingCart cart = ShoppingCart(cartID: 'current-cart');

  //Returns printer info like prices and amount of items
  List<CartItem> get items => cart.cartItems;
  double get total => cart.calculateTotal();
  int get itemCount => cart.calculateItemCount();
  bool get isEmpty => cart.isEmpty();

  //Add printer to cart
  void addPrinter(Printer printer) {
    cart.addPrinter(printer, 1);
    notifyListeners();
  }

  //Changes amount in cart
  void changeQuantity(CartItem item, int amount) {
    final newQuantity = item.quantity + amount;
    if (newQuantity <= 0) {
      cart.removePrinter(item);
    } else {
      item.updateQuantity(newQuantity);
    }
    notifyListeners();
  }

  //Removes printers from cart
  void removePrinter(CartItem item) {
    cart.removePrinter(item);
    notifyListeners();
  }

  //Removes everything in cart
  void clear() {
    cart.clearCart();
    notifyListeners();
  }
}
