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

  // Deletes a customer's Firestore profile.
  Future<void> deleteCustomer(String userID) async {
    final currentUser = auth.FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      throw StateError('You must be logged in.');
    }

    // Verify that the current user is an admin.
    final adminDocument = await userCollection.doc(currentUser.uid).get();

    if (!adminDocument.exists || adminDocument.data()?['role'] != 'admin') {
      throw StateError('Only admins can delete customer accounts.');
    }

    // Verify that the selected account exists.
    final customerDocument = await userCollection.doc(userID).get();

    if (!customerDocument.exists) {
      throw StateError('Customer account not found.');
    }

    // Prevent deleting admin accounts.
    if (customerDocument.data()?['role'] != 'customer') {
      throw StateError('Only customer accounts can be deleted.');
    }

    await userCollection.doc(userID).delete();
  }

  // Lets users edit their profile.
  Future<void> updateMyFullName(String fullName) async {
    final currentUser = auth.FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      throw StateError('You must be logged in.');
    }

    final name = fullName.trim();

    if (name.length < 2 || name.length > 80) {
      throw ArgumentError('Name must be 2 to 80 characters.');
    }

    await userCollection.doc(currentUser.uid).update({'fullName': name});
  }
}
