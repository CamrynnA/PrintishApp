import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../authentication/login_screen.dart';
import 'manage_printers_screen.dart';
import 'manage_accounts_screen.dart';
import 'manage_orders_screen.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  Future<Map<String, dynamic>?> getAdminProfile() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return null;
    }

    final document = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    return document.data();
  }

  // Logs out the admin after confirmation.
  Future<void> logout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log Out?'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF5C542),
              foregroundColor: const Color(0xFF242424),
            ),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );

    if (shouldLogout != true) return;

    await FirebaseAuth.instance.signOut();

    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  // Opens a selected admin section.
  void openScreen(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => screen));
  }

  // Builds a card for an admin management section.
  Widget buildManagementCard({
    required BuildContext context,
    required String title,
    required String description,
    required IconData icon,
    required Widget screen,
  }) {
    return Card(
      elevation: 2,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFFFF3C4),
          child: Icon(icon, color: const Color(0xFF242424)),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF242424),
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(description),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 18,
          color: Color(0xFF242424),
        ),
        onTap: () => openScreen(context, screen),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5C542),
        foregroundColor: const Color(0xFF242424),
        title: const Text(
          'Printish Admin',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Log Out',
            onPressed: () => logout(context),
          ),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: getAdminProfile(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text('Could not load admin information.'),
            );
          }

          final adminName = snapshot.data?['fullName'] ?? 'Admin';

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(
                  child: Icon(
                    Icons.admin_panel_settings_outlined,
                    size: 55,
                    color: Color(0xFF242424),
                  ),
                ),
                const SizedBox(height: 12),
                const Center(
                  child: Text(
                    'Admin Dashboard',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF242424),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Center(
                  child: Text(
                    'Welcome, $adminName!',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 17,
                      color: Color(0xFF555555),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                const Text(
                  'Management',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF242424),
                  ),
                ),
                const SizedBox(height: 12),
                buildManagementCard(
                  context: context,
                  title: 'Manage Printers',
                  description: 'Add, edit, delete, and view printer listings.',
                  icon: Icons.print,
                  screen: const ManagePrintersScreen(),
                ),
                const SizedBox(height: 12),
                buildManagementCard(
                  context: context,
                  title: 'Manage Users',
                  description: 'View and manage registered customer accounts.',
                  icon: Icons.people_outline,
                  screen: const ManageAccountsScreen(),
                ),
                const SizedBox(height: 12),
                buildManagementCard(
                  context: context,
                  title: 'Manage Orders',
                  description: 'Look up and review customer orders.',
                  icon: Icons.receipt_long_outlined,
                  screen: const ManageOrdersScreen(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
