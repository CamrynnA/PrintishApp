import 'user.dart';

class Admin extends User {
  Admin({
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
  void addPrinter() {}
  void deletePrinter() {}
  void updatePrinter() {}
  void modifyPrinter() {}
  void deleteUser() {}
  void lookupOrders() {}
}
