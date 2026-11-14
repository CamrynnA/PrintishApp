import 'package:cloud_firestore/cloud_firestore.dart';

import '../classes/user.dart';

class UserService {
  final CollectionReference<Map<String, dynamic>> userCollection =
      FirebaseFirestore.instance.collection('users');

  // Retrieves all registered users from Firestore.
  Stream<List<User>> getUsers() {
    return userCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((document) {
        return User.fromMap(document.id, document.data());
      }).toList();
    });
  }

  // Promotes a customer account to admin.
  Future<void> promoteToAdmin(String userID) async {
    await userCollection.doc(userID).update({'role': 'admin'});
  }
}
