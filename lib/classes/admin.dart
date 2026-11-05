import 'user.dart';

class Admin extends User {
  Admin({
    required String userID,
    required String fullName,
    required String emailAddress,
  }) : super(userID: userID, fullName: fullName, emailAddress: emailAddress);
}
