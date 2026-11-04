import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'screens/authentication/login_screen.dart';
import 'screens/authentication/create_account_screen.dart';
import 'firebase_options.dart';

// import classes
import 'classes/user.dart';
import 'classes/customer.dart';
import 'classes/admin.dart';
import 'classes/printer.dart';
import 'classes/shopping_cart.dart';
import 'classes/cart_item.dart';
import 'classes/order.dart';
import 'classes/order_item.dart';
import 'classes/payment.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: LoginScreen(),
    );
  }
}

// User and account classes
// User, Customer, Admin

// Printer information
// Printer

// Shopping cart
// ShoppingCart, CartItem

// Orders and payments
// Order, OrderItem, Payment
