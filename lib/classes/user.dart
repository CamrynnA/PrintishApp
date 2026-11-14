class User {
  // Variables
  String userID;
  String fullName;
  String emailAddress;
  String role;

  User({
    required this.userID,
    required this.fullName,
    required this.emailAddress,
    this.role = 'customer',
  });

  // Creates a User object from Firestore account information.
  factory User.fromMap(String userID, Map<String, dynamic> data) {
    return User(
      userID: userID,
      fullName: data['fullName'] ?? '',
      emailAddress: data['emailAddress'] ?? '',
      role: data['role'] ?? 'customer',
    );
  }
}
