import 'user.dart';

class Customer extends User {
  Customer({
    required String userID,
    required String fullName,
    required String emailAddress,
  }) : super(userID: userID, fullName: fullName, emailAddress: emailAddress);
}
