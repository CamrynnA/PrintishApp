import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;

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

  //Lets users edit their profile
  Future<void> updateMyFullName(String fullName) async {

    final currentUser = auth.FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      throw StateError('You must be logged in.');
    }

    final name = fullName.trim();

    if (name.length < 2 || name.length > 80) {
      throw ArgumentError('Name must be 2 to 80 characters.');
    }

    await userCollection.doc(currentUser.uid).update({
      'fullName': name,
    });
  }

}
