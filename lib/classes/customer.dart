import 'user.dart';

class Customer extends User {
  Customer({
    required int userID,
    required String fullName,
    required String emailAddress,
    required String password,
  }) : super(
         userID: userID,
         fullName: fullName,
         emailAddress: emailAddress,
         password: password,
       );

  // Functions
  void browsePrinters() {}

  void searchPrinters() {}

  void filterPrinters() {}

  void viewOrderHistory() {}

  void placeOrder() {}
}
