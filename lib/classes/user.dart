class User {
  // Variables
  String userID;
  String fullName;
  String emailAddress;

  User({
    required this.userID,
    required this.fullName,
    required this.emailAddress,
  });

  // Creates a User object from Firestore account information.
  factory User.fromMap(String userID, Map<String, dynamic> data) {
    return User(
      userID: userID,
      fullName: data['fullName'] ?? '',
      emailAddress: data['emailAddress'] ?? '',
    );
  }
}
